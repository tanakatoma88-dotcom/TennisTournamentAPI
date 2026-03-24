// Models/Set.cs
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models
{
    [Table("MatchSets")]
    public class Set
    {
        [Key]
        [Column("Id")]
        public Guid SetId { get; set; } = Guid.NewGuid();

        [Required]
        [Column("MatchId")]
        public Guid MatchId { get; set; }

        [Required]
        [Column("SetNumber")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int SetNumber { get; set; }

        [Column("Player1Score")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int Player1Score { get; set; } = 0;

        [Column("Player2Score")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int Player2Score { get; set; } = 0;

        [Column("TiebreakScore1")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? TiebreakScore1 { get; set; }

        [Column("TiebreakScore2")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? TiebreakScore2 { get; set; }

        [ForeignKey("MatchId")]
        public virtual Match Match { get; set; }
    }
}
