using System.ComponentModel.DataAnnotations;
using Newtonsoft.Json;

namespace TennisTournamentAPIs.Models.DTOs
{
    /// <summary>
    /// DTO for creating/registering a new player
    /// This is the ONLY information required to register a player
    /// </summary>
    public class CreatePlayerDto
    {
        /// <summary>Player's first name - Required</summary>
        [Required(ErrorMessage = "First name is required")]
        [StringLength(50, MinimumLength = 2, ErrorMessage = "First name must be between 2 and 50 characters")]
        public string FirstName { get; set; } = string.Empty;

        /// <summary>Player's last name - Required</summary>
        [Required(ErrorMessage = "Last name is required")]
        [StringLength(50, MinimumLength = 2, ErrorMessage = "Last name must be between 2 and 50 characters")]
        public string LastName { get; set; } = string.Empty;

        /// <summary>Player's date of birth - Optional</summary>
        public DateTime? DateOfBirth { get; set; }

        /// <summary>Player's gender (e.g., "Male", "Female", "Other") - Required</summary>
        [Required(ErrorMessage = "Gender is required")]
        [StringLength(10, ErrorMessage = "Gender must not exceed 10 characters")]
        public string Gender { get; set; } = string.Empty;

        /// <summary>Player's email address - Required</summary>
        [Required(ErrorMessage = "Email is required")]
        [EmailAddress(ErrorMessage = "Email must be a valid email address")]
        [StringLength(100, ErrorMessage = "Email must not exceed 100 characters")]
        public string Email { get; set; } = string.Empty;

        /// <summary>Player's nationality - Optional</summary>
        [StringLength(50, ErrorMessage = "Nationality must not exceed 50 characters")]
        public string Nationality { get; set; } = string.Empty;

        /// <summary>Player's phone number - Optional</summary>
        [StringLength(20, ErrorMessage = "Phone number must not exceed 20 characters")]
        public string PhoneNumber { get; set; } = string.Empty;

        /// <summary>Player's profile image URL - Optional</summary>
        [StringLength(500, ErrorMessage = "Profile image URL must not exceed 500 characters")]
        public string ProfileImageUrl { get; set; } = string.Empty;
    }

    /// <summary>
    /// Response DTO for a created/registered player
    /// This is what you'll get back after creating a player
    /// </summary>
    public class PlayerResponseDto
    {
        /// <summary>Unique identifier for the player</summary>
        public Guid PlayerId { get; set; }

        /// <summary>Player's first name</summary>
        public string FirstName { get; set; } = string.Empty;

        /// <summary>Player's last name</summary>
        public string LastName { get; set; } = string.Empty;

        /// <summary>Player's full name (computed)</summary>
        public string FullName { get; set; } = string.Empty;

        /// <summary>Player's date of birth</summary>
        public DateTime? DateOfBirth { get; set; }

        /// <summary>Player's calculated age</summary>
        public int Age { get; set; }

        /// <summary>Player's gender</summary>
        public string Gender { get; set; } = string.Empty;

        /// <summary>Player's nationality</summary>
        public string Nationality { get; set; } = string.Empty;

        /// <summary>Player's email address</summary>
        public string Email { get; set; } = string.Empty;

        /// <summary>Player's phone number</summary>
        public string PhoneNumber { get; set; } = string.Empty;

        /// <summary>Player's profile image URL</summary>
        public string ProfileImageUrl { get; set; } = string.Empty;

        /// <summary>Player's ranking status (e.g., "Unranked", "Ranking")</summary>
        public string RankingStatus { get; set; } = string.Empty;

        /// <summary>Number of wins</summary>
        public int Wins { get; set; } = 0;

        /// <summary>Number of losses</summary>
        public int Losses { get; set; } = 0;

        /// <summary>When the player was registered</summary>
        public DateTime CreatedAt { get; set; }

        /// <summary>When the player was last updated</summary>
        public DateTime UpdatedAt { get; set; }
    }
}
