import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/match_provider.dart';
import '../../models/player.dart';
import '../../models/match.dart';

class PlayerDetailScreen extends StatelessWidget {
  final Player player;

  const PlayerDetailScreen({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                player.fullName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/images/tennis11.jpg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF37003C).withOpacity(0.8),
                          const Color(0xFF00FF87).withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white,
                      backgroundImage: player.profileImageUrl != null
                          ? NetworkImage(player.profileImageUrl!)
                          : null,
                      child: player.profileImageUrl == null
                          ? Text(
                        player.firstName[0],
                        style: const TextStyle(
                          fontSize: 50,
                          color: Color(0xFF37003C),
                          fontWeight: FontWeight.bold,
                        ),
                      )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/back11.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(Icons.person, 'Full Name', player.fullName),
                    _buildInfoRow(
                      Icons.cake,
                      'Date of Birth',
                      player.dateOfBirth != null
                          ? '${player.dateOfBirth!.day}/${player.dateOfBirth!.month}/${player.dateOfBirth!.year}'
                          : 'N/A',
                    ),
                    _buildInfoRow(Icons.wc, 'Gender', player.gender),
                    _buildInfoRow(
                      Icons.flag,
                      'Nationality',
                      player.nationality ?? 'N/A',
                    ),
                    _buildInfoRow(
                      Icons.star,
                      'Ranking Status',
                      player.rankingStatus,
                    ),
                    _buildInfoRow(
                      Icons.check_circle,
                      'Wins',
                      player.wins.toString(),
                    ),
                    _buildInfoRow(
                      Icons.cancel,
                      'Losses',
                      player.losses.toString(),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Recent Matches',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Consumer<MatchProvider>(
                      builder: (context, matchProvider, _) {
                        if (matchProvider.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          );
                        }
                        final matches = matchProvider.matches
                            .where((m) =>
                                m.player1Id == player.id ||
                                m.player2Id == player.id)
                            .toList()
                          ..sort((a, b) =>
                              b.createdAt.compareTo(a.createdAt));
                        if (matches.isEmpty) {
                          return const Text(
                            'No recent matches.',
                            style: TextStyle(color: Colors.white70),
                          );
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: matches.length > 5 ? 5 : matches.length,
                          itemBuilder: (context, index) {
                            final match = matches[index];
                            return _RecentMatchTile(
                              match: match,
                              playerId: player.id,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF00FF87)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentMatchTile extends StatelessWidget {
  final Match match;
  final String playerId;

  const _RecentMatchTile({
    required this.match,
    required this.playerId,
  });

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final opponentId =
        match.player1Id == playerId ? match.player2Id : match.player1Id;
    final opponent = opponentId != null && opponentId.isNotEmpty
        ? playerProvider.players.firstWhere(
            (p) => p.id == opponentId,
            orElse: () => null as dynamic,
          )
        : null;
    final isWinner = match.winnerId == playerId;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isWinner
              ? Colors.green.withOpacity(0.3)
              : Colors.grey.withOpacity(0.3),
          child: Text(
            match.round.substring(0, 1),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          'vs ${opponent?.fullName ?? 'Unknown'}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${match.status} • ${match.round}',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        trailing: Text(
          isWinner ? 'WON' : 'LOST',
          style: TextStyle(
            color: isWinner ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
