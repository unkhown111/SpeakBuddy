using Microsoft.EntityFrameworkCore;
using SpeakBuddi.API.Models.Domain;

namespace SpeakBuddi.API.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<User> Users => Set<User>();
    public DbSet<UserProfile> UserProfiles => Set<UserProfile>();
    public DbSet<Level> Levels => Set<Level>();
    public DbSet<Topic> Topics => Set<Topic>();
    public DbSet<TopicWord> TopicWords => Set<TopicWord>();
    public DbSet<UserTopicProgress> UserTopicProgresses => Set<UserTopicProgress>();
    public DbSet<SpeakingSession> SpeakingSessions => Set<SpeakingSession>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // User → UserProfile (1-1)
        modelBuilder.Entity<UserProfile>()
            .HasOne(p => p.User)
            .WithOne(u => u.Profile)
            .HasForeignKey<UserProfile>(p => p.UserId);

        // UserProfile → Level (many-1)
        modelBuilder.Entity<UserProfile>()
            .HasOne(p => p.Level)
            .WithMany()
            .HasForeignKey(p => p.LevelId);

        // Level → Topics (1-many)
        modelBuilder.Entity<Topic>()
            .HasOne(t => t.Level)
            .WithMany(l => l.Topics)
            .HasForeignKey(t => t.LevelId);

        // Topic → TopicWords (1-many)
        modelBuilder.Entity<TopicWord>()
            .HasOne(w => w.Topic)
            .WithMany(t => t.Words)
            .HasForeignKey(w => w.TopicId);

        // UserTopicProgress → Topic
        modelBuilder.Entity<UserTopicProgress>()
            .HasOne(p => p.Topic)
            .WithMany(t => t.UserProgresses)
            .HasForeignKey(p => p.TopicId);

        // UserTopicProgress → User
        modelBuilder.Entity<UserTopicProgress>()
            .HasOne(p => p.User)
            .WithMany()
            .HasForeignKey(p => p.UserId);

        // Unique constraint: 1 user chỉ có 1 progress per topic
        modelBuilder.Entity<UserTopicProgress>()
            .HasIndex(p => new { p.UserId, p.TopicId })
            .IsUnique();

        // SpeakingSession → Topic
        modelBuilder.Entity<SpeakingSession>()
            .HasOne(s => s.Topic)
            .WithMany()
            .HasForeignKey(s => s.TopicId);

        // SpeakingSession → User
        modelBuilder.Entity<SpeakingSession>()
            .HasOne(s => s.User)
            .WithMany()
            .HasForeignKey(s => s.UserId);
    }
}
