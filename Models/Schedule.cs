// Models/Schedule.cs
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models
{
    public class Schedule
    {
        [Key]
        [Column("Id")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int ScheduleId { get; set; }

        [Required]
        [StringLength(100)]
        public string ScheduleName { get; set; } = string.Empty;

        [Required]
        public Guid TournamentId { get; set; }

        [Required]
        public Guid MatchId { get; set; }

        [Required]
        public DateTime ScheduledDate { get; set; }

        [Required]
        public TimeSpan ScheduledTime { get; set; }

        [Required]
        [StringLength(20)]
        public string CourtNumber { get; set; }

        [StringLength(20)]
        public string Session { get; set; }

        [StringLength(200)]
        public string Notes { get; set; }

        [ForeignKey("TournamentId")]
        public virtual Tournament Tournament { get; set; }

        [ForeignKey("MatchId")]
        public virtual Match Match { get; set; }
    }
}