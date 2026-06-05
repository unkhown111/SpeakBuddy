using Microsoft.AspNetCore.Mvc;
using SpeakBuddi.API.Services;

namespace SpeakBuddi.API.Controllers;

[ApiController]
[Route("api/topics")]
public class TopicsController : ControllerBase
{
    private readonly ITopicsService _topicsService;

    public TopicsController(ITopicsService topicsService)
        => _topicsService = topicsService;

    /// <summary>
    /// GET /api/topics
    /// Trả về tất cả levels kèm topics — dùng cho Roadmap trên dashboard (public)
    /// </summary>
    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var result = await _topicsService.GetAllWithLevelsAsync();
        return Ok(result);
    }

    /// <summary>
    /// GET /api/topics/roadmap/{userId}
    /// Roadmap đầy đủ kèm state (done/current/locked) của user — dùng để test khi chưa có auth
    /// </summary>
    [HttpGet("roadmap/{userId}")]
    public async Task<IActionResult> GetRoadmap(string userId)
    {
        var result = await _topicsService.GetRoadmapAsync(userId);
        return Ok(result);
    }

    /// <summary>
    /// GET /api/topics/{id}
    /// Chi tiết 1 topic kèm toàn bộ words (public)
    /// </summary>
    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id)
    {
        var result = await _topicsService.GetByIdAsync(id);
        if (result == null)
            return NotFound(new { message = $"Topic {id} không tồn tại hoặc không hoạt động." });

        return Ok(result);
    }

    /// <summary>
    /// GET /api/topics/{id}/words
    /// Chỉ lấy danh sách words của 1 topic (public)
    /// </summary>
    [HttpGet("{id:int}/words")]
    public async Task<IActionResult> GetWords(int id)
    {
        var result = await _topicsService.GetWordsAsync(id);
        return Ok(result);
    }
}
