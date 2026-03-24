using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models.DTOs
{
    public class SetDto
    {
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int SetNumber { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int Player1Score { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int Player2Score { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? TiebreakScore1 { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? TiebreakScore2 { get; set; }
    }
}