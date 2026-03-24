import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/match_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/tournament_provider.dart';
import '../../models/match.dart';
import '../official/match_scoring_screen.dart';

class OrderOfPlayScreen extends StatelessWidget {
  const OrderOfPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order of Play',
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

            final today = DateTime.now();
            final todayMatches = matchProvider.matches
                .where((m) {
                  if (m.scheduledDate == null) return false;
                  return m.scheduledDate!.year == today.year &&
                      m.scheduledDate!.month == today.month &&
                      m.scheduledDate!.day == today.day;
                })
                .toList();

            Map<String, List<Match>> grouped = {};
            for (var m in todayMatches) {
              grouped.putIfAbsent(m.tournamentId, () => []).add(m);
            }

            if (grouped.isEmpty) {
              return const Center(
                child: Text(
                  'No matches scheduled for today.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            final tournamentProvider =
                Provider.of<TournamentProvider>(context, listen: false);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: grouped.entries.map((entry) {
                final tournament =
                    tournamentProvider.getTournamentById(entry.key);
                return _TournamentSchedule(
                  tournamentName:
                      tournament?.tournamentName ?? 'Tournament',
                  matches: entry.value,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

class _TournamentSchedule extends StatelessWidget {
  final String tournamentName;
  final List<Match> matches;

  const _TournamentSchedule({
    required this.tournamentName,
    required this.matches,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            tournamentName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [Shadow(color: Colors.black54, blurRadius: 2)],
            ),
          ),
        ),
        ...matches.map((m) => _MatchTile(match: m)).toList(),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  final Match match;

  const _MatchTile({required this.match});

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
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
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
                Icon(Icons.access_time, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  match.scheduledDate != null
                      ? DateFormat.jm().format(match.scheduledDate!)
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
