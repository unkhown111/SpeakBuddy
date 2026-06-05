using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SpeakBuddi.API.Models.Domain;

[Table("user_profile")]
public class UserProfile
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Column("user_id")]
    public string UserId { get; set; } = string.Empty;

    [Column("display_name")]
    public string DisplayName { get; set; } = string.Empty;

    [Column("avatar_url")]
    public string? AvatarUrl { get; set; }

    [Column("level_id")]
    public int? LevelId { get; set; }

    [Column("starting_topic_id")]
    public int? StartingTopicId { get; set; }

    [Column("goal")]
    public string? Goal { get; set; }

    [Column("onboarding_done")]
    public bool OnboardingDone { get; set; } = false;

    [Column("onboarding_step")]
    public int OnboardingStep { get; set; } = 1;

    [Column("streak_days")]
    public int StreakDays { get; set; } = 0;

    [Column("longest_streak")]
    public int LongestStreak { get; set; } = 0;

    [Column("last_practiced")]
    public DateTime? LastPracticed { get; set; }

    [Column("total_sessions")]
    public int TotalSessions { get; set; } = 0;

    [Column("total_words_mastered")]
    public int TotalWordsMastered { get; set; } = 0;

    [Column("created_at")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [Column("updated_at")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public User? User { get; set; }
    public Level? Level { get; set; }
}
