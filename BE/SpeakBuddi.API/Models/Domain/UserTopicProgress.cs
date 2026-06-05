using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SpeakBuddi.API.Models.Domain;

[Table("user_topic_progress")]
public class UserTopicProgress
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Column("user_id")]
    public string UserId { get; set; } = string.Empty;

    [Column("topic_id")]
    public int TopicId { get; set; }

    [Column("speaking_status")]
    public string SpeakingStatus { get; set; } = "not_started"; // not_started | in_progress | completed

    [Column("session_count")]
    public int SessionCount { get; set; } = 0;

    [Column("vocab_status")]
    public string VocabStatus { get; set; } = "not_started";

    [Column("words_seen")]
    public int WordsSeen { get; set; } = 0;

    [Column("words_mastered")]
    public int WordsMastered { get; set; } = 0;

    [Column("started_at")]
    public DateTime? StartedAt { get; set; }

    [Column("completed_at")]
    public DateTime? CompletedAt { get; set; }

    [Column("last_practiced")]
    public DateTime? LastPracticed { get; set; }

    [Column("updated_at")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public User? User { get; set; }
    public Topic? Topic { get; set; }
}
