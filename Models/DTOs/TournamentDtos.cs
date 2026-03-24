using System.ComponentModel.DataAnnotations;
using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models.DTOs
{
    public class PlayerDto
    {
        public int PlayerId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string FullName { get; set; }
        public DateTime DateOfBirth { get; set; }
        public int Age { get; set; }
        public string Gender { get; set; }
        public string Nationality { get; set; }
        public string Email { get; set; }
        public string ProfileImageUrl { get; set; }
        public int Ranking { get; set; }
        public int Wins { get; set; }
        public int Losses { get; set; }
    }

    /// <summary>
    /// DTO for creating a new tournament
    /// </summary>
    /// <remarks>
    /// NOTE: This API uses a single "Category" field (string) rather than "CategoryIds".
    /// If your frontend sends "categoryIds", it will be automatically ignored.
    /// 
    /// IMPORTANT: Numeric fields (drawSize) must be sent as numbers, NOT strings.
    /// Correct: "drawSize": 64
    /// Wrong: "drawSize": "64"
    /// </remarks>
    public class CreateTournamentDto
    {
        /// <summary>Tournament name - Required</summary>
        [Required(ErrorMessage = "Tournament name is required")]
        [StringLength(100, MinimumLength = 3, ErrorMessage = "Tournament name must be between 3 and 100 characters")]
        public string TournamentName { get; set; }

        /// <summary>Tournament start date - Required</summary>
        [Required(ErrorMessage = "Start date is required")]
        public DateTime StartDate { get; set; }

        /// <summary>Tournament end date - Required</summary>
        [Required(ErrorMessage = "End date is required")]
        public DateTime EndDate { get; set; }

        /// <summary>Venue ID - Required</summary>
        [Required(ErrorMessage = "Venue ID is required")]
        public Guid VenueId { get; set; }

        /// <summary>Tournament category as string (e.g., "Grand Slam", "ATP Masters", etc.)</summary>
        [StringLength(50, ErrorMessage = "Category must not exceed 50 characters")]
        public string Category { get; set; }

        /// <summary>Age group for the tournament (e.g., "18+", "U21", "All Ages")</summary>
        [StringLength(20, ErrorMessage = "Age group must not exceed 20 characters")]
        public string AgeGroup { get; set; }

        /// <summary>Tournament type (e.g., "Singles", "Doubles", "Mixed Doubles")</summary>
        [StringLength(50, ErrorMessage = "Tournament type must not exceed 50 characters")]
        public string TournamentType { get; set; }

        /// <summary>Number of players in the draw (defaults to 32 if not specified or invalid)</summary>
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        [Range(1, 1000, ErrorMessage = "Draw size must be between 1 and 1000")]
        public int DrawSize { get; set; } = 32;

        /// <summary>Tournament description</summary>
        [StringLength(500, ErrorMessage = "Description must not exceed 500 characters")]
        public string Description { get; set; }
    }

    public class CreateNewsDto
    {
        [Required]
        public string Title { get; set; }

        [Required]
        public string Content { get; set; }

        public string Category { get; set; }
        public string ImageUrl { get; set; }
    }
}
