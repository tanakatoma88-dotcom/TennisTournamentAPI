// Controllers/DrawController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Newtonsoft.Json;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    /// <summary>
    /// API controller for managing tournament draws
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    public class DrawController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<DrawController> _logger;

        /// <summary>
        /// Initializes a new instance of the DrawController
        /// </summary>
        public DrawController(ApplicationDbContext context, ILogger<DrawController> logger)
        {
            _context = context;
            _logger = logger;
        }

        /// <summary>
        /// Generates a tournament draw using raw SQL to avoid type casting issues
        /// </summary>
        [HttpPost("generate2")]
        public async Task<ActionResult<Draw>> GenerateDraw2([FromBody] CreateDrawDto dto)
        {
            try
            {
                if (dto == null)
                {
                    _logger.LogWarning("GenerateDraw2 called with null DTO");
                    return BadRequest(new { message = "Invalid request body" });
                }

                _logger.LogInformation("GenerateDraw2 (raw SQL) called: TournamentId={TournamentId}, CategoryId={CategoryId}, DrawSize={DrawSize}", 
                    dto.TournamentId, dto.CategoryId, dto.DrawSize);

                // Validate tournament exists using raw SQL
                var tournamentExists = await _context.Database
                    .SqlQuery<int>($"SELECT COUNT(*) FROM Tournaments WHERE Id = {dto.TournamentId}")
                    .FirstOrDefaultAsync();

                if (tournamentExists == 0)
                {
                    _logger.LogWarning("Tournament not found: {TournamentId}", dto.TournamentId);
                    return NotFound(new { message = $"Tournament with ID {dto.TournamentId} not found" });
                }

                // Validate category exists
                var category = await _context.Categories
                    .FirstOrDefaultAsync(c => c.CategoryId == dto.CategoryId);

                if (category == null)
                {
                    _logger.LogWarning("Category not found: {CategoryId}", dto.CategoryId);
                    return NotFound(new { message = $"Category with ID {dto.CategoryId} not found" });
                }

                // Validate drawSize is a power of 2
                if (!IsPowerOfTwo(dto.DrawSize))
                {
                    _logger.LogWarning("Invalid draw size: {DrawSize}", dto.DrawSize);
                    return BadRequest(new { message = $"Draw size must be a power of 2 (2, 4, 8, 16, 32, 64, 128)" });
                }

                // Get registered players using raw SQL
                var playerIdList = await _context.Database
                    .SqlQuery<Guid>($@"
                        SELECT PlayerId FROM TournamentRegistrations 
                        WHERE TournamentId = {dto.TournamentId} 
                        AND CategoryId = {dto.CategoryId} 
                        AND Status = 'Registered'")
                    .ToListAsync();

                _logger.LogInformation("Found {PlayerCount} registered players", playerIdList.Count);

                if (playerIdList.Count < dto.DrawSize)
                {
                    _logger.LogWarning("Not enough players for draw size {DrawSize}: {PlayerCount} registered", dto.DrawSize, playerIdList.Count);
                    return BadRequest(new { message = $"Not enough registered players for draw size {dto.DrawSize}. Need {dto.DrawSize}, found {playerIdList.Count}" });
                }

                // Get player details with rankings
                var players = await _context.Players
                    .Where(p => playerIdList.Contains(p.PlayerId))
                    .OrderBy(p => p.RankingStatus)
                    .Take(dto.DrawSize)
                    .ToListAsync();

                // Create draw
                var draw = new Draw
                {
                    TournamentId = dto.TournamentId,
                    CategoryId = dto.CategoryId,
                    DrawType = "Knockout",
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.Draws.Add(draw);
                await _context.SaveChangesAsync();

                // Generate bracket structure
                var drawStructure = GenerateBracket(players, dto.DrawSize);
                draw.DrawStructure = JsonConvert.SerializeObject(drawStructure);

                // Create draw entries
                int position = 1;
                foreach (var player in players.Take(dto.DrawSize))
                {
                    _context.DrawEntries.Add(new DrawEntry
                    {
                        DrawId = draw.DrawId,
                        PlayerId1 = player.PlayerId,
                        EntryPosition = position,
                        SeedRank = position
                    });
                    position++;
                }

                // Save entries before generating matches
                await _context.SaveChangesAsync();

                // Generate matches
                if (int.TryParse(dto.DrawSize.ToString(), out int drawSizeInt))
                {
                    GenerateMatches(draw.DrawId, dto.TournamentId, dto.CategoryId, drawSizeInt);
                }
                else
                {
                    _logger.LogWarning("Invalid draw size value: {DrawSize}", dto.DrawSize);
                    return BadRequest(new { message = $"Invalid draw size: {dto.DrawSize}" });
                }

                await _context.SaveChangesAsync();

                _logger.LogInformation("Draw generated successfully (raw SQL): DrawId={DrawId}", draw.DrawId);

                return Ok(new { message = "Draw generated successfully", drawId = draw.DrawId, draw });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error generating draw (GenerateDraw2)");
                return StatusCode(500, new 
                { 
                    message = "An error occurred while generating draw",
                    error = ex.Message
                });
            }
        }

        /// <summary>
        /// Generates a tournament draw
        /// </summary>
        /// <param name="dto">Draw generation details</param>
        /// <returns>Created draw</returns>
        /// <remarks>
        /// Sample request:
        /// POST /api/draw/generate
        /// {
        ///   "tournamentId": "550e8400-e29b-41d4-a716-446655440000",
        ///   "categoryId": 1,
        ///   "drawSize": 32
        /// }
        /// </remarks>
        /// <response code="200">Draw generated successfully</response>
        /// <response code="404">Tournament or Category not found</response>
        /// <response code="400">Invalid draw data or not enough players</response>
        [HttpPost("generate")]
        public async Task<ActionResult<Draw>> GenerateDraw([FromBody] CreateDrawDto dto)
        {
            try
            {
                // Validate DTO was deserialized correctly
                if (dto == null)
                {
                    _logger.LogWarning("GenerateDraw called with null DTO");
                    return BadRequest(new { message = "Invalid request body" });
                }

                _logger.LogInformation("GenerateDraw called: TournamentId={TournamentId}, CategoryId={CategoryId}, DrawSize={DrawSize}", 
                    dto.TournamentId, dto.CategoryId, dto.DrawSize);

                // Validate tournament exists
                var tournament = await _context.Tournaments
                    .FirstOrDefaultAsync(t => t.TournamentId == dto.TournamentId);

                if (tournament == null)
                {
                    _logger.LogWarning("Tournament not found: {TournamentId}", dto.TournamentId);
                    return NotFound(new { message = $"Tournament with ID {dto.TournamentId} not found" });
                }

                // Validate category exists
                var category = await _context.Categories
                    .FirstOrDefaultAsync(c => c.CategoryId == dto.CategoryId);

                if (category == null)
                {
                    _logger.LogWarning("Category not found: {CategoryId}", dto.CategoryId);
                    return NotFound(new { message = $"Category with ID {dto.CategoryId} not found" });
                }

                // Validate drawSize is a power of 2
                if (!IsPowerOfTwo(dto.DrawSize))
                {
                    _logger.LogWarning("Invalid draw size: {DrawSize}", dto.DrawSize);
                    return BadRequest(new { message = $"Draw size must be a power of 2 (2, 4, 8, 16, 32, 64, 128)" });
                }

                // Get registered players for this tournament and category
                // Use AsEnumerable() to handle potential type mismatches in the database
                var registeredPlayers = await _context.TournamentRegistrations
                    .Where(r => r.TournamentId == dto.TournamentId)
                    .ToListAsync(); // Load all first to avoid type casting issues

                registeredPlayers = registeredPlayers
                    .Where(r => r.CategoryId == dto.CategoryId &&
                               r.Status == "Registered")
                    .ToList();

                var playerIds = registeredPlayers.Select(r => r.PlayerId).ToList();

                _logger.LogInformation("Found {PlayerCount} registered players", registeredPlayers.Count);

                if (registeredPlayers.Count < dto.DrawSize)
                {
                    _logger.LogWarning("Not enough players for draw size {DrawSize}: {PlayerCount} registered", dto.DrawSize, registeredPlayers.Count);
                    return BadRequest(new { message = $"Not enough registered players for draw size {dto.DrawSize}. Need {dto.DrawSize}, found {registeredPlayers.Count}" });
                }

                // Get player details with rankings, take only the requested draw size
                var players = await _context.Players
                    .Where(p => playerIds.Contains(p.PlayerId))
                    .OrderBy(p => p.RankingStatus)
                    .Take(dto.DrawSize)
                    .ToListAsync();

                // Create draw
                var draw = new Draw
                {
                    TournamentId = dto.TournamentId,
                    CategoryId = dto.CategoryId,
                    DrawType = "Knockout",
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.Draws.Add(draw);
                await _context.SaveChangesAsync();

                // Generate bracket structure
                var drawStructure = GenerateBracket(players, dto.DrawSize);
                draw.DrawStructure = JsonConvert.SerializeObject(drawStructure);

                // Create draw entries
                int position = 1;
                foreach (var player in players.Take(dto.DrawSize))
                {
                    _context.DrawEntries.Add(new DrawEntry
                    {
                        DrawId = draw.DrawId,
                        PlayerId1 = player.PlayerId,
                        EntryPosition = position,
                        SeedRank = position
                    });
                    position++;
                }

                // Save entries before generating matches so we can reference them
                await _context.SaveChangesAsync();

                // Generate matches (now draw entries are persisted so pairings can be created)
                // Convert drawSize string to int for match generation
                if (int.TryParse(dto.DrawSize.ToString(), out int drawSizeInt))
                {
                    GenerateMatches(draw.DrawId, dto.TournamentId, dto.CategoryId, drawSizeInt);
                }
                else
                {
                    _logger.LogWarning("Invalid draw size value: {DrawSize}", dto.DrawSize);
                    return BadRequest(new { message = $"Invalid draw size: {dto.DrawSize}" });
                }

                await _context.SaveChangesAsync();

                _logger.LogInformation("Draw generated successfully: DrawId={DrawId}", draw.DrawId);

                return Ok(new { message = "Draw generated successfully", drawId = draw.DrawId, draw });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error generating draw");
                return StatusCode(500, new 
                { 
                    message = "An error occurred while generating draw",
                    error = ex.Message
                });
            }
        }

        private object GenerateBracket(List<Player> players, int drawSize)
        {
            var bracket = new
            {
                drawSize = drawSize,
                rounds = CalculateRounds(drawSize),
                players = players.Select((p, i) => new
                {
                    seed = i + 1,
                    playerId = p.PlayerId,
                    name = $"{p.FirstName} {p.LastName}"
                }).ToList()
            };

            return bracket;
        }

        private int CalculateRounds(int drawSize)
        {
            int rounds = 0;
            while (drawSize > 1)
            {
                drawSize /= 2;
                rounds++;
            }
            return rounds;
        }

        private void GenerateMatches(int drawId, Guid tournamentId, int categoryId, int playerCount)
        {
            var roundNames = new[]
            {
                "Round of 64", "Round of 32", "Round of 16",
                "Quarter Final", "Semi Final", "Final"
            };

            // load draw entries (should be persisted before calling this method)
            var entries = _context.DrawEntries
                .Where(de => de.DrawId == drawId)
                .OrderBy(de => de.EntryPosition)
                .ToList();

            int matchesInRound = playerCount / 2;
            int roundIndex = 0;

            while (matchesInRound >= 1)
            {
                for (int i = 0; i < matchesInRound; i++)
                {
                    Guid? player1 = null;
                    Guid? player2 = null;

                    // For the first round, pair sequential entries (1v2, 3v4, ...)
                    if (roundIndex == 0 && entries.Count >= (i * 2) + 2)
                    {
                        player1 = entries[i * 2].PlayerId1;
                        player2 = entries[i * 2 + 1].PlayerId1;
                    }

                    // Only add matches for the first round where we have valid player pairings
                    // Later rounds will be populated as matches are completed
                    if (player1.HasValue && player2.HasValue)
                    {
                        _context.Matches.Add(new Match
                        {
                            TournamentId = tournamentId,
                            CategoryId = categoryId,
                            Round = roundNames[Math.Min(roundIndex, roundNames.Length - 1)],
                            Status = "Scheduled",
                            CreatedAt = DateTime.UtcNow,
                            UpdatedAt = DateTime.UtcNow,
                            Player1Id = player1.Value,
                            Player2Id = player2,
                            ScheduledDate = DateTime.UtcNow
                        });
                    }
                }

                matchesInRound /= 2;
                roundIndex++;
            }
        }

        private bool IsPowerOfTwo(int number)
        {
            return number > 0 && (number & (number - 1)) == 0;
        }

        // GET: api/draw/tournament/{tournamentId}
        [HttpGet("tournament/{tournamentId}")]
        public async Task<ActionResult<IEnumerable<Draw>>> GetTournamentDraws(Guid tournamentId)
        {
            var draws = await _context.Draws
                .Include(d => d.Category)
                .Include(d => d.DrawEntries)
                    .ThenInclude(de => de.Player1)
                .Where(d => d.TournamentId == tournamentId)
                .ToListAsync();

            return Ok(draws);
        }
    }
}