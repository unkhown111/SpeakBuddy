-- ============================================================
--  SpeakBuddi – Seed Data
--  Chạy trong MySQL Workbench sau khi chọn đúng database
-- ============================================================

-- ── 1. LEVELS (A1 → C2)
INSERT IGNORE INTO `level` (id, code, name, order_index, description) VALUES
(1, 'A1', 'Beginner',          1, 'Giao tiếp cơ bản, chào hỏi và giới thiệu bản thân'),
(2, 'A2', 'Elementary',        2, 'Tình huống hàng ngày, mua sắm, hỏi đường'),
(3, 'B1', 'Intermediate',      3, 'Mô tả kinh nghiệm, ý kiến, cảm xúc'),
(4, 'B2', 'Upper Intermediate',4, 'Thảo luận trừu tượng, thuyết phục, tranh luận'),
(5, 'C1', 'Advanced',          5, 'Giao tiếp tự nhiên, linh hoạt, học thuật'),
(6, 'C2', 'Mastery',           6, 'Thành thạo như người bản ngữ');

-- ── 2. TOPICS
INSERT IGNORE INTO `topic` (id, level_id, name, slug, emoji, description, order_index, is_active) VALUES
-- A1 – Beginner
(1,  1, 'Greetings',           'greetings',         '👋', 'Chào hỏi cơ bản',              1, 1),
(2,  1, 'Introductions',       'introductions',     '🤝', 'Giới thiệu bản thân',          2, 1),
(3,  1, 'Numbers & Colors',    'numbers-colors',    '🔢', 'Số đếm và màu sắc',            3, 1),
(4,  1, 'Family',              'family',            '👨‍👩‍👧','Các thành viên gia đình',    4, 1),
(5,  1, 'Daily Routine',       'daily-routine',     '🌅', 'Lịch trình hàng ngày',         5, 1),
(6,  1, 'Food & Drinks',       'food-drinks',       '🍜', 'Đồ ăn và thức uống',           6, 1),
-- A2 – Elementary
(7,  2, 'Shopping',            'shopping',          '🛍️','Mua sắm và giá cả',            1, 1),
(8,  2, 'Directions',          'directions',        '🗺️','Hỏi và chỉ đường',             2, 1),
(9,  2, 'Weather',             'weather',           '⛅', 'Thời tiết và khí hậu',         3, 1),
(10, 2, 'Health & Body',       'health-body',       '💪', 'Sức khỏe và bộ phận cơ thể',   4, 1),
(11, 2, 'Hobbies',             'hobbies',           '🎨', 'Sở thích và thời gian rảnh',   5, 1),
-- B1 – Intermediate
(12, 3, 'Travel & Transport',  'travel-transport',  '✈️', 'Du lịch và phương tiện',       1, 1),
(13, 3, 'Work & Career',       'work-career',       '💼', 'Công việc và nghề nghiệp',     2, 1),
(14, 3, 'Feelings & Emotions', 'feelings-emotions', '😊', 'Cảm xúc và trạng thái',       3, 1),
(15, 3, 'Technology',          'technology',        '💻', 'Công nghệ và thiết bị',        4, 1),
(16, 3, 'Environment',         'environment',       '🌱', 'Môi trường và thiên nhiên',    5, 1),
-- B2 – Upper Intermediate
(17, 4, 'Opinions & Debate',   'opinions-debate',   '💬', 'Tranh luận và ý kiến',         1, 1),
(18, 4, 'Culture & Society',   'culture-society',   '🌍', 'Văn hóa và xã hội',            2, 1),
(19, 4, 'News & Media',        'news-media',        '📰', 'Tin tức và truyền thông',      3, 1),
(20, 4, 'Problem Solving',     'problem-solving',   '🧩', 'Giải quyết vấn đề',            4, 1),
-- C1 – Advanced
(21, 5, 'Academic Discourse',  'academic-discourse','📚', 'Diễn đàn học thuật',           1, 1),
(22, 5, 'Business English',    'business-english',  '📊', 'Tiếng Anh thương mại',         2, 1),
(23, 5, 'Idioms & Phrases',    'idioms-phrases',    '🎭', 'Thành ngữ và cụm từ',          3, 1),
-- C2 – Mastery
(24, 6, 'Nuance & Style',      'nuance-style',      '✍️', 'Phong cách và sắc thái ngôn ngữ', 1, 1),
(25, 6, 'Presentations',       'presentations',     '🎤', 'Thuyết trình chuyên nghiệp',   2, 1),
(26, 6, 'Native-like Speech',  'native-speech',     '🌟', 'Giao tiếp như người bản ngữ',  3, 1);

-- ── 3. TOPIC WORDS
INSERT IGNORE INTO `topic_word`
  (topic_id, word, phonetic, part_of_speech, definition_vi, definition_en, example_en, example_vi, order_index)
VALUES
-- Topic 1: Greetings
(1,'hello',          '/həˈloʊ/',          'phrase', 'Xin chào',            'Used as a greeting',                   'Hello! How are you?',         'Xin chào! Bạn khỏe không?',    1),
(1,'good morning',   '/ɡʊd ˈmɔːrnɪŋ/',   'phrase', 'Chào buổi sáng',      'Greeting used in the morning',         'Good morning, everyone!',     'Chào buổi sáng mọi người!',     2),
(1,'goodbye',        '/ˌɡʊdˈbaɪ/',        'phrase', 'Tạm biệt',            'Said when leaving',                    'Goodbye, see you tomorrow!',  'Tạm biệt, hẹn gặp lại nhé!',   3),
(1,'thank you',      '/θæŋk juː/',        'phrase', 'Cảm ơn',              'Expression of gratitude',              'Thank you for your help.',    'Cảm ơn bạn đã giúp đỡ.',        4),
(1,'please',         '/pliːz/',           'adv.',   'Xin/Làm ơn',          'Used to make requests polite',         'Please sit down.',            'Xin mời ngồi.',                  5),
(1,'sorry',          '/ˈsɒri/',           'adj.',   'Xin lỗi',             'Expression of apology',                'I am sorry for being late.',  'Tôi xin lỗi vì đến trễ.',       6),
(1,'nice to meet you','/naɪs tə miːt juː/','phrase','Rất vui được gặp bạn','Polite greeting on first meeting',     'Nice to meet you, I am Nam.', 'Rất vui được gặp bạn, tôi là Nam.', 7),
(1,'how are you',    '/haʊ ɑːr juː/',     'phrase', 'Bạn có khỏe không',   'Asking about someone''s wellbeing',   'How are you today?',          'Hôm nay bạn có khỏe không?',   8),

-- Topic 2: Introductions
(2,'my name is',  NULL, 'phrase', 'Tên tôi là',      'Introducing yourself',         'My name is Linh.',         'Tên tôi là Linh.',              1),
(2,'I am from',   NULL, 'phrase', 'Tôi đến từ',      'Telling your origin',          'I am from Vietnam.',       'Tôi đến từ Việt Nam.',          2),
(2,'I work as',   NULL, 'phrase', 'Tôi làm việc là', 'Telling your job',             'I work as a teacher.',     'Tôi làm giáo viên.',            3),
(2,'I study',     NULL, 'phrase', 'Tôi học',          'Describing your studies',      'I study at university.',   'Tôi học tại trường đại học.',   4),
(2,'hobby',       '/ˈhɒbi/', 'noun', 'Sở thích',      'An activity done for enjoyment','My hobby is reading.',  'Sở thích của tôi là đọc sách.', 5),
(2,'age',         '/eɪdʒ/', 'noun', 'Tuổi',           'How old someone is',           'My age is 22.',           'Tôi 22 tuổi.',                  6),

-- Topic 3: Numbers & Colors
(3,'one',     '/wʌn/',     'num.',   'Một',             'The number 1',              'I have one dog.',               'Tôi có một con chó.',           1),
(3,'red',     '/rɛd/',     'adj.',   'Màu đỏ',          'The color of blood or fire', 'She has a red bag.',           'Cô ấy có chiếc túi màu đỏ.',   2),
(3,'blue',    '/bluː/',    'adj.',   'Màu xanh dương',  'The color of the sky',       'The sky is blue.',             'Bầu trời màu xanh.',            3),
(3,'ten',     '/tɛn/',     'num.',   'Mười',            'The number 10',              'I have ten books.',             'Tôi có mười quyển sách.',       4),
(3,'yellow',  '/ˈjɛloʊ/', 'adj.',   'Màu vàng',        'The color of the sun',       'The sun is yellow.',            'Mặt trời màu vàng.',            5),
(3,'hundred', '/ˈhʌndrəd/','num.',  'Một trăm',         'The number 100',             'There are a hundred students.','Có một trăm học sinh.',          6),

-- Topic 7: Shopping
(7,'how much', NULL,          'phrase', 'Bao nhiêu tiền', 'Asking about price',                  'How much is this shirt?',    'Áo này giá bao nhiêu?',        1),
(7,'discount', '/ˈdɪskaʊnt/','noun',   'Giảm giá',       'A reduction in price',                'Is there a discount?',       'Có giảm giá không?',           2),
(7,'receipt',  '/rɪˈsiːt/', 'noun',    'Hóa đơn',        'Proof of purchase',                   'Can I have a receipt?',      'Cho tôi xin hóa đơn?',         3),
(7,'cash',     '/kæʃ/',     'noun',    'Tiền mặt',       'Physical money',                      'I will pay by cash.',        'Tôi thanh toán bằng tiền mặt.',4),
(7,'size',     '/saɪz/',    'noun',    'Kích cỡ',        'The measurement of clothing',         'What size do you need?',     'Bạn cần size nào?',            5),
(7,'try on',   NULL,         'v.',     'Mặc thử',        'To wear clothing to check if it fits','Can I try this on?',         'Tôi có thể mặc thử không?',    6);

-- ── 4. TEST USER  (bảng đúng là `users`)
INSERT IGNORE INTO `users` (id, email, password_hash, role, is_verified, created_at, updated_at) VALUES
('test-user-001', 'test@speakbuddi.com', '$2a$11$fakeHashForTesting', 'student', 1, NOW(), NOW());

INSERT IGNORE INTO `user_profile`
  (user_id, display_name, streak_days, total_sessions, total_words_mastered, onboarding_done, created_at, updated_at)
VALUES
('test-user-001', 'Test User', 5, 12, 30, 1, NOW(), NOW());

-- ── 5. USER PROGRESS (topic 1 done, topic 2 done, topic 3 in_progress)
INSERT IGNORE INTO `user_topic_progress`
  (user_id, topic_id, speaking_status, session_count, vocab_status, words_seen, words_mastered,
   started_at, completed_at, last_practiced, updated_at)
VALUES
('test-user-001', 1, 'completed',   5, 'mastered',    8, 8,
  DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), NOW()),
('test-user-001', 2, 'completed',   4, 'mastered',    6, 6,
  DATE_SUB(NOW(), INTERVAL 8 DAY),  DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY), NOW()),
('test-user-001', 3, 'in_progress', 2, 'in_progress', 3, 1,
  DATE_SUB(NOW(), INTERVAL 2 DAY),  NULL,                             DATE_SUB(NOW(), INTERVAL 1 DAY), NOW());
