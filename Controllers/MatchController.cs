using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class MatchController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public MatchController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/match/{id}
        [HttpGet("{id}")]
        public async Task<ActionResult<Match>> GetMatch(Guid id)
        {
            var match = await _context.Matches
                .Include(m => m.Player1)
                .Include(m => m.Player2)
                .Include(m => m.Winner)
                .Include(m => m.Sets)
                .FirstOrDefaultAsync(m => m.MatchId == id);

            if (match == null)
                return NotFound();

            return Ok(match);
        }

        // PUT: api/match/{id}/start
        [HttpPut("{id}/start")]
        public async Task<IActionResult> StartMatch(Guid id)
        {
            var match = await _context.Matches.FindAsync(id);
            if (match == null)
                return NotFound();

            // Change status to "Live" (or "InProgress")
            match.Status = "Live";
            match.UpdatedAt = DateTime.UtcNow;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!MatchExists(id))
                    return NotFound();
                else
                    throw;
            }

            return NoContent();
        }

        // PUT: api/match/{id}/sets
        [HttpPut("{id}/sets")]
        public async Task<IActionResult> UpdateMatchSets(Guid id, List<SetDto> setDtos)
        {
            var match = await _context.Matches
                .Include(m => m.Sets)
                .FirstOrDefaultAsync(m => m.MatchId == id);
            if (match == null)
                return NotFound();

            // Remove existing sets
            _context.Sets.RemoveRange(match.Sets);

            // Add new sets
            foreach (var dto in setDtos)
            {
                var set = new Set
                {
                    MatchId = id,
                    SetNumber = dto.SetNumber,
                    Player1Score = dto.Player1Score,
                    Player2Score = dto.Player2Score,
                    TiebreakScore1 = dto.TiebreakScore1,
                    TiebreakScore2 = dto.TiebreakScore2
                };
                _context.Sets.Add(set);
            }

            // Update match status if still Scheduled or Live? We'll keep it as Live.
            if (match.Status != "Completed")
                match.Status = "Live";
            match.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return NoContent();
        }

        // PUT: api/match/{id}/winner/{winnerId}
        [HttpPut("{id}/winner/{winnerId}")]
        public async Task<IActionResult> SetMatchWinner(Guid id, Guid winnerId)
        {
            var match = await _context.Matches.FindAsync(id);
            if (match == null)
                return NotFound();

            // Verify winnerId is one of the players
            if (match.Player1Id != winnerId && match.Player2Id != winnerId)
                return BadRequest("Winner must be one of the players.");

            match.WinnerId = winnerId;
            match.Status = "Completed";
            match.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return NoContent();
        }

        // PUT: api/match/{id}
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateMatch(Guid id, [FromBody] UpdateMatchDto dto)
        {
            var match = await _context.Matches.FindAsync(id);
            if (match == null)
                return NotFound();

            // Update only the fields that are provided
            if (dto.ScheduledDate.HasValue)
                match.ScheduledDate = dto.ScheduledDate.Value;

            if (!string.IsNullOrWhiteSpace(dto.CourtNumber))
                match.CourtNumber = dto.CourtNumber;

            match.UpdatedAt = DateTime.UtcNow;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!MatchExists(id))
                    return NotFound();
                else
                    throw;
            }

            return NoContent();
        }

        private bool MatchExists(Guid id)
        {
            return _context.Matches.Any(e => e.MatchId == id);
        }
    }
}