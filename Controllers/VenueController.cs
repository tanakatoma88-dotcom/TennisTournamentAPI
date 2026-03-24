// Controllers/VenueController.cs
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    /// <summary>
    /// API controller for managing tennis venues
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    public class VenueController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<VenueController> _logger;

        /// <summary>
        /// Initializes a new instance of the VenueController
        /// </summary>
        public VenueController(ApplicationDbContext context, ILogger<VenueController> logger)
        {
            _context = context;
            _logger = logger;
        }

        /// <summary>
        /// Gets all venues ordered by name
        /// </summary>
        /// <returns>List of all venues</returns>
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Venue>>> GetVenues()
        {
            return await _context.Venues
                .OrderBy(v => v.Name)
                .ToListAsync();
        }

        /// <summary>
        /// Gets a specific venue by ID
        /// </summary>
        /// <param name="id">The venue ID (Guid)</param>
        /// <returns>The venue with its associated tournaments</returns>
        /// <response code="200">Venue found</response>
        /// <response code="404">Venue not found</response>
        [HttpGet("{id}")]
        public async Task<ActionResult<Venue>> GetVenue(Guid id)
        {
            var venue = await _context.Venues
                .Include(v => v.Tournaments)
                .FirstOrDefaultAsync(v => v.Id == id);

            if (venue == null)
                return NotFound(new { message = "Venue not found" });

            return venue;
        }

        /// <summary>
        /// Creates a new venue
        /// </summary>
        /// <param name="dto">Venue creation details</param>
        /// <returns>Created venue response</returns>
        /// <remarks>
        /// Sample request:
        /// POST /api/venue
        /// {
        ///   "name": "Wimbledon",
        ///   "address": "Church Road",
        ///   "city": "London",
        ///   "country": "United Kingdom",
        ///   "numberOfCourts": 18,
        ///   "courtSurface": "Grass",
        ///   "hasLighting": false,
        ///   "hasLockerRooms": true,
        ///   "hasParking": true,
        ///   "description": "The historic grass court tennis tournament"
        /// }
        /// </remarks>
        /// <response code="201">Venue created successfully</response>
        /// <response code="400">Invalid venue data</response>
        /// <response code="500">Server error</response>
        [HttpPost]
        public async Task<ActionResult<VenueResponseDto>> CreateVenue([FromBody] CreateVenueDto dto)
        {
            try
            {
                _logger.LogInformation("CreateVenue called: {Name}", dto?.Name ?? "NULL");

                if (!ModelState.IsValid)
                {
                    var errors = ModelState.Values
                        .SelectMany(v => v.Errors)
                        .Select(e => e.ErrorMessage).ToList();
                    return BadRequest(new { message = "Invalid venue data", errors });
                }

                if (dto == null)
                    return BadRequest(new { message = "Request body cannot be null" });

                var venue = new Venue
                {
                    Name = dto.Name,
                    Address = dto.Address,
                    City = dto.City,
                    Country = dto.Country,
                    NumberOfCourts = dto.NumberOfCourts,
                    CourtSurface = dto.CourtSurface,
                    HasLighting = dto.HasLighting,
                    HasLockerRooms = dto.HasLockerRooms,
                    HasParking = dto.HasParking,
                    Description = dto.Description,
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.Venues.Add(venue);
                await _context.SaveChangesAsync();

                _logger.LogInformation("Venue created: {Id}", venue.Id);

                var response = new VenueResponseDto
                {
                    Id = venue.Id,
                    Name = venue.Name,
                    Address = venue.Address,
                    City = venue.City,
                    Country = venue.Country,
                    NumberOfCourts = venue.NumberOfCourts,
                    CourtSurface = venue.CourtSurface,
                    HasLighting = venue.HasLighting,
                    HasLockerRooms = venue.HasLockerRooms,
                    HasParking = venue.HasParking,
                    Description = venue.Description,
                    CreatedAt = venue.CreatedAt,
                    UpdatedAt = venue.UpdatedAt
                };

                return CreatedAtAction(nameof(GetVenue), new { id = venue.Id }, response);
            }
            catch (DbUpdateException dbEx)
            {
                _logger.LogError(dbEx, "DB error creating venue");
                return StatusCode(500, new { message = "Database error", error = dbEx.InnerException?.Message ?? dbEx.Message });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Unexpected error creating venue");
                return StatusCode(500, new { message = "An error occurred", error = ex.Message });
            }
        }

        /// <summary>
        /// Updates an existing venue
        /// </summary>
        /// <param name="id">The venue ID to update</param>
        /// <param name="venue">Updated venue data</param>
        /// <returns>No content on success</returns>
        /// <response code="204">Venue updated successfully</response>
        /// <response code="400">Venue ID mismatch or invalid data</response>
        /// <response code="404">Venue not found</response>
        /// <response code="500">Server error</response>
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateVenue(Guid id, Venue venue)
        {
            try
            {
                if (id != venue.Id)
                    return BadRequest(new { message = "Venue ID mismatch" });

                if (!ModelState.IsValid)
                    return BadRequest(new { message = "Invalid venue data" });

                venue.UpdatedAt = DateTime.UtcNow;
                _context.Entry(venue).State = EntityState.Modified;
                await _context.SaveChangesAsync();
                return NoContent();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!VenueExists(id))
                    return NotFound(new { message = "Venue not found" });
                return StatusCode(500, new { message = "Concurrency error" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Error updating venue", error = ex.Message });
            }
        }

        /// <summary>
        /// Deletes a venue
        /// </summary>
        /// <param name="id">The venue ID to delete</param>
        /// <returns>No content on success</returns>
        /// <response code="204">Venue deleted successfully</response>
        /// <response code="404">Venue not found</response>
        /// <response code="500">Server error</response>
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteVenue(Guid id)
        {
            var venue = await _context.Venues.FindAsync(id);
            if (venue == null)
                return NotFound(new { message = "Venue not found" });

            _context.Venues.Remove(venue);
            await _context.SaveChangesAsync();
            return NoContent();
        }

        /// <summary>
        /// Checks if a venue exists
        /// </summary>
        /// <param name="id">The venue ID to check</param>
        /// <returns>True if venue exists, false otherwise</returns>
        private bool VenueExists(Guid id) =>
            _context.Venues.Any(e => e.Id == id);
    }
}