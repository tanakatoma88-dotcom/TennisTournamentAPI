namespace TennisTournamentAPIs.Models.DTOs
{
    using Newtonsoft.Json;
    using TennisTournamentAPIs.Converters;

    /// <summary>
    /// DTO for creating/generating a tournament draw
    /// </summary>
    public class CreateDrawDto
    {
        /// <summary>
        /// Tournament ID to generate draw for
        /// </summary>
        public Guid TournamentId { get; set; }

        /// <summary>
        /// Category ID (age group, gender, etc.)
        /// </summary>
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int CategoryId { get; set; }

        /// <summary>
        /// Desired draw size (8, 16, 32, 64, etc.)
        /// Must be a power of 2
        /// </summary>
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int DrawSize { get; set; }
    }

    /// <summary>
    /// DTO for creating a new match
    /// </summary>
    public class CreateMatchDto
    {
        public Guid TournamentId { get; set; }
        public int CategoryId { get; set; }
        public string Round { get; set; }
        public Guid? Player1Id { get; set; }
        public Guid? Player2Id { get; set; }
        public DateTime? ScheduledDate { get; set; }
        public string? CourtNumber { get; set; }
    }

    /// <summary>
    /// DTO for updating an existing match
    /// </summary>
    public class UpdateMatchDto
    {
        public DateTime? ScheduledDate { get; set; }
        public string? CourtNumber { get; set; }
        public string? Status { get; set; }
    }

    /// <summary>
    /// DTO for match response/output
    /// </summary>
    public class MatchResponseDto
    {
        public int MatchId { get; set; }
        public Guid TournamentId { get; set; }
        public int CategoryId { get; set; }
        public string Round { get; set; }
        public Guid? Player1Id { get; set; }
        public string? Player1Name { get; set; }
        public Guid? Player2Id { get; set; }
        public string? Player2Name { get; set; }
        public Guid? WinnerId { get; set; }
        public string? WinnerName { get; set; }
        public string Status { get; set; }
        public DateTime? ScheduledDate { get; set; }
        public string? CourtNumber { get; set; }
        public List<SetDto>? Sets { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }

    /// <summary>
    /// DTO for setting match winner
    /// </summary>
    public class SetMatchWinnerDto
    {
        public Guid WinnerId { get; set; }
    }

    /// <summary>
    /// DTO for match results
    /// </summary>
    public class MatchResultDto
    {
        public int MatchId { get; set; }
        public Guid WinnerId { get; set; }
        public List<SetDto>? Sets { get; set; }
    }

    /// <summary>
    /// DTO for starting a match
    /// </summary>
    public class StartMatchDto
    {
        public DateTime StartTime { get; set; }
    }
}