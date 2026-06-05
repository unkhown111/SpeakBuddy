namespace SpeakBuddi.API.Models.Dto;

// ── Word item trong topic
public class WordDto
{
    public int    Id           { get; set; }
    public string Word         { get; set; } = string.Empty;
    public string? Phonetic    { get; set; }
    public string? PartOfSpeech { get; set; }
    public string DefinitionVi { get; set; } = string.Empty;
    public string DefinitionEn { get; set; } = string.Empty;
    public string? ExampleEn   { get; set; }
    public string? ExampleVi   { get; set; }
    public string? AudioUrl    { get; set; }
    public string? ImageUrl    { get; set; }
    public int    OrderIndex   { get; set; }
}

// ── Topic tóm tắt (dùng trong roadmap list)
public class TopicDto
{
    public int    Id          { get; set; }
    public string Name        { get; set; } = string.Empty;
    public string Slug        { get; set; } = string.Empty;
    public string? Emoji      { get; set; }
    public string? Description { get; set; }
    public int    OrderIndex  { get; set; }
    public int    LevelId     { get; set; }
    public string LevelName   { get; set; } = string.Empty;
    public string LevelCode   { get; set; } = string.Empty;
    public int    WordCount   { get; set; }
}

// ── Topic đầy đủ kèm danh sách words
public class TopicDetailDto : TopicDto
{
    public List<WordDto> Words { get; set; } = new();
}

// ── Level kèm danh sách topics (dùng cho roadmap)
public class LevelWithTopicsDto
{
    public int    Id          { get; set; }
    public string Code        { get; set; } = string.Empty;
    public string Name        { get; set; } = string.Empty;
    public int    OrderIndex  { get; set; }
    public string? Description { get; set; }
    public List<TopicDto> Topics { get; set; } = new();
}

// ── Topic trong roadmap có kèm state của user (done / current / locked)
public class RoadmapTopicDto : TopicDto
{
    /// <summary>done | current | locked</summary>
    public string State        { get; set; } = "locked";
    public string SpeakStatus  { get; set; } = "not_started";
    public int    WordsMastered { get; set; } = 0;
}

// ── Level kèm roadmap topics (có state của user)
public class RoadmapLevelDto
{
    public int    Id          { get; set; }
    public string Code        { get; set; } = string.Empty;
    public string Name        { get; set; } = string.Empty;
    public int    OrderIndex  { get; set; }
    public string? Description { get; set; }
    public List<RoadmapTopicDto> Topics { get; set; } = new();
}

