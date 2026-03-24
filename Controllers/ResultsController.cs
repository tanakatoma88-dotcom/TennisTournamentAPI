// Controllers/ResultsController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;

namespace TennisTournamentAPIs.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ResultsController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ResultsController(ApplicationDbContext context)
        {
            _context = context;
        }

        [HttpGet("tournament/{tournamentId}")]
        public async Task<ActionResult<IEnumerable<object>>> GetTournamentResults(Guid tournamentId)
        {
            var results = await _context.Results
                .Include(r => r.Match)
                    .ThenInclude(m => m.Player1)
                .Include(r => r.Match)
                    .ThenInclude(m => m.Player2)
                .Include(r => r.Winner)
                .Include(r => r.RunnerUp)
                .Where(r => r.Match.TournamentId == tournamentId)
                .OrderByDescending(r => r.CreatedAt)
                .ToListAsync();

            return Ok(results);
        }

        [HttpGet("winners/{tournamentId}")]
        public async Task<ActionResult<IEnumerable<object>>> GetTournamentWinners(Guid tournamentId)
        {
            var winners = await _context.TournamentWinners
                .Include(w => w.Tournament)
                .Include(w => w.Category)
                .Include(w => w.Player1)
                .Include(w => w.Player2)
                .Where(w => w.TournamentId == tournamentId)
                .OrderBy(w => w.Category.CategoryName)
                .Select(w => new
                {
                    w.Tournament.TournamentName,
                    w.Year,
                    Category = w.Category.CategoryName,
                    Winner = w.Player2 == null ?
                        $"{w.Player1.FirstName} {w.Player1.LastName}" :
                        $"{w.Player1.FirstName} {w.Player1.LastName} & {w.Player2.FirstName} {w.Player2.LastName}",
                    w.Score
                })
                .ToListAsync();

            return Ok(winners);
        }

        [HttpGet("historical")]
        public async Task<ActionResult<IEnumerable<object>>> GetHistoricalWinners(
            [FromQuery] string? year = null,
            [FromQuery] string? categoryId = null)
        {
            var query = _context.TournamentWinners
                .Include(w => w.Tournament)
                .Include(w => w.Category)
                .Include(w => w.Player1)
                .Include(w => w.Player2)
                .AsQueryable();

            // Parse year with fallback
            if (!string.IsNullOrEmpty(year) && int.TryParse(year, out int parsedYear))
                query = query.Where(w => w.Year == parsedYear);

            // Parse categoryId with fallback
            if (!string.IsNullOrEmpty(categoryId) && int.TryParse(categoryId, out int parsedCategoryId))
                query = query.Where(w => w.CategoryId == parsedCategoryId);

            var results = await query
                .OrderByDescending(w => w.Year)
                .ThenBy(w => w.Tournament.TournamentName)
                .Select(w => new
                {
                    w.Tournament.TournamentName,
                    w.Year,
                    Category = w.Category.CategoryName,
                    Winner = w.Player2 == null ?
                        $"{w.Player1.FirstName} {w.Player1.LastName}" :
                        $"{w.Player1.FirstName} {w.Player1.LastName} & {w.Player2.FirstName} {w.Player2.LastName}",
                    w.Score
                })
                .ToListAsync();

            return Ok(results);
        }

        [HttpPost]
        public async Task<ActionResult<Result>> CreateResult(Guid matchId, Guid winnerId, string scoreLine)
        {
            var match = await _context.Matches
                .Include(m => m.Player1)
                .Include(m => m.Player2)
                .FirstOrDefaultAsync(m => m.MatchId == matchId);

            if (match == null)
                return NotFound();

            // Update match
            match.WinnerId = winnerId;
            match.Status = "Completed";
            match.UpdatedAt = DateTime.UtcNow;

            // Create result
            var result = new Result
            {
                MatchId = matchId,
                WinnerId = winnerId,
                RunnerUpId = winnerId == match.Player1Id ? match.Player2Id : match.Player1Id,
                ScoreLine = scoreLine,
                CreatedAt = DateTime.UtcNow
            };

            _context.Results.Add(result);
            await _context.SaveChangesAsync();

            // Check if this is the final match
            if (match.Round == "Final")
            {
                await CreateTournamentWinner(match);
            }

            return Ok(result);
        }

        private async Task CreateTournamentWinner(Match match)
        {
            var winner = new TournamentWinner
            {
                TournamentId = match.TournamentId,
                CategoryId = match.CategoryId ?? 0,
                PlayerId1 = match.WinnerId.Value,
                RunnerUpId1 = match.WinnerId == match.Player1Id ? match.Player2Id : match.Player1Id,
                Year = DateTime.Now.Year
            };

            _context.TournamentWinners.Add(winner);
            await _context.SaveChangesAsync();
        }
    }
}