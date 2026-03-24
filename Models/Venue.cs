// Models/Venue.cs
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace TennisTournamentAPIs.Models
{
    public class Venue
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        [Required]
        [MaxLength(100)]
        public string Name { get; set; } = string.Empty;         // was VenueName

        [Required]
        [MaxLength(200)]
        public string Address { get; set; } = string.Empty;      // was Location

        [Required]
        [MaxLength(50)]
        public string City { get; set; } = string.Empty;

        [Required]
        [MaxLength(50)]
        public string Country { get; set; } = string.Empty;

        public int NumberOfCourts { get; set; }                  // was CourtCount

        [MaxLength(50)]
        public string CourtSurface { get; set; } = string.Empty; // was SurfaceType

        public bool HasLighting { get; set; }                    // was IsIndoor

        public bool HasLockerRooms { get; set; }

        public bool HasParking { get; set; }

        [MaxLength(500)]
        public string Description { get; set; } = string.Empty;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        // Navigation properties
        public ICollection<Tournament> Tournaments { get; set; } = new List<Tournament>();
        public ICollection<VenueImage> VenueImages { get; set; } = new List<VenueImage>();
    }
}