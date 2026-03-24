// Models/DTOs/CreateVenueDto.cs
using System.ComponentModel.DataAnnotations;
using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models.DTOs
{
    /// <summary>
    /// DTO for creating a new venue
    /// </summary>
    /// <remarks>
    /// IMPORTANT: Numeric fields (numberOfCourts) must be sent as numbers, NOT strings.
    /// Correct: "numberOfCourts": 18
    /// Wrong: "numberOfCourts": "18"
    /// </remarks>
    public class CreateVenueDto
    {
        /// <summary>Venue name - Required</summary>
        [Required(ErrorMessage = "Venue name is required")]
        [StringLength(100, MinimumLength = 2, ErrorMessage = "Venue name must be between 2 and 100 characters")]
        public string Name { get; set; } = string.Empty;

        /// <summary>Street address - Required</summary>
        [Required(ErrorMessage = "Address is required")]
        [StringLength(200, MinimumLength = 5, ErrorMessage = "Address must be between 5 and 200 characters")]
        public string Address { get; set; } = string.Empty;

        /// <summary>City name - Required</summary>
        [Required(ErrorMessage = "City is required")]
        [StringLength(50, MinimumLength = 2, ErrorMessage = "City must be between 2 and 50 characters")]
        public string City { get; set; } = string.Empty;

        /// <summary>Country name - Required</summary>
        [Required(ErrorMessage = "Country is required")]
        [StringLength(50, MinimumLength = 2, ErrorMessage = "Country must be between 2 and 50 characters")]
        public string Country { get; set; } = string.Empty;

        /// <summary>Number of tennis courts</summary>
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        [Range(1, 100, ErrorMessage = "Number of courts must be between 1 and 100")]
        public int NumberOfCourts { get; set; } = 1;

        /// <summary>Court surface type (e.g., "Hard", "Clay", "Grass", "Carpet")</summary>
        [StringLength(50, ErrorMessage = "Court surface must not exceed 50 characters")]
        public string CourtSurface { get; set; } = string.Empty;

        /// <summary>Whether the courts have lighting</summary>
        public bool HasLighting { get; set; } = false;

        /// <summary>Whether the venue has locker rooms</summary>
        public bool HasLockerRooms { get; set; } = false;

        /// <summary>Whether the venue has parking</summary>
        public bool HasParking { get; set; } = false;

        /// <summary>Detailed description of the venue</summary>
        [StringLength(500, ErrorMessage = "Description must not exceed 500 characters")]
        public string Description { get; set; } = string.Empty;
    }
}