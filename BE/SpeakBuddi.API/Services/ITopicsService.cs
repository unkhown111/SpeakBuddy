using SpeakBuddi.API.Models.Dto;

namespace SpeakBuddi.API.Services;

public interface ITopicsService
{
    /// <summary>Trả về tất cả levels kèm topics — dùng cho Roadmap</summary>
    Task<List<LevelWithTopicsDto>> GetAllWithLevelsAsync();

    /// <summary>Roadmap của 1 user cụ thể (có state done/current/locked)</summary>
    Task<List<RoadmapLevelDto>> GetRoadmapAsync(string userId);

    /// <summary>Lấy chi tiết 1 topic kèm toàn bộ words</summary>
    Task<TopicDetailDto?> GetByIdAsync(int topicId);

    /// <summary>Lấy chỉ words của 1 topic</summary>
    Task<List<WordDto>> GetWordsAsync(int topicId);
}
