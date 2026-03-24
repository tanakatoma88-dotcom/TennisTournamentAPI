// Models/DTOs/VenueResponseDto.cs
namespace TennisTournamentAPIs.Models.DTOs
{
    /// <summary>
    /// Response DTO for venue information
    /// </summary>
    public class VenueResponseDto
    {
        /// <summary>Unique identifier for the venue</summary>
        public Guid Id { get; set; }

        /// <summary>Name of the venue</summary>
        public string Name { get; set; } = string.Empty;

        /// <summary>Street address of the venue</summary>
        public string Address { get; set; } = string.Empty;

        /// <summary>City where the venue is located</summary>
        public string City { get; set; } = string.Empty;

        /// <summary>Country where the venue is located</summary>
        public string Country { get; set; } = string.Empty;

        /// <summary>Number of tennis courts at the venue</summary>
        public int NumberOfCourts { get; set; }

        /// <summary>Type of court surface (e.g., Hard, Clay, Grass)</summary>
        public string CourtSurface { get; set; } = string.Empty;

        /// <summary>Whether the venue has court lighting</summary>
        public bool HasLighting { get; set; }

        /// <summary>Whether the venue has locker rooms</summary>
        public bool HasLockerRooms { get; set; }

        /// <summary>Whether the venue has parking available</summary>
        public bool HasParking { get; set; }

        /// <summary>Detailed description of the venue</summary>
        public string Description { get; set; } = string.Empty;

        /// <summary>When the venue record was created</summary>
        public DateTime CreatedAt { get; set; }

        /// <summary>When the venue record was last updated</summary>
        public DateTime UpdatedAt { get; set; }
    }
}