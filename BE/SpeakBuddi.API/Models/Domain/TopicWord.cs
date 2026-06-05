using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SpeakBuddi.API.Models.Domain;

[Table("topic_word")]
public class TopicWord
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Column("topic_id")]
    public int TopicId { get; set; }

    [Column("word")]
    public string Word { get; set; } = string.Empty;

    [Column("phonetic")]
    public string? Phonetic { get; set; }

    [Column("part_of_speech")]
    public string? PartOfSpeech { get; set; }

    [Column("definition_vi")]
    public string DefinitionVi { get; set; } = string.Empty;

    [Column("definition_en")]
    public string DefinitionEn { get; set; } = string.Empty;

    [Column("example_en")]
    public string? ExampleEn { get; set; }

    [Column("example_vi")]
    public string? ExampleVi { get; set; }

    [Column("audio_url")]
    public string? AudioUrl { get; set; }

    [Column("image_url")]
    public string? ImageUrl { get; set; }

    [Column("order_index")]
    public int OrderIndex { get; set; } = 0;

    // Navigation
    public Topic? Topic { get; set; }
}
