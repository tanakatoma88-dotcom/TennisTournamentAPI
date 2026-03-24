// Data/ApplicationDbContext.cs
using Microsoft.EntityFrameworkCore;
using System.Reflection.Emit;
using TennisTournamentAPIs.Models;

namespace TennisTournamentAPIs.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        public DbSet<User> Users { get; set; }
        public DbSet<Player> Players { get; set; }
        public DbSet<Tournament> Tournaments { get; set; }
        public DbSet<Venue> Venues { get; set; }
        public DbSet<Category> Categories { get; set; }
        public DbSet<TournamentCategory> TournamentCategories { get; set; }
        public DbSet<TournamentRegistration> TournamentRegistrations { get; set; }
        public DbSet<Draw> Draws { get; set; }
        public DbSet<DrawEntry> DrawEntries { get; set; }
        public DbSet<Match> Matches { get; set; }
        public DbSet<Set> Sets { get; set; }
        public DbSet<News> News { get; set; }
        public DbSet<NewsTag> NewsTags { get; set; }
        public DbSet<Schedule> Schedules { get; set; }
        public DbSet<Result> Results { get; set; }
        public DbSet<TournamentWinner> TournamentWinners { get; set; }
        public DbSet<Official> Officials { get; set; }
        public DbSet<Ranking> Rankings { get; set; }
        public DbSet<PlayerAchievement> PlayerAchievements { get; set; }
        public DbSet<TournamentImage> TournamentImages { get; set; }
        public DbSet<VenueImage> VenueImages { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Table mappings
            modelBuilder.Entity<Official>().ToTable("Officials");
            modelBuilder.Entity<Category>().ToTable("Categories");
            modelBuilder.Entity<Set>().ToTable("MatchSets");

            // Unique constraints
            modelBuilder.Entity<User>()
                .HasIndex(u => u.Email)
                .IsUnique();

            modelBuilder.Entity<Player>()
                .HasIndex(p => p.Email)
                .IsUnique();

            // Relationships
            modelBuilder.Entity<TournamentCategory>()
                .HasKey(tc => tc.TournamentCategoryId);

            modelBuilder.Entity<TournamentCategory>()
                .HasOne(tc => tc.Tournament)
                .WithMany(t => t.TournamentCategories)
                .HasForeignKey(tc => tc.TournamentId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<TournamentCategory>()
                .HasOne(tc => tc.Category)
                .WithMany()
                .HasForeignKey(tc => tc.CategoryId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<DrawEntry>()
                .HasOne(de => de.Player1)
                .WithMany()
                .HasForeignKey(de => de.PlayerId1)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<DrawEntry>()
                .HasOne(de => de.Player2)
                .WithMany()
                .HasForeignKey(de => de.PlayerId2)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Match>()
                .HasOne(m => m.Tournament)
                .WithMany()
                .HasForeignKey(m => m.TournamentId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Match>()
                .HasOne(m => m.Player1)
                .WithMany()
                .HasForeignKey(m => m.Player1Id)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Match>()
                .HasOne(m => m.Player2)
                .WithMany()
                .HasForeignKey(m => m.Player2Id)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Match>()
                .HasOne(m => m.Winner)
                .WithMany()
                .HasForeignKey(m => m.WinnerId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Set>()
                .HasOne(s => s.Match)
                .WithMany(m => m.Sets)
                .HasForeignKey(s => s.MatchId)
                .OnDelete(DeleteBehavior.Cascade);

            modelBuilder.Entity<Ranking>()
                .HasOne(r => r.Player)
                .WithMany()
                .HasForeignKey(r => r.PlayerId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<TournamentRegistration>()
                .HasOne(tr => tr.Player)
                .WithMany(p => p.TournamentRegistrations)
                .HasForeignKey(tr => tr.PlayerId)
                .OnDelete(DeleteBehavior.Restrict);

            // Match relationships
            modelBuilder.Entity<Match>()
                .HasOne(m => m.Venue)
                .WithMany()
                .HasForeignKey(m => m.VenueId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Match>()
                .HasOne(m => m.Category)
                .WithMany()
                .HasForeignKey(m => m.CategoryId)
                .OnDelete(DeleteBehavior.Restrict);

            // News relationships
            modelBuilder.Entity<NewsTag>()
                .HasOne(nt => nt.News)
                .WithMany()
                .HasForeignKey(nt => nt.NewsId)
                .OnDelete(DeleteBehavior.Cascade);

            // PlayerAchievement relationships
            modelBuilder.Entity<PlayerAchievement>()
                .HasOne(pa => pa.Player)
                .WithMany()
                .HasForeignKey(pa => pa.PlayerId)
                .OnDelete(DeleteBehavior.Restrict);

            // TournamentImage relationships
            modelBuilder.Entity<TournamentImage>()
                .HasOne(ti => ti.Tournament)
                .WithMany()
                .HasForeignKey(ti => ti.TournamentId)
                .OnDelete(DeleteBehavior.Cascade);

            // VenueImage relationships
            modelBuilder.Entity<VenueImage>()
                .HasOne(vi => vi.Venue)
                .WithMany()
                .HasForeignKey(vi => vi.VenueId)
                .OnDelete(DeleteBehavior.Cascade);

            // JSON serialization
            modelBuilder.Entity<Draw>()
                .Property(d => d.DrawStructure)
                .HasColumnType("nvarchar(max)");
        }
    }
}