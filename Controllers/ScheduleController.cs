// Controllers/ScheduleController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;

namespace TennisTournamentAPIs.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ScheduleController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ScheduleController(ApplicationDbContext context)
        {
            _context = context;
        }

        [HttpGet("order-of-play/{tournamentId}")]
        public async Task<ActionResult<IEnumerable<object>>> GetOrderOfPlay(Guid tournamentId)
        {
            var schedules = await _context.Schedules
                .Include(s => s.Match)
                    .ThenInclude(m => m.Player1)
                .Include(s => s.Match)
                    .ThenInclude(m => m.Player2)
                .Include(s => s.Match)
                    .ThenInclude(m => m.Category)
                .Where(s => s.TournamentId == tournamentId)
                .OrderBy(s => s.ScheduledDate)
                .ThenBy(s => s.ScheduledTime)
                .ThenBy(s => s.CourtNumber)
                .Select(s => new
                {
                    s.ScheduleId,
                    s.ScheduledDate,
                    s.ScheduledTime,
                    s.CourtNumber,
                    s.Session,
                    Match = new
                    {
                        s.Match.MatchId,
                        s.Match.Round,
                        Player1 = s.Match.Player1 != null ?
                            $"{s.Match.Player1.FirstName} {s.Match.Player1.LastName}" : "TBD",
                        Player2 = s.Match.Player2 != null ?
                            $"{s.Match.Player2.FirstName} {s.Match.Player2.LastName}" : "TBD",
                        Category = s.Match.Category.CategoryName
                    },
                    s.Notes
                })
                .ToListAsync();

            return Ok(schedules);
        }

        [HttpGet("tournament/{tournamentId}")]
        public async Task<ActionResult<IEnumerable<Match>>> GetTournamentSchedule(Guid tournamentId)
        {
            var matches = await _context.Matches
                .Include(m => m.Player1)
                .Include(m => m.Player2)
                .Include(m => m.Category)
                .Include(m => m.Venue)
                .Where(m => m.TournamentId == tournamentId)
                .OrderBy(m => m.ScheduledDate)
                .ToListAsync();

            return Ok(matches);
        }

        [HttpPost("schedule-match")]
        public async Task<IActionResult> ScheduleMatch(Guid matchId, DateTime scheduledDate, string courtNumber)
        {
            var match = await _context.Matches.FindAsync(matchId);
            if (match == null)
                return NotFound();

            match.ScheduledDate = scheduledDate;
            match.CourtNumber = courtNumber;
            match.Status = "Scheduled";
            match.UpdatedAt = DateTime.UtcNow;

            // Create schedule entry
            var schedule = new Schedule
            {
                TournamentId = match.TournamentId,
                MatchId = matchId,
                ScheduledDate = scheduledDate.Date,
                ScheduledTime = scheduledDate.TimeOfDay,
                CourtNumber = courtNumber
            };

            _context.Schedules.Add(schedule);
            await _context.SaveChangesAsync();

            return Ok(match);
        }
    }
}