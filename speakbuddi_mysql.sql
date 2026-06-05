-- ============================================================
--  SpeakBuddi — MySQL Schema v3 (Final)
--  Tich hop: auth + profile + onboarding + speaking + vocab
--  MySQL 8.0+  |  utf8mb4
-- ============================================================

CREATE DATABASE IF NOT EXISTS speakbuddi
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE speakbuddi;

-- ============================================================
-- DROP (children truoc, parents sau)
-- ============================================================
DROP TABLE IF EXISTS pronunciation_syllable_score;
DROP TABLE IF EXISTS pronunciation_attempt;
DROP TABLE IF EXISTS speaking_session;
DROP TABLE IF EXISTS user_word_progress;
DROP TABLE IF EXISTS user_topic_progress;
DROP TABLE IF EXISTS topic_word_tag;
DROP TABLE IF EXISTS topic_word;
DROP TABLE IF EXISTS tag;
DROP TABLE IF EXISTS topic;
DROP TABLE IF EXISTS level;
DROP TABLE IF EXISTS oauth_account;
DROP TABLE IF EXISTS user_session;
DROP TABLE IF EXISTS user_profile;
DROP TABLE IF EXISTS users;

-- ============================================================
-- 1. USERS  (auth only — khong chua thong tin hoc tap)
-- ============================================================
CREATE TABLE users (
    id               CHAR(36)     PRIMARY KEY,        -- UUID
    email            VARCHAR(255) NOT NULL UNIQUE,
    password_hash    TEXT         NULL,               -- NULL neu chi dung OAuth
    role             ENUM('student','admin') NOT NULL DEFAULT 'student',
    is_verified      TINYINT(1)   NOT NULL DEFAULT 0,
    verify_token     TEXT         NULL,
    reset_token      TEXT         NULL,
    reset_token_exp  DATETIME     NULL,
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                  ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 2. USER_PROFILE  (thong tin ca nhan + hoc tap)
--    Tao ngay sau register, cap nhat dan qua onboarding
-- ============================================================
CREATE TABLE user_profile (
    id                  INT        PRIMARY KEY AUTO_INCREMENT,
    user_id             CHAR(36)   NOT NULL UNIQUE,

    -- Thong tin ca nhan
    display_name        VARCHAR(100) NOT NULL,
    avatar_url          TEXT         NULL,

    -- Hoc tap — duoc set sau onboarding
    level_id            INT          NULL,   -- FK -> level (A1-C2)
    starting_topic_id   INT          NULL,   -- topic bat dau sau onboarding
    goal                ENUM(
                            'daily',         -- Giao tiep hang ngay  (unlock A1+)
                            'travel',        -- Du lich               (unlock A2+)
                            'entertainment', -- Xem phim              (unlock B1+)
                            'work',          -- Di lam / Cong viec    (unlock B1+)
                            'ielts'          -- Thi IELTS / TOEIC     (unlock B2+)
                        )            NULL,
    -- Neu goal chua du level thi dung effective_goal = daily
    -- Logic xu ly trong app, khong luu vao DB

    -- Onboarding
    onboarding_done     TINYINT(1)   NOT NULL DEFAULT 0,
    onboarding_step     TINYINT      NOT NULL DEFAULT 1,
    -- step 1: nhap ten
    -- step 2: chon level
    -- step 3: chon goal (optional)
    -- step 0: hoan thanh

    -- Gamification
    streak_days         INT          NOT NULL DEFAULT 0,
    longest_streak      INT          NOT NULL DEFAULT 0,
    last_practiced      DATETIME     NULL,
    total_sessions      INT          NOT NULL DEFAULT 0,
    total_words_mastered INT         NOT NULL DEFAULT 0,

    created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                     ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_profile_user  (user_id),
    INDEX idx_profile_level (level_id),
    CONSTRAINT fk_profile_user  FOREIGN KEY (user_id)
        REFERENCES users(id)  ON DELETE CASCADE,
    CONSTRAINT fk_profile_level FOREIGN KEY (level_id)
        REFERENCES level(id)  ON DELETE SET NULL,
    CONSTRAINT fk_profile_topic FOREIGN KEY (starting_topic_id)
        REFERENCES topic(id)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 3. OAUTH_ACCOUNT  (Google / Facebook login)
-- ============================================================
CREATE TABLE oauth_account (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    user_id          CHAR(36)     NOT NULL,
    provider         ENUM('google','facebook') NOT NULL,
    provider_uid     VARCHAR(255) NOT NULL,
    access_token     TEXT         NULL,
    refresh_token    TEXT         NULL,
    token_exp        DATETIME     NULL,
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_provider_uid (provider, provider_uid),
    INDEX idx_oauth_user (user_id),
    CONSTRAINT fk_oauth_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 4. USER_SESSION  (refresh token store — dung cho JWT rotation)
--    MVP: chua can dung, giu san de sau nay them vao
-- ============================================================
CREATE TABLE user_session (
    id               CHAR(36)     PRIMARY KEY,
    user_id          CHAR(36)     NOT NULL,
    refresh_token    TEXT         NOT NULL,
    user_agent       TEXT         NULL,     -- "Chrome on MacOS"
    ip_address       VARCHAR(45)  NULL,     -- IPv4/IPv6
    expires_at       DATETIME     NOT NULL,
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_session_user (user_id),
    CONSTRAINT fk_session_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 5. LEVEL  (A1 -> C2)
--    Map voi goal de tinh effective_style trong app:
--    daily:         A1+
--    travel:        A2+
--    entertainment: B1+
--    work:          B1+
--    ielts:         B2+
-- ============================================================
CREATE TABLE level (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    code             VARCHAR(5)   NOT NULL UNIQUE,  -- A1, A2, B1, B2, C1, C2
    name             VARCHAR(50)  NOT NULL,          -- Beginner, Elementary...
    order_index      SMALLINT     NOT NULL,          -- 1->6, dung de so sanh
    description      TEXT         NULL,
    -- Goal unlock: goal nao co the ap dung o level nay
    -- xu ly trong app bang GOAL_UNLOCK_LEVEL constant
    -- khong can luu vao DB
    INDEX idx_level_order (order_index)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 6. TOPIC  (36 chu de = vocabulary topic = speaking topic)
--    Mot topic phuc vu ca 2 tinh nang:
--    - Vocabulary page: hoc tu vung
--    - Speaking page:   luyen noi voi AI
-- ============================================================
CREATE TABLE topic (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    level_id         INT          NOT NULL,
    name             VARCHAR(100) NOT NULL,           -- "Daily Routines"
    slug             VARCHAR(100) NOT NULL UNIQUE,    -- "daily-routines"
    emoji            VARCHAR(10)  NULL,               -- "🌅"
    description      TEXT         NULL,
    order_index      SMALLINT     NOT NULL DEFAULT 0, -- thu tu trong level
    is_active        TINYINT(1)   NOT NULL DEFAULT 1,

    INDEX idx_topic_level (level_id),
    INDEX idx_topic_order (level_id, order_index),
    CONSTRAINT fk_topic_level FOREIGN KEY (level_id)
        REFERENCES level(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 7. TAG  (formal / informal / idiom / slang / business...)
-- ============================================================
CREATE TABLE tag (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    name             VARCHAR(50)  NOT NULL UNIQUE,
    color            VARCHAR(7)   NOT NULL DEFAULT '#95A5A6'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 8. TOPIC_WORD  (tu vung cua tung topic)
--    order_index: 1 = de nhat (hoc buoi dau), 50 = kho nhat
--    Dung cho ca:
--    - Vocabulary page (flashcard, quiz)
--    - Speaking session (AI dung tu nay trong conversation)
-- ============================================================
CREATE TABLE topic_word (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    topic_id         INT          NOT NULL,
    word             VARCHAR(200) NOT NULL,
    phonetic         VARCHAR(200) NULL,              -- /ˈruːtiːn/
    part_of_speech   ENUM(
                         'noun','verb','adjective','adverb',
                         'idiom','phrase','conjunction',
                         'preposition','pronoun'
                     )            NULL,
    definition_vi    TEXT         NOT NULL,          -- nghia tieng Viet
    definition_en    TEXT         NOT NULL,          -- nghia tieng Anh
    example_en       TEXT         NULL,              -- cau vi du tieng Anh
    example_vi       TEXT         NULL,              -- cau vi du tieng Viet
    audio_url        TEXT         NULL,              -- file phat am chuan
    image_url        TEXT         NULL,
    frequency_rank   INT          NULL,              -- tu pho bien = rank thap
    order_index      SMALLINT     NOT NULL DEFAULT 0,-- thu tu hoc: de -> kho

    UNIQUE KEY uq_topic_word (topic_id, word),
    INDEX idx_tw_topic (topic_id),
    INDEX idx_tw_order (topic_id, order_index),     -- query theo do kho
    CONSTRAINT fk_tw_topic FOREIGN KEY (topic_id)
        REFERENCES topic(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 9. TOPIC_WORD_TAG  (many-to-many: tu vung <-> tag)
-- ============================================================
CREATE TABLE topic_word_tag (
    topic_word_id    INT NOT NULL,
    tag_id           INT NOT NULL,
    PRIMARY KEY (topic_word_id, tag_id),
    CONSTRAINT fk_twt_word FOREIGN KEY (topic_word_id)
        REFERENCES topic_word(id) ON DELETE CASCADE,
    CONSTRAINT fk_twt_tag FOREIGN KEY (tag_id)
        REFERENCES tag(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 10. USER_TOPIC_PROGRESS
--     Tien do cua 1 user voi 1 topic (gop vocab + speaking)
--     Tao record khi user bat dau topic lan dau
--
--     speaking_status + vocab_status doc lap nhau:
--     User co the hoc vocab ma chua speaking, hoac nguoc lai
--
--     Topic "completed" khi:
--       words_mastered >= 80% tong so tu
--       session_count  >= 5
-- ============================================================
CREATE TABLE user_topic_progress (
    id                  INT        PRIMARY KEY AUTO_INCREMENT,
    user_id             CHAR(36)   NOT NULL,
    topic_id            INT        NOT NULL,

    -- Speaking
    speaking_status     ENUM('not_started','in_progress','completed')
                                   NOT NULL DEFAULT 'not_started',
    session_count       INT        NOT NULL DEFAULT 0,

    -- Vocabulary
    vocab_status        ENUM('not_started','in_progress','completed')
                                   NOT NULL DEFAULT 'not_started',
    words_seen          INT        NOT NULL DEFAULT 0,  -- da gap (AI dung)
    words_mastered      INT        NOT NULL DEFAULT 0,  -- dung dung >= 2 lan

    -- Timestamps
    started_at          DATETIME   NULL,
    completed_at        DATETIME   NULL,   -- khi ca speaking + vocab done
    last_practiced      DATETIME   NULL,
    updated_at          DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP
                                   ON UPDATE CURRENT_TIMESTAMP,

    UNIQUE KEY uq_user_topic (user_id, topic_id),
    INDEX idx_utp_user  (user_id),
    INDEX idx_utp_topic (topic_id),
    CONSTRAINT fk_utp_user  FOREIGN KEY (user_id)
        REFERENCES users(id)  ON DELETE CASCADE,
    CONSTRAINT fk_utp_topic FOREIGN KEY (topic_id)
        REFERENCES topic(id)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 11. USER_WORD_PROGRESS
--     Tracking tung tu vung cua tung user
--     Core cua spaced repetition
--
--     Priority chon tu cho session moi:
--     1. seen_count > 0 AND used_correctly_count = 0  (can on gap)
--     2. seen_count = 0                               (tu moi)
--     3. used_correctly_count >= 1                    (on nhe)
--     Trong moi nhom: sort theo order_index ASC (de truoc, kho sau)
-- ============================================================
CREATE TABLE user_word_progress (
    id                      INT        PRIMARY KEY AUTO_INCREMENT,
    user_id                 CHAR(36)   NOT NULL,
    topic_word_id           INT        NOT NULL,

    -- Speaking tracking
    seen_count              INT        NOT NULL DEFAULT 0,
    used_correctly_count    INT        NOT NULL DEFAULT 0,
    used_wrong_count        INT        NOT NULL DEFAULT 0,

    -- Vocabulary tracking
    vocab_reviewed          TINYINT(1) NOT NULL DEFAULT 0,  -- da xem tren vocab page

    first_seen_at           DATETIME   NULL,
    last_seen_at            DATETIME   NULL,

    UNIQUE KEY uq_user_word (user_id, topic_word_id),
    INDEX idx_uwp_user (user_id),
    INDEX idx_uwp_word (topic_word_id),
    CONSTRAINT fk_uwp_user FOREIGN KEY (user_id)
        REFERENCES users(id)       ON DELETE CASCADE,
    CONSTRAINT fk_uwp_word FOREIGN KEY (topic_word_id)
        REFERENCES topic_word(id)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 12. SPEAKING_SESSION
--     Lich su moi buoi noi chuyen voi AI
--     Dung cho: dashboard recent sessions, analytics
--
--     words_used: ["routine","habit",...] — 6 tu da chon hom do
--     Sau session: cap nhat user_word_progress + user_topic_progress
-- ============================================================
CREATE TABLE speaking_session (
    id                  INT        PRIMARY KEY AUTO_INCREMENT,
    user_id             CHAR(36)   NOT NULL,
    topic_id            INT        NULL,              -- NULL = free speak
    is_free_speak       TINYINT(1) NOT NULL DEFAULT 0,
    free_speak_prompt   TEXT       NULL,              -- prompt user tu nhap

    -- Du lieu session
    words_used          JSON       NULL,              -- ["routine","habit",...]
    words_correct       JSON       NULL,              -- tu dung dung trong session
    words_wrong         JSON       NULL,              -- tu dung sai
    turn_count          INT        NOT NULL DEFAULT 0,-- so luot hoi-dap

    -- Effective style da dung (level + goal sau khi tinh)
    effective_style     ENUM('daily','travel','entertainment','work','ielts')
                                   NULL,

    started_at          DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at            DATETIME   NULL,

    INDEX idx_ss_user    (user_id),
    INDEX idx_ss_topic   (topic_id),
    INDEX idx_ss_started (started_at),
    CONSTRAINT fk_ss_user  FOREIGN KEY (user_id)
        REFERENCES users(id)  ON DELETE CASCADE,
    CONSTRAINT fk_ss_topic FOREIGN KEY (topic_id)
        REFERENCES topic(id)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 13. PRONUNCIATION_ATTEMPT
--     Cham diem phat am tung tu
-- ============================================================
CREATE TABLE pronunciation_attempt (
    id                   CHAR(36)     PRIMARY KEY,
    user_id              CHAR(36)     NOT NULL,
    topic_word_id        INT          NOT NULL,
    audio_url            TEXT         NOT NULL,
    overall_score        DECIMAL(5,2) NOT NULL
                             CHECK (overall_score BETWEEN 0 AND 100),
    accuracy_score       DECIMAL(5,2) NULL,
    fluency_score        DECIMAL(5,2) NULL,
    completeness_score   DECIMAL(5,2) NULL,
    ai_provider          VARCHAR(50)  DEFAULT 'azure',
    ai_raw_response      JSON         NULL,
    is_passed            TINYINT(1)   NOT NULL DEFAULT 0,
    created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_attempt_user    (user_id),
    INDEX idx_attempt_word    (topic_word_id),
    INDEX idx_attempt_created (created_at),
    CONSTRAINT fk_attempt_user FOREIGN KEY (user_id)
        REFERENCES users(id)       ON DELETE CASCADE,
    CONSTRAINT fk_attempt_word FOREIGN KEY (topic_word_id)
        REFERENCES topic_word(id)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- 14. PRONUNCIATION_SYLLABLE_SCORE
-- ============================================================
CREATE TABLE pronunciation_syllable_score (
    id               INT          PRIMARY KEY AUTO_INCREMENT,
    attempt_id       CHAR(36)     NOT NULL,
    syllable         VARCHAR(50)  NOT NULL,
    phoneme          VARCHAR(20)  NULL,
    score            DECIMAL(5,2) NOT NULL
                         CHECK (score BETWEEN 0 AND 100),
    error_type       ENUM(
                         'none','mispronunciation','omission',
                         'insertion','unexpected_break'
                     )            NULL,

    INDEX idx_syllable_attempt (attempt_id),
    CONSTRAINT fk_syllable_attempt FOREIGN KEY (attempt_id)
        REFERENCES pronunciation_attempt(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- TRIGGER: auto-update users.updated_at
-- ============================================================
DROP TRIGGER IF EXISTS trg_users_updated_at;
DELIMITER $$
CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
END$$
DELIMITER ;


