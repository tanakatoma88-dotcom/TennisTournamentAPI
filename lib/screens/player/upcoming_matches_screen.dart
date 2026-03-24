import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/match_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/player_provider.dart';
import '../../models/match.dart';
import '../official/match_scoring_screen.dart';

class UpcomingMatchesScreen extends StatelessWidget {
  const UpcomingMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final currentPlayerId = auth.userId;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Upcoming Matches',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/tennis11.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Consumer<MatchProvider>(
          builder: (context, matchProvider, _) {
            if (matchProvider.isLoading && matchProvider.matches.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            final myMatches = matchProvider.matches
                .where((m) =>
                    (m.player1Id == currentPlayerId ||
                        m.player2Id == currentPlayerId) &&
                    m.status == 'Scheduled')
                .toList();

            if (myMatches.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy, size: 80, color: Colors.white70),
                    SizedBox(height: 16),
                    Text(
                      'No upcoming matches',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myMatches.length,
              itemBuilder: (context, index) {
                final match = myMatches[index];
                return _UpcomingMatchCard(match: match);
              },
            );
          },
        ),
      ),
    );
  }
}

class _UpcomingMatchCard extends StatelessWidget {
  final Match match;

  const _UpcomingMatchCard({required this.match});

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);

    // Get players by their string IDs
    final p1 = playerProvider.players.firstWhere(
      (p) => p.id == match.player1Id,
      orElse: () => null as dynamic,
    );
    final p2 = match.player2Id != null
        ? playerProvider.players.firstWhere(
            (p) => p.id == match.player2Id,
            orElse: () => null as dynamic,
          )
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF37003C),
          child: const Icon(Icons.sports_tennis, color: Colors.white),
        ),
        title: Text(
          '${p1?.fullName ?? 'TBD'} vs ${p2?.fullName ?? 'TBD'}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(match.round,
                style: TextStyle(color: Colors.white.withOpacity(0.7))),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  match.scheduledDate != null
                      ? DateFormat('EEE, MMM d • HH:mm')
                          .format(match.scheduledDate!)
                      : 'TBD',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.location_on, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  match.courtNumber ?? 'TBD',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing:
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MatchScoringScreen(matchId: match.id),
            ),
          );
        },
      ),
    );
  }
}
