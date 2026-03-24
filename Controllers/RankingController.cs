using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class RankingController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public RankingController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/ranking?playerId=guid&rankingType=ATP
        [HttpGet]
        public async Task<ActionResult<IEnumerable<RankingResponseDto>>> GetRankings(
            [FromQuery] Guid? playerId,
            [FromQuery] string? rankingType)
        {
            var query = _context.Rankings
                .Include(r => r.Player)
                .AsQueryable();

            if (playerId.HasValue)
                query = query.Where(r => r.PlayerId == playerId.Value);

            if (!string.IsNullOrEmpty(rankingType))
                query = query.Where(r => r.RankingType == rankingType);

            var rankings = await query
                .OrderByDescending(r => r.RankingDate)
                .ThenBy(r => r.RankingPosition)
                .Select(r => new RankingResponseDto
                {
                    RankingId = r.RankingId,
                    PlayerId = r.PlayerId,
                    PlayerName = r.Player.FirstName + " " + r.Player.LastName,
                    RankingType = r.RankingType,
                    RankingDate = r.RankingDate,
                    RankingPosition = r.RankingPosition,
                    Points = r.Points,
                    PreviousPosition = r.PreviousPosition,
                    CreatedAt = r.CreatedAt,
                    UpdatedAt = r.UpdatedAt
                })
                .ToListAsync();

            return Ok(rankings);
        }

        // GET: api/ranking/5
        [HttpGet("{id}")]
        public async Task<ActionResult<RankingResponseDto>> GetRanking(int id)
        {
            var ranking = await _context.Rankings
                .Include(r => r.Player)
                .FirstOrDefaultAsync(r => r.RankingId == id);

            if (ranking == null)
                return NotFound();

            var response = new RankingResponseDto
            {
                RankingId = ranking.RankingId,
                PlayerId = ranking.PlayerId,
                PlayerName = ranking.Player.FirstName + " " + ranking.Player.LastName,
                RankingType = ranking.RankingType,
                RankingDate = ranking.RankingDate,
                RankingPosition = ranking.RankingPosition,
                Points = ranking.Points,
                PreviousPosition = ranking.PreviousPosition,
                CreatedAt = ranking.CreatedAt,
                UpdatedAt = ranking.UpdatedAt
            };

            return Ok(response);
        }

        // POST: api/ranking
        [HttpPost]
        public async Task<ActionResult<RankingResponseDto>> CreateRanking(CreateRankingDto dto)
        {
            // Validate player exists
            var player = await _context.Players.FindAsync(dto.PlayerId);
            if (player == null)
                return BadRequest("Invalid PlayerId");

            var ranking = new Ranking
            {
                PlayerId = dto.PlayerId,
                RankingType = dto.RankingType,
                RankingDate = dto.RankingDate,
                RankingPosition = dto.RankingPosition,
                Points = dto.Points,
                PreviousPosition = dto.PreviousPosition,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            _context.Rankings.Add(ranking);
            await _context.SaveChangesAsync();

            var response = new RankingResponseDto
            {
                RankingId = ranking.RankingId,
                PlayerId = ranking.PlayerId,
                PlayerName = player.FirstName + " " + player.LastName,
                RankingType = ranking.RankingType,
                RankingDate = ranking.RankingDate,
                RankingPosition = ranking.RankingPosition,
                Points = ranking.Points,
                PreviousPosition = ranking.PreviousPosition,
                CreatedAt = ranking.CreatedAt,
                UpdatedAt = ranking.UpdatedAt
            };

            return CreatedAtAction(nameof(GetRanking), new { id = ranking.RankingId }, response);
        }

        // PUT: api/ranking/5
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateRanking(int id, UpdateRankingDto dto)
        {
            var ranking = await _context.Rankings.FindAsync(id);
            if (ranking == null)
                return NotFound();

            ranking.RankingType = dto.RankingType;
            ranking.RankingDate = dto.RankingDate;
            ranking.RankingPosition = dto.RankingPosition;
            ranking.Points = dto.Points;
            ranking.PreviousPosition = dto.PreviousPosition;
            ranking.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return NoContent();
        }

        // DELETE: api/ranking/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteRanking(int id)
        {
            var ranking = await _context.Rankings.FindAsync(id);
            if (ranking == null)
                return NotFound();

            _context.Rankings.Remove(ranking);
            await _context.SaveChangesAsync();
            return NoContent();
        }
    }
}