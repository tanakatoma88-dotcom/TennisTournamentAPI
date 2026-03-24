// Controllers/NewsController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    /// <summary>
    /// API controller for managing news articles
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    public class NewsController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<NewsController> _logger;

        /// <summary>
        /// Initializes a new instance of the NewsController
        /// </summary>
        public NewsController(ApplicationDbContext context, ILogger<NewsController> logger)
        {
            _context = context;
            _logger = logger;
        }

        /// <summary>
        /// Gets paginated news articles with optional category filtering
        /// </summary>
        /// <param name="category">Filter by category (optional)</param>
        /// <param name="page">Page number (default: 1) - Can be number or string</param>
        /// <param name="pageSize">Items per page (default: 10) - Can be number or string</param>
        /// <returns>List of news articles</returns>
        [HttpGet]
        public async Task<ActionResult<IEnumerable<News>>> GetNews(
            [FromQuery] string? category = null,
            [FromQuery] string? page = "1",
            [FromQuery] string? pageSize = "10")
        {
            try
            {
                // Parse page and pageSize with fallbacks to handle string inputs
                int pageNum = 1;
                int pageSizeNum = 10;

                if (!string.IsNullOrEmpty(page))
                {
                    if (!int.TryParse(page, out int parsedPage))
                    {
                        _logger.LogWarning("Invalid page parameter: {Page}", page);
                        pageNum = 1;
                    }
                    else
                    {
                        pageNum = parsedPage > 0 ? parsedPage : 1;
                    }
                }

                if (!string.IsNullOrEmpty(pageSize))
                {
                    if (!int.TryParse(pageSize, out int parsedPageSize))
                    {
                        _logger.LogWarning("Invalid pageSize parameter: {PageSize}", pageSize);
                        pageSizeNum = 10;
                    }
                    else
                    {
                        pageSizeNum = parsedPageSize > 0 ? parsedPageSize : 10;
                    }
                }

                var query = _context.News.AsQueryable();

                if (!string.IsNullOrEmpty(category))
                    query = query.Where(n => n.Category == category);

                var totalCount = await query.CountAsync();

                var news = await query
                    .OrderByDescending(n => n.PublishedDate)
                    .Skip((pageNum - 1) * pageSizeNum)
                    .Take(pageSizeNum)
                    .ToListAsync();

                Response.Headers.Add("X-Total-Count", totalCount.ToString());
                Response.Headers.Add("X-Page", pageNum.ToString());
                Response.Headers.Add("X-PageSize", pageSizeNum.ToString());

                return Ok(news);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving news: {Message}", ex.Message);
                return StatusCode(500, new { message = "An error occurred while retrieving news", error = ex.Message });
            }
        }

        /// <summary>
        /// Gets a specific news article by ID
        /// </summary>
        /// <param name="id">The news ID (Guid)</param>
        /// <returns>The news article</returns>
        /// <response code="200">News found</response>
        /// <response code="404">News not found</response>
        [HttpGet("{id}")]
        public async Task<ActionResult<News>> GetNewsItem(Guid id)
        {
            var news = await _context.News
                .FirstOrDefaultAsync(n => n.NewsId == id);

            if (news == null)
                return NotFound(new { message = "News article not found" });

            return Ok(news);
        }

        /// <summary>
        /// Creates a new news article
        /// </summary>
        /// <param name="dto">News creation details</param>
        /// <returns>Created news article</returns>
        /// <remarks>
        /// Sample request:
        /// POST /api/news
        /// {
        ///   "title": "Wimbledon 2024 Final Results",
        ///   "content": "Roger Federer wins Wimbledon...",
        ///   "category": "Tournament Results",
        ///   "imageUrl": "https://example.com/image.jpg"
        /// }
        /// </remarks>
        /// <response code="201">News created successfully</response>
        /// <response code="400">Invalid news data</response>
        /// <response code="500">Server error</response>
        [HttpPost]
        public async Task<ActionResult<News>> CreateNews([FromBody] CreateNewsDto dto)
        {
            try
            {
                if (!ModelState.IsValid)
                {
                    var errors = ModelState.Values
                        .SelectMany(v => v.Errors)
                        .Select(e => e.ErrorMessage)
                        .ToList();
                    return BadRequest(new { message = "Invalid news data", errors });
                }

                // Get current user name from JWT token
                var userName = User.FindFirst(ClaimTypes.Name)?.Value;

                var news = new News
                {
                    NewsId = Guid.NewGuid(),
                    Title = dto.Title,
                    Content = dto.Content,
                    Category = dto.Category ?? "General",
                    ImageUrl = dto.ImageUrl ?? string.Empty,
                    AuthorName = userName ?? "Anonymous",
                    PublishedDate = DateTime.UtcNow,
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.News.Add(news);
                await _context.SaveChangesAsync();

                _logger.LogInformation("News article created: {NewsId}", news.NewsId);

                return CreatedAtAction(nameof(GetNewsItem),
                    new { id = news.NewsId }, news);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error creating news");
                return StatusCode(500, new { message = "An error occurred while creating news" });
            }
        }

        /// <summary>
        /// Updates a news article
        /// </summary>
        /// <param name="id">The news ID to update</param>
        /// <param name="news">Updated news data</param>
        /// <returns>No content on success</returns>
        /// <response code="204">News updated successfully</response>
        /// <response code="400">News ID mismatch</response>
        /// <response code="404">News not found</response>
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateNews(Guid id, [FromBody] News news)
        {
            try
            {
                if (id != news.NewsId)
                    return BadRequest(new { message = "News ID mismatch" });

                news.UpdatedAt = DateTime.UtcNow;
                _context.Entry(news).State = EntityState.Modified;

                await _context.SaveChangesAsync();
                return NoContent();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!NewsExists(id))
                    return NotFound(new { message = "News not found" });
                return StatusCode(500, new { message = "Concurrency error" });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error updating news");
                return StatusCode(500, new { message = "An error occurred while updating news" });
            }
        }

        /// <summary>
        /// Deletes a news article
        /// </summary>
        /// <param name="id">The news ID to delete</param>
        /// <returns>No content on success</returns>
        /// <response code="204">News deleted successfully</response>
        /// <response code="404">News not found</response>
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteNews(Guid id)
        {
            try
            {
                var news = await _context.News.FindAsync(id);
                if (news == null)
                    return NotFound(new { message = "News not found" });

                _context.News.Remove(news);
                await _context.SaveChangesAsync();

                _logger.LogInformation("News deleted: {NewsId}", id);
                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error deleting news");
                return StatusCode(500, new { message = "An error occurred while deleting news" });
            }
        }

        /// <summary>
        /// Checks if a news article exists
        /// </summary>
        private bool NewsExists(Guid id)
        {
            return _context.News.Any(e => e.NewsId == id);
        }
    }
}
