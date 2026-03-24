// Controllers/PlayerController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    /// <summary>
    /// API controller for managing tennis players
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    public class PlayerController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<PlayerController> _logger;

        /// <summary>
        /// Initializes a new instance of the PlayerController
        /// </summary>
        public PlayerController(ApplicationDbContext context, ILogger<PlayerController> logger)
        {
            _context = context;
            _logger = logger;
        }

        /// <summary>
        /// Gets all players with optional filtering
        /// </summary>
        /// <param name="search">Search by first name, last name, or email</param>
        /// <param name="gender">Filter by gender</param>
        /// <returns>List of players</returns>
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Player>>> GetPlayers(
            [FromQuery] string? search = null,
            [FromQuery] string? gender = null)
        {
            var query = _context.Players
                .AsQueryable();

            if (!string.IsNullOrEmpty(search))
            {
                // ✅ Use null-coalescing to handle nullable string fields
                query = query.Where(p =>
                    (p.FirstName ?? "").Contains(search) ||
                    (p.LastName ?? "").Contains(search) ||
                    (p.Email ?? "").Contains(search));
            }

            if (!string.IsNullOrEmpty(gender))
                query = query.Where(p => (p.Gender ?? "") == gender);

            var players = await query
                .OrderBy(p => p.LastName ?? "")
                .ThenBy(p => p.FirstName ?? "")
                .ToListAsync();

            return Ok(players);
        }

        /// <summary>
        /// Gets a specific player by ID
        /// </summary>
        /// <param name="id">The player ID (Guid)</param>
        /// <returns>The player with tournament registrations</returns>
        /// <response code="200">Player found</response>
        /// <response code="404">Player not found</response>
        [HttpGet("{id}")]
        public async Task<ActionResult<Player>> GetPlayer(Guid id)
        {
            var player = await _context.Players
                .Include(p => p.TournamentRegistrations)
                    .ThenInclude(tr => tr.Tournament)
                .FirstOrDefaultAsync(p => p.PlayerId == id);

            if (player == null)
                return NotFound(new { message = "Player not found" });

            return Ok(player);
        }

        /// <summary>
        /// Searches for players
        /// </summary>
        /// <param name="query">Search query (searches first name, last name, email)</param>
        /// <returns>List of matching players (max 20)</returns>
        [HttpGet("search/{query}")]
        public async Task<ActionResult<IEnumerable<Player>>> SearchPlayers(string query)
        {
            // ✅ Use null-coalescing to handle nullable string fields
            var players = await _context.Players
                .Where(p =>
                    (p.FirstName ?? "").Contains(query) ||
                    (p.LastName ?? "").Contains(query) ||
                    (p.Email ?? "").Contains(query))
                .OrderBy(p => p.LastName ?? "")
                .Take(20)
                .ToListAsync();

            return Ok(players);
        }

        /// <summary>
        /// Gets players filtered by category (age group)
        /// </summary>
        /// <param name="categoryId">The category ID (e.g., 8 for U14 Girls)</param>
        /// <returns>List of players within the age group</returns>
        /// <response code="200">Players found</response>
        /// <response code="400">Invalid category</response>
        [HttpGet("by-category/{categoryId}")]
        public async Task<ActionResult<IEnumerable<Player>>> GetPlayersByCategory(int categoryId)
        {
            try
            {
                // Get the category to find age range
                var category = await _context.Categories
                    .FirstOrDefaultAsync(c => c.CategoryId == categoryId);

                if (category == null)
                    return BadRequest(new { message = "Category not found" });

                // Get all players first (simpler approach)
                var allPlayers = await _context.Players
                    .OrderBy(p => p.LastName ?? "")
                    .ThenBy(p => p.FirstName ?? "")
                    .ToListAsync();

                // Filter by age client-side where age calculation is easier
                var today = DateTime.Today;
                var players = allPlayers
                    .Where(p => 
                    {
                        // Skip players without DateOfBirth
                        if (!p.DateOfBirth.HasValue || p.DateOfBirth > today)
                            return false;

                        var age = CalculateAge(p.DateOfBirth.Value, today);
                        return age >= category.MinAge && 
                               (category.MaxAge == null || age <= category.MaxAge);
                    })
                    .ToList();

                return Ok(players);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting players by category {CategoryId}: {Message}", categoryId, ex.Message);
                return StatusCode(500, new 
                { 
                    message = "An error occurred while retrieving players",
                    error = ex.Message
                });
            }
        }

        /// <summary>
        /// Gets players by age group name (e.g., "U14B", "U14G")
        /// </summary>
        /// <param name="groupType">The group type (U14B, U14G, etc.)</param>
        /// <returns>List of players in that group</returns>
        [HttpGet("by-group/{groupType}")]
        public async Task<ActionResult<IEnumerable<Player>>> GetPlayersByGroupType(string groupType)
        {
            try
            {
                // Determine age range based on groupType
                var (minAge, maxAge) = groupType.ToUpper() switch
                {
                    "U14B" or "U14G" => (10, 13),  // Under 14
                    "U16B" or "U16G" => (14, 15),  // Under 16
                    "U18B" or "U18G" => (16, 17),  // Under 18
                    "ADULT" => (18, 100),          // Adults
                    _ => (0, 100)                  // All ages
                };

                // Get all players first
                var allPlayers = await _context.Players
                    .OrderBy(p => p.LastName ?? "")
                    .ThenBy(p => p.FirstName ?? "")
                    .ToListAsync();

                // Filter by age client-side where age calculation is easier
                var today = DateTime.Today;
                var players = allPlayers
                    .Where(p => 
                    {
                        // Skip players without valid DateOfBirth
                        if (!p.DateOfBirth.HasValue || p.DateOfBirth > today)
                            return false;

                        var age = CalculateAge(p.DateOfBirth.Value, today);
                        return age >= minAge && age <= maxAge;
                    })
                    .ToList();

                return Ok(players);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting players by group type {GroupType}: {Message}", groupType, ex.Message);
                return StatusCode(500, new 
                { 
                    message = "An error occurred while retrieving players",
                    error = ex.Message
                });
            }
        }

        /// <summary>
        /// Helper method to accurately calculate age
        /// </summary>
        private static int CalculateAge(DateTime dateOfBirth, DateTime today)
        {
            var age = today.Year - dateOfBirth.Year;

            // Adjust if birthday hasn't occurred this year
            if (dateOfBirth.Month > today.Month || 
                (dateOfBirth.Month == today.Month && dateOfBirth.Day > today.Day))
            {
                age--;
            }

            return age;
        }

        /// <summary>
        /// Registers/creates a new player
        /// </summary>
        /// <param name="dto">Player registration details</param>
        /// <returns>Created player</returns>
        /// <remarks>
        /// Sample request (MINIMAL INFO REQUIRED):
        /// POST /api/player
        /// {
        ///   "firstName": "Roger",
        ///   "lastName": "Federer",
        ///   "dateOfBirth": "1981-08-08T00:00:00Z",
        ///   "gender": "Male",
        ///   "email": "roger@example.com",
        ///   "nationality": "Swiss",
        ///   "phoneNumber": "+41 123 456",
        ///   "profileImageUrl": "https://example.com/image.jpg"
        /// }
        /// </remarks>
        /// <response code="201">Player registered successfully</response>
        /// <response code="400">Invalid player data</response>
        /// <response code="500">Server error</response>
        [HttpPost]
        public async Task<ActionResult<PlayerResponseDto>> CreatePlayer([FromBody] CreatePlayerDto dto)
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
                        message = "Invalid player data",
                        errors 
                    });
                }

                // Validate email uniqueness
                var existingPlayer = await _context.Players
                    .FirstOrDefaultAsync(p => p.Email == dto.Email);
                if (existingPlayer != null)
                    return BadRequest(new { message = "A player with this email already exists" });

                // Validate age (optional: minimum age requirement)
                int age = 0;
                if (dto.DateOfBirth.HasValue)
                {
                    age = DateTime.Today.Year - dto.DateOfBirth.Value.Year;
                    if (age < 5)
                        return BadRequest(new { message = "Player must be at least 5 years old" });
                }

                // Create player
                var player = new Player
                {
                    PlayerId = Guid.NewGuid(),
                    FirstName = dto.FirstName,
                    LastName = dto.LastName,
                    DateOfBirth = dto.DateOfBirth,
                    Gender = dto.Gender,
                    Email = dto.Email,
                    Nationality = dto.Nationality ?? string.Empty,
                    PhoneNumber = dto.PhoneNumber ?? string.Empty,
                    ProfileImageUrl = dto.ProfileImageUrl ?? string.Empty,
                    RankingStatus = "Unranked",
                    Wins = 0,
                    Losses = 0,
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.Players.Add(player);
                await _context.SaveChangesAsync();

                _logger.LogInformation("Player registered successfully: {PlayerId}", player.PlayerId);

                // Return simplified response
                var response = new PlayerResponseDto
                {
                    PlayerId = player.PlayerId,
                    FirstName = player.FirstName,
                    LastName = player.LastName,
                    FullName = $"{player.FirstName} {player.LastName}",
                    DateOfBirth = player.DateOfBirth,
                    Age = age,
                    Gender = player.Gender,
                    Nationality = player.Nationality,
                    Email = player.Email,
                    PhoneNumber = player.PhoneNumber,
                    ProfileImageUrl = player.ProfileImageUrl,
                    RankingStatus = player.RankingStatus,
                    Wins = player.Wins,
                    Losses = player.Losses,
                    CreatedAt = player.CreatedAt,
                    UpdatedAt = player.UpdatedAt
                };

                return CreatedAtAction(nameof(GetPlayer),
                    new { id = player.PlayerId }, response);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error registering player");
                return StatusCode(500, new 
                { 
                    message = "An error occurred while registering player",
                    error = ex.Message
                });
            }
        }

        // PUT: api/player/{id}
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdatePlayer(Guid id, Player player)
        {
            if (id != player.PlayerId)
                return BadRequest();

            player.UpdatedAt = DateTime.UtcNow;
            _context.Entry(player).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!PlayerExists(id))
                    return NotFound();
                else
                    throw;
            }

            return NoContent();
        }

        // DELETE: api/player/{id}
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeletePlayer(Guid id)
        {
            var player = await _context.Players.FindAsync(id);
            if (player == null)
                return NotFound();

            _context.Players.Remove(player);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool PlayerExists(Guid id)
        {
            return _context.Players.Any(e => e.PlayerId == id);
        }
    }
}