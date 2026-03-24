import 'package:flutter/material.dart';
import '../models/player.dart';

/// A reusable card widget to display player information.
/// Used in lists such as player search results, rankings, or tournament draws.
class PlayerCard extends StatelessWidget {
  final Player player;
  final VoidCallback? onTap;
  final bool showRanking;
  final bool showAge;
  final bool showNationality;

  const PlayerCard({
    super.key,
    required this.player,
    this.onTap,
    this.showRanking = true,
    this.showAge = true,
    this.showNationality = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Player avatar with first letter or profile image
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF37003C), Color(0xFF00FF87)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: player.profileImageUrl != null
                      ? ClipOval(
                    child: Image.network(
                      player.profileImageUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildInitials(),
                    ),
                  )
                      : _buildInitials(),
                ),
              ),
              const SizedBox(width: 16),

              // Player details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.fullName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (showRanking)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF37003C),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              player.rankingStatus,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        if (showAge)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${player.age} yrs',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        if (showNationality && player.nationality != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              player.nationality!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow icon for navigation (if onTap provided)
              if (onTap != null)
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF00FF87),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a fallback avatar with player initials.
  Widget _buildInitials() {
    return Text(
      player.firstName.isNotEmpty ? player.firstName[0].toUpperCase() : '?',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
