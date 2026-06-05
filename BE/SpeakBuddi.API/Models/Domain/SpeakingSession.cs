using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SpeakBuddi.API.Models.Domain;

[Table("speaking_session")]
public class SpeakingSession
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Column("user_id")]
    public string UserId { get; set; } = string.Empty;

    [Column("topic_id")]
    public int? TopicId { get; set; }

    [Column("is_free_speak")]
    public bool IsFreeSpeak { get; set; } = false;

    [Column("words_used")]
    public string? WordsUsed { get; set; } // JSON string

    [Column("words_correct")]
    public string? WordsCorrect { get; set; } // JSON string

    [Column("words_wrong")]
    public string? WordsWrong { get; set; } // JSON string

    [Column("turn_count")]
    public int TurnCount { get; set; } = 0;

    [Column("effective_style")]
    public string? EffectiveStyle { get; set; }

    [Column("started_at")]
    public DateTime StartedAt { get; set; } = DateTime.UtcNow;

    [Column("ended_at")]
    public DateTime? EndedAt { get; set; }

    // Navigation
    public User? User { get; set; }
    public Topic? Topic { get; set; }
}
