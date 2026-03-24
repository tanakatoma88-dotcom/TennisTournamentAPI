// Models/Entities.cs
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Newtonsoft.Json;
using TennisTournamentAPIs.Converters;

namespace TennisTournamentAPIs.Models
{
    public class User
    {
        [Key]
        [Column("Id")]
        public int UserId { get; set; }

        [Required]
        [EmailAddress]
        [StringLength(100)]
        public string Email { get; set; }

        [Required]
        [Column("Password")]
        public string PasswordHash { get; set; }

        [Column("FullName")]
        public string FullName { get; set; }

        [StringLength(20)]
        public string Role { get; set; } = "User";

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    }

    public class UserDetail
    {
        [NotMapped]
        public string FirstName
        {
            get
            {
                var names = FullName?.Split(' ', System.StringSplitOptions.RemoveEmptyEntries) ?? Array.Empty<string>();
                return names.Length > 0 ? names[0] : string.Empty;
            }
        }

        [NotMapped]
        public string LastName
        {
            get
            {
                var names = FullName?.Split(' ', System.StringSplitOptions.RemoveEmptyEntries) ?? Array.Empty<string>();
                return names.Length > 1 ? string.Join(" ", names.Skip(1)) : string.Empty;
            }
        }

        [NotMapped]
        public string FullName { get; set; }
    }

    public class Player
    {
        [Key]
        [Column("Id")]
        public Guid PlayerId { get; set; } = Guid.NewGuid();

        [Required]
        [StringLength(50)]
        public string FirstName { get; set; }

        [Required]
        [StringLength(50)]
        public string LastName { get; set; }

        public DateTime? DateOfBirth { get; set; }

        [Required]
        [StringLength(10)]
        public string Gender { get; set; }

        [StringLength(50)]
        public string? Nationality { get; set; }

        [Required]
        [EmailAddress]
        [StringLength(100)]
        public string Email { get; set; }

        [Column("Phone")]
        [StringLength(20)]
        public string? PhoneNumber { get; set; }

        [Column("ProfileImage")]
        [StringLength(500)]
        public string? ProfileImageUrl { get; set; }

        [Column("Ranking")]
        [StringLength(50)]
        public string RankingStatus { get; set; } = "Unranked";

        public int Wins { get; set; } = 0;

        public int Losses { get; set; } = 0;

        // ✅ GroupType is nullable to match database (allows NULL values)
        [StringLength(20)]
        public string? GroupType { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        [NotMapped]
        public string FullName => $"{FirstName} {LastName}";

        [NotMapped]
        public int Age => DateOfBirth.HasValue ? DateTime.Today.Year - DateOfBirth.Value.Year : 0;

        [JsonIgnore]
        [BindNever]
        public virtual ICollection<TournamentRegistration> TournamentRegistrations { get; set; }
    }

    public class Tournament
    {
        [Key]
        [Column("Id")]
        public Guid TournamentId { get; set; } = Guid.NewGuid();

        [Column("Name")]
        [Required]
        [StringLength(100)]
        public string TournamentName { get; set; }

        [Required]
        public Guid VenueId { get; set; }

        [Required]
        public DateTime StartDate { get; set; }

        [Required]
        public DateTime EndDate { get; set; }

        [StringLength(50)]
        public string Category { get; set; }

        [StringLength(20)]
        public string AgeGroup { get; set; }

        [StringLength(50)]
        public string TournamentType { get; set; }

        /// <summary>Draw size as string to match database storage</summary>
        [StringLength(20)]
        public string DrawSize { get; set; } = "32";

        [Column("Status")]
        [StringLength(20)]
        [Required]
        public string TournamentStatus { get; set; } = "Upcoming";

        [StringLength(500)]
        public string Description { get; set; }

        [Column("PrizePool")]
        public decimal? PrizeMoney { get; set; }

        public Guid? WinnerId { get; set; }

        public Guid? RunnerUpId { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("VenueId")]
        [JsonIgnore]
        public virtual Venue Venue { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual ICollection<TournamentCategory> TournamentCategories { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual ICollection<Draw> Draws { get; set; }
    }

    public class TournamentCategory
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int TournamentCategoryId { get; set; }

        [Required]
        public Guid TournamentId { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int CategoryId { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int DrawSize { get; set; } = 32;
        public bool IsActive { get; set; } = true;

        [ForeignKey("TournamentId")]
        [JsonIgnore]
        public virtual Tournament Tournament { get; set; }

        [ForeignKey("CategoryId")]
        [JsonIgnore]
        public virtual Category Category { get; set; }
    }

    public class TournamentRegistration
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int RegistrationId { get; set; }

        [Required]
        public Guid TournamentId { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int CategoryId { get; set; }

        [Required]
        public Guid PlayerId { get; set; }

        [Required]
        [StringLength(20)]
        public string Status { get; set; } = "Registered";

        public DateTime RegistrationDate { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("TournamentId")]
        [JsonIgnore]
        public virtual Tournament Tournament { get; set; }

        [ForeignKey("CategoryId")]
        [JsonIgnore]
        public virtual Category Category { get; set; }

        [ForeignKey("PlayerId")]
        [JsonIgnore]
        public virtual Player Player { get; set; }
    }

    public class Category
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int CategoryId { get; set; }

        [Required]
        [StringLength(50)]
        public string CategoryName { get; set; }

        [Required]
        [StringLength(20)]
        public string AgeGroup { get; set; }

        [Required]
        [StringLength(20)]
        public string MatchType { get; set; }

        [Required]
        [StringLength(20)]
        public string Gender { get; set; }

        public int? MinAge { get; set; }
        public int? MaxAge { get; set; }

        [StringLength(200)]
        public string Description { get; set; }
    }

    public class Draw
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int DrawId { get; set; }

        [Required]
        public Guid TournamentId { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int CategoryId { get; set; }

        [StringLength(20)]
        public string DrawType { get; set; } = "Knockout";

        public string DrawStructure { get; set; } // JSON structure

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("TournamentId")]
        [JsonIgnore]
        public virtual Tournament Tournament { get; set; }

        [ForeignKey("CategoryId")]
        [JsonIgnore]
        public virtual Category Category { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual ICollection<DrawEntry> DrawEntries { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual ICollection<Match> Matches { get; set; }
    }

    public class DrawEntry
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int DrawEntryId { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int DrawId { get; set; }

        public Guid? PlayerId1 { get; set; }
        public Guid? PlayerId2 { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int EntryPosition { get; set; }

        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int? SeedRank { get; set; }

        [ForeignKey("DrawId")]
        [JsonIgnore]
        public virtual Draw Draw { get; set; }

        [ForeignKey("PlayerId1")]
        [JsonIgnore]
        public virtual Player Player1 { get; set; }

        [ForeignKey("PlayerId2")]
        [JsonIgnore]
        public virtual Player Player2 { get; set; }
    }

    public class Match
    {
        [Key]
        [Column("Id")]
        public Guid MatchId { get; set; } = Guid.NewGuid();

        [Required]
        [Column("TournamentId")]
        public Guid TournamentId { get; set; }

        [Column("VenueId")]
        public Guid? VenueId { get; set; }

        [Column("CategoryId")]
        public int? CategoryId { get; set; }

        [Required]
        [Column("Round")]
        [StringLength(50)]
        public string Round { get; set; }

        [Required]
        [Column("Player1Id")]
        public Guid Player1Id { get; set; }

        [Column("Player2Id")]
        public Guid? Player2Id { get; set; }

        [Column("Player1PartnerId")]
        public Guid? Player1PartnerId { get; set; }

        [Column("Player2PartnerId")]
        public Guid? Player2PartnerId { get; set; }

        [Required]
        [Column("ScheduledDate")]
        public DateTime ScheduledDate { get; set; }

        [Column("CourtNumber")]
        [StringLength(50)]
        public string CourtNumber { get; set; }

        [Column("Status")]
        [StringLength(50)]
        public string Status { get; set; } = "Scheduled";

        [Column("WinnerId")]
        public Guid? WinnerId { get; set; }

        [Column("Notes")]
        [StringLength(500)]
        public string Notes { get; set; }

        [Column("CreatedAt")]
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [Column("UpdatedAt")]
        public DateTime UpdatedAt { get; set; }

        [ForeignKey("TournamentId")]
        [JsonIgnore]
        public virtual Tournament Tournament { get; set; }

        [ForeignKey("VenueId")]
        [JsonIgnore]
        public virtual Venue Venue { get; set; }

        [ForeignKey("CategoryId")]
        [JsonIgnore]
        public virtual Category Category { get; set; }

        [ForeignKey("Player1Id")]
        [JsonIgnore]
        public virtual Player Player1 { get; set; }

        [ForeignKey("Player2Id")]
        [JsonIgnore]
        public virtual Player Player2 { get; set; }

        [ForeignKey("WinnerId")]
        [JsonIgnore]
        public virtual Player Winner { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual ICollection<Set> Sets { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual Result Result { get; set; }

        [JsonIgnore]
        [BindNever]
        public virtual Schedule Schedule { get; set; }
    }


    public class News
    {
        [Key]
        [Column("Id")]
        public Guid NewsId { get; set; } = Guid.NewGuid();

        [Required]
        [StringLength(200)]
        public string Title { get; set; }

        [Required]
        public string Content { get; set; }

        [StringLength(50)]
        public string Category { get; set; } = "General";

        [Column("ImageUrl")]
        [StringLength(500)]
        public string ImageUrl { get; set; }

        [Column("Author")]
        [StringLength(100)]
        public string AuthorName { get; set; }

        [Column("PublishedAt")]
        public DateTime PublishedDate { get; set; } = DateTime.UtcNow;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    }

    public class Result
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int ResultId { get; set; }

        [Required]
        public Guid MatchId { get; set; }

        [Required]
        public Guid WinnerId { get; set; }

        public Guid? RunnerUpId { get; set; }

        [StringLength(100)]
        public string ScoreLine { get; set; }

        public TimeSpan? MatchDuration { get; set; }

        [StringLength(200)]
        public string Notes { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("MatchId")]
        [JsonIgnore]
        public virtual Match Match { get; set; }

        [ForeignKey("WinnerId")]
        [JsonIgnore]
        public virtual Player Winner { get; set; }

        [ForeignKey("RunnerUpId")]
        [JsonIgnore]
        public virtual Player RunnerUp { get; set; }
    }

    public class TournamentWinner
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int WinnerId { get; set; }

        [Required]
        public Guid TournamentId { get; set; }

        [Required]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int CategoryId { get; set; }

        [Required]
        public Guid PlayerId1 { get; set; }

        public Guid? PlayerId2 { get; set; }

        public Guid? RunnerUpId1 { get; set; }
        public Guid? RunnerUpId2 { get; set; }

        [StringLength(100)]
        public string Score { get; set; }

        [Required]
        public int Year { get; set; }

        public decimal? PrizeMoney { get; set; }

        [ForeignKey("TournamentId")]
        [JsonIgnore]
        public virtual Tournament Tournament { get; set; }

        [ForeignKey("CategoryId")]
        [JsonIgnore]
        public virtual Category Category { get; set; }

        [ForeignKey("PlayerId1")]
        [JsonIgnore]
        public virtual Player Player1 { get; set; }

        [ForeignKey("PlayerId2")]
        [JsonIgnore]
        public virtual Player Player2 { get; set; }
    }

    public class Official
    {
        [Key]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int OfficialId { get; set; }

        [Required]
        [StringLength(50)]
        public string FirstName { get; set; }

        [Required]
        [StringLength(50)]
        public string LastName { get; set; }

        [StringLength(100)]
        [EmailAddress]
        public string Email { get; set; }

        [StringLength(20)]
        public string Phone { get; set; }

        [Required]
        [StringLength(50)]
        public string Role { get; set; } // e.g., 'Umpire', 'Line Judge', 'Referee'

        [StringLength(100)]
        public string Certification { get; set; }

        public bool IsActive { get; set; } = true;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    }

    public class Ranking
    {
        [Key]
        [Column("RankingId")]
        [JsonConverter(typeof(NewtonsoftStringToIntConverter))]
        public int RankingId { get; set; }

        [Required]
        [Column("PlayerId")]
        public Guid PlayerId { get; set; }

        [Required]
        [Column("RankingType")]
        [StringLength(50)]
        public string RankingType { get; set; }

        [Required]
        [Column("RankingDate")]
        public DateTime RankingDate { get; set; }

        [Required]
        [Column("RankingPosition")]
        public int RankingPosition { get; set; }

        [Column("Points")]
        public int? Points { get; set; }

        [Column("PreviousPosition")]
        public int? PreviousPosition { get; set; }

        [Column("CreatedAt")]
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [Column("UpdatedAt")]
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("PlayerId")]
        [JsonIgnore]
        public virtual Player Player { get; set; }
    }

    public class NewsTag
    {
        [Key]
        [Column("Id")]
        public Guid NewsTagId { get; set; } = Guid.NewGuid();

        [Required]
        [Column("NewsId")]
        public Guid NewsId { get; set; }

        [Required]
        [StringLength(80)]
        [Column("Tag")]
        public string Tag { get; set; }

        [ForeignKey("NewsId")]
        [JsonIgnore]
        public virtual News News { get; set; }
    }

    public class PlayerAchievement
    {
        [Key]
        [Column("Id")]
        public Guid PlayerAchievementId { get; set; } = Guid.NewGuid();

        [Required]
        public Guid PlayerId { get; set; }

        [Required]
        [StringLength(100)]
        public string AchievementName { get; set; }

        [StringLength(500)]
        public string Description { get; set; }

        [Required]
        public DateTime AchievementDate { get; set; }

        [StringLength(100)]
        public string Category { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("PlayerId")]
        [JsonIgnore]
        public virtual Player Player { get; set; }
    }

    public class TournamentImage
    {
        [Key]
        [Column("Id")]
        public Guid TournamentImageId { get; set; } = Guid.NewGuid();

        [Required]
        public Guid TournamentId { get; set; }

        [Required]
        [StringLength(500)]
        public string ImageUrl { get; set; }

        [Column("SortOrder")]
        public int DisplayOrder { get; set; } = 0;

        [ForeignKey("TournamentId")]
        [JsonIgnore]
        public virtual Tournament Tournament { get; set; }
    }

    public class VenueImage
    {
        [Key]
        [Column("Id")]
        public Guid VenueImageId { get; set; } = Guid.NewGuid();

        [Required]
        public Guid VenueId { get; set; }

        [Required]
        [StringLength(500)]
        public string ImageUrl { get; set; }

        [Column("SortOrder")]
        public int DisplayOrder { get; set; } = 0;

        [ForeignKey("VenueId")]
        [JsonIgnore]
        public virtual Venue Venue { get; set; }
    }
}
