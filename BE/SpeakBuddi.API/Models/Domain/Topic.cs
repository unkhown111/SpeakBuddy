using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SpeakBuddi.API.Models.Domain;

[Table("topic")]
public class Topic
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Column("level_id")]
    public int LevelId { get; set; }

    [Column("name")]
    public string Name { get; set; } = string.Empty;

    [Column("slug")]
    public string Slug { get; set; } = string.Empty;

    [Column("emoji")]
    public string? Emoji { get; set; }

    [Column("description")]
    public string? Description { get; set; }

    [Column("order_index")]
    public int OrderIndex { get; set; } = 0;

    [Column("is_active")]
    public bool IsActive { get; set; } = true;

    // Navigation
    public Level? Level { get; set; }
    public ICollection<TopicWord> Words { get; set; } = new List<TopicWord>();
    public ICollection<UserTopicProgress> UserProgresses { get; set; } = new List<UserTopicProgress>();
}
