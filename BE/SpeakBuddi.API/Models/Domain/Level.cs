using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SpeakBuddi.API.Models.Domain;

[Table("level")]
public class Level
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Column("code")]
    public string Code { get; set; } = string.Empty; // A1, A2, B1...

    [Column("name")]
    public string Name { get; set; } = string.Empty; // Beginner, Elementary...

    [Column("order_index")]
    public int OrderIndex { get; set; }

    [Column("description")]
    public string? Description { get; set; }

    // Navigation
    public ICollection<Topic> Topics { get; set; } = new List<Topic>();
}
