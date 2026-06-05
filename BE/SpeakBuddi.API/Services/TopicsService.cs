using Microsoft.EntityFrameworkCore;
using SpeakBuddi.API.Data;
using SpeakBuddi.API.Models.Dto;

namespace SpeakBuddi.API.Services;

public class TopicsService : ITopicsService
{
    private readonly AppDbContext _db;

    public TopicsService(AppDbContext db) => _db = db;

    // ── Lấy tất cả Levels kèm Topics (cho Roadmap dashboard)
    public async Task<List<LevelWithTopicsDto>> GetAllWithLevelsAsync()
    {
        var levels = await _db.Levels
            .Include(l => l.Topics
                .Where(t => t.IsActive)
                .OrderBy(t => t.OrderIndex))
            .ThenInclude(t => t.Words)
            .OrderBy(l => l.OrderIndex)
            .AsNoTracking()
            .ToListAsync();

        return levels.Select(l => new LevelWithTopicsDto
        {
            Id          = l.Id,
            Code        = l.Code,
            Name        = l.Name,
            OrderIndex  = l.OrderIndex,
            Description = l.Description,
            Topics      = l.Topics.Select(t => new TopicDto
            {
                Id          = t.Id,
                Name        = t.Name,
                Slug        = t.Slug,
                Emoji       = t.Emoji,
                Description = t.Description,
                OrderIndex  = t.OrderIndex,
                LevelId     = t.LevelId,
                LevelName   = l.Name,
                LevelCode   = l.Code,
                WordCount   = t.Words.Count,
            }).ToList(),
        }).ToList();
    }

    // ── Lấy chi tiết 1 topic kèm words
    public async Task<TopicDetailDto?> GetByIdAsync(int topicId)
    {
        var topic = await _db.Topics
            .Include(t => t.Level)
            .Include(t => t.Words.OrderBy(w => w.OrderIndex))
            .AsNoTracking()
            .FirstOrDefaultAsync(t => t.Id == topicId && t.IsActive);

        if (topic == null) return null;

        return new TopicDetailDto
        {
            Id          = topic.Id,
            Name        = topic.Name,
            Slug        = topic.Slug,
            Emoji       = topic.Emoji,
            Description = topic.Description,
            OrderIndex  = topic.OrderIndex,
            LevelId     = topic.LevelId,
            LevelName   = topic.Level?.Name ?? "",
            LevelCode   = topic.Level?.Code ?? "",
            WordCount   = topic.Words.Count,
            Words       = topic.Words.Select(MapWord).ToList(),
        };
    }

    // ── Lấy chỉ words của 1 topic
    public async Task<List<WordDto>> GetWordsAsync(int topicId)
    {
        var words = await _db.TopicWords
            .Where(w => w.TopicId == topicId)
            .OrderBy(w => w.OrderIndex)
            .AsNoTracking()
            .ToListAsync();

        return words.Select(MapWord).ToList();
    }

    // ── Roadmap của 1 user: topics kèm state (done / current / locked)
    // Logic:
    //   1. Lấy level_id + starting_topic_id từ user_profile
    //   2. Lấy tất cả levels ≤ level của user (các cấp từ dễ đến hiện tại)
    //   3. completedAt IS NOT NULL → "done"
    //   4. Topic đầu tiên chưa done (ưu tiên starting_topic_id) → "current"
    //   5. Còn lại → "locked"
    public async Task<List<RoadmapLevelDto>> GetRoadmapAsync(string userId)
    {
        // B1: Lấy profile của user
        var profile = await _db.UserProfiles
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.UserId == userId);

        if (profile == null || profile.LevelId == null)
            return new List<RoadmapLevelDto>();

        // B2: Lấy order_index của level hiện tại của user
        var userLevelOrder = await _db.Levels
            .Where(l => l.Id == profile.LevelId)
            .Select(l => l.OrderIndex)
            .FirstOrDefaultAsync();

        // B3: Lấy tất cả levels từ level của user TRỞ LÊN (OrderIndex >= userLevelOrder)
        //     User B1 → thấy B1, B2, C1, C2 (bắt đầu bằng First Day at Work)
        //     User A2 → thấy A2, B1, B2... (bắt đầu bằng Daily Habits)
        var levels = await _db.Levels
            .Where(l => l.OrderIndex >= userLevelOrder)
            .Include(l => l.Topics
                .Where(t => t.IsActive)
                .OrderBy(t => t.OrderIndex))
            .ThenInclude(t => t.Words)
            .OrderBy(l => l.OrderIndex)
            .AsNoTracking()
            .ToListAsync();

        // B4: Lấy toàn bộ progress của user — load 1 lần, tránh N+1 query
        var progressList = await _db.UserTopicProgresses
            .Where(p => p.UserId == userId)
            .AsNoTracking()
            .ToListAsync();

        // Map nhanh: topicId → progress record
        var progressMap = progressList.ToDictionary(p => p.TopicId);

        // Set các topicId đã hoàn thành (completed_at IS NOT NULL)
        var completedTopicIds = progressList
            .Where(p => p.CompletedAt != null)
            .Select(p => p.TopicId)
            .ToHashSet();

        // B5: Xác định "current" topic
        // Ưu tiên dùng starting_topic_id từ profile (được set lúc onboarding)
        // Nếu không có → tìm topic đầu tiên trong roadmap chưa done
        var allTopicIds = levels
            .SelectMany(l => l.Topics)
            .Select(t => t.Id)
            .ToList();

        int? currentTopicId = profile.StartingTopicId.HasValue
            && allTopicIds.Contains(profile.StartingTopicId.Value)
            && !completedTopicIds.Contains(profile.StartingTopicId.Value)
                ? profile.StartingTopicId
                : allTopicIds.FirstOrDefault(id => !completedTopicIds.Contains(id));

        // B6: Map sang RoadmapLevelDto với state cho từng topic
        return levels.Select(lv => new RoadmapLevelDto
        {
            Id          = lv.Id,
            Code        = lv.Code,
            Name        = lv.Name,
            OrderIndex  = lv.OrderIndex,
            Description = lv.Description,
            Topics      = lv.Topics.Select(t =>
            {
                progressMap.TryGetValue(t.Id, out var prog);

                var state = completedTopicIds.Contains(t.Id) ? "done"
                          : t.Id == currentTopicId           ? "current"
                          :                                    "locked";

                return new RoadmapTopicDto
                {
                    Id           = t.Id,
                    Name         = t.Name,
                    Slug         = t.Slug,
                    Emoji        = t.Emoji,
                    Description  = t.Description,
                    OrderIndex   = t.OrderIndex,
                    LevelId      = t.LevelId,
                    LevelName    = lv.Name,
                    LevelCode    = lv.Code,
                    WordCount    = t.Words.Count,
                    State        = state,
                    SpeakStatus  = prog?.SpeakingStatus ?? "not_started",
                    WordsMastered = prog?.WordsMastered ?? 0,
                };
            }).ToList(),
        }).ToList();
    }

    // ── Helper map entity → DTO
    private static WordDto MapWord(Models.Domain.TopicWord w) => new()
    {
        Id           = w.Id,
        Word         = w.Word,
        Phonetic     = w.Phonetic,
        PartOfSpeech = w.PartOfSpeech,
        DefinitionVi = w.DefinitionVi,
        DefinitionEn = w.DefinitionEn,
        ExampleEn    = w.ExampleEn,
        ExampleVi    = w.ExampleVi,
        AudioUrl     = w.AudioUrl,
        ImageUrl     = w.ImageUrl,
        OrderIndex   = w.OrderIndex,
    };
}
