using System.ComponentModel.DataAnnotations;
using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models.DTOs
{
    public class CreateRankingDto
    {
        [Required]
        public Guid PlayerId { get; set; }

        [Required]
        [StringLength(50)]
        public string RankingType { get; set; }

        [Required]
        public DateTime RankingDate { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int RankingPosition { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? Points { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? PreviousPosition { get; set; }
    }

    public class UpdateRankingDto
    {
        [Required]
        [StringLength(50)]
        public string RankingType { get; set; }

        [Required]
        public DateTime RankingDate { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int RankingPosition { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? Points { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? PreviousPosition { get; set; }
    }

    public class RankingResponseDto
    {
        public int RankingId { get; set; }
        public Guid PlayerId { get; set; }
        public string PlayerName { get; set; }
        public string RankingType { get; set; }
        public DateTime RankingDate { get; set; }
        public int RankingPosition { get; set; }
        public int? Points { get; set; }
        public int? PreviousPosition { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }
}