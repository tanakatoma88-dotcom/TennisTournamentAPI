// Controllers/TournamentController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class TournamentController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<TournamentController> _logger;

        public TournamentController(ApplicationDbContext context, ILogger<TournamentController> logger)
        {
            _context = context;
            _logger = logger;
        }

        // GET: api/tournament
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Tournament>>> GetTournaments(
            [FromQuery] string? status = null,
            [FromQuery] DateTime? fromDate = null,
            [FromQuery] DateTime? toDate = null)
        {
            var query = _context.Tournaments
                .AsQueryable();

            if (!string.IsNullOrEmpty(status))
                query = query.Where(t => t.TournamentStatus == status);

            if (fromDate.HasValue)
                query = query.Where(t => t.StartDate >= fromDate.Value);

            if (toDate.HasValue)
                query = query.Where(t => t.EndDate <= toDate.Value);

            var tournaments = await query
                .OrderByDescending(t => t.StartDate)
                .ToListAsync();

            return Ok(tournaments);
        }

        // GET: api/tournament/{id}
        [HttpGet("{id}")]
        public async Task<ActionResult<Tournament>> GetTournament(Guid id, [FromQuery] bool includeVenue = false)
        {
            var tournamentQuery = _context.Tournaments
                .Include(t => t.Draws)
                    .ThenInclude(d => d.Category)
                .AsQueryable();

            if (includeVenue)
                tournamentQuery = tournamentQuery.Include(t => t.Venue);

            var tournament = await tournamentQuery.FirstOrDefaultAsync(t => t.TournamentId == id);

            if (tournament == null)
                return NotFound();

            return Ok(tournament);
        }

        /// <summary>
        /// Creates a new tournament
        /// </summary>
        /// <param name="dto">Tournament creation details</param>
        /// <returns>Created tournament with ID</returns>
        /// <remarks>
        /// Sample request:
        /// POST /api/tournament
        /// {
        ///   "tournamentName": "Wimbledon 2024",
        ///   "startDate": "2024-06-24T00:00:00Z",
        ///   "endDate": "2024-07-14T00:00:00Z",
        ///   "venueId": "550e8400-e29b-41d4-a716-446655440000",
        ///   "category": "Grand Slam",
        ///   "ageGroup": "18+",
        ///   "tournamentType": "Singles",
        ///   "drawSize": 64,
        ///   "description": "The famous lawn tennis tournament"
        /// }
        /// </remarks>
        [HttpPost]
        public async Task<ActionResult<Tournament>> CreateTournament(CreateTournamentDto dto)
        {
            try
            {
                // Validate model binding
                if (!ModelState.IsValid)
                {
                    var errors = ModelState.Values
                        .SelectMany(v => v.Errors)
                        .Select(e => e.ErrorMessage)
                        .ToList();
                    _logger.LogWarning("Model validation failed: {Errors}", string.Join("; ", errors));
                    return BadRequest(new 
                    { 
                        message = "Invalid tournament data. Ensure numeric fields (drawSize, etc.) are sent as numbers, not strings.",
                        errors 
                    });
                }

                // Validate date range
                if (dto.EndDate <= dto.StartDate)
                    return BadRequest(new { message = "End date must be after start date" });

                // Validate venue exists
                var venueExists = await _context.Venues.AnyAsync(v => v.Id == dto.VenueId);
                if (!venueExists)
                    return BadRequest(new { message = "Specified venue does not exist" });

                var tournament = new Tournament
                {
                    TournamentId = Guid.NewGuid(),
                    TournamentName = dto.TournamentName,
                    StartDate = dto.StartDate,
                    EndDate = dto.EndDate,
                    VenueId = dto.VenueId,
                    Category = dto.Category,
                    AgeGroup = dto.AgeGroup ?? "All",
                    TournamentType = dto.TournamentType,
                    DrawSize = dto.DrawSize > 0 ? dto.DrawSize.ToString() : "32",
                    Description = dto.Description,
                    TournamentStatus = "Upcoming",
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.Tournaments.Add(tournament);
                await _context.SaveChangesAsync();

                _logger.LogInformation("Tournament created successfully: {TournamentId}", tournament.TournamentId);

                return CreatedAtAction(nameof(GetTournament),
                    new { id = tournament.TournamentId }, tournament);
            }
            catch (DbUpdateException dbEx)
            {
                _logger.LogError(dbEx, "Database error while creating tournament");
                return StatusCode(500, new 
                { 
                    message = "Database error occurred while creating tournament",
                    error = dbEx.InnerException?.Message ?? dbEx.Message
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error creating tournament");
                return StatusCode(500, new 
                { 
                    message = "An error occurred while creating tournament",
                    error = ex.Message
                });
            }
        }

        // PUT: api/tournament/{id}
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateTournament(Guid id, Tournament tournament)
        {
            if (id != tournament.TournamentId)
                return BadRequest();

            tournament.UpdatedAt = DateTime.UtcNow;
            _context.Entry(tournament).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!TournamentExists(id))
                    return NotFound();
                else
                    throw;
            }

            return NoContent();
        }

        // DELETE: api/tournament/{id}
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteTournament(Guid id)
        {
            var tournament = await _context.Tournaments.FindAsync(id);
            if (tournament == null)
                return NotFound();

            _context.Tournaments.Remove(tournament);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool TournamentExists(Guid id)
        {
            return _context.Tournaments.Any(e => e.TournamentId == id);
        }
    }
}