import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/match_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/tournament_provider.dart';
import '../../models/match.dart';
import '../official/match_scoring_screen.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Matches',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/order-of-play');
            },
          ),
        ],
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
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }
            final liveMatches = matchProvider.matches.where((m) => m.isLive).toList();
            final upcomingMatches = matchProvider.matches
                .where((m) => m.status == 'Scheduled')
                .toList();

            return RefreshIndicator(
              onRefresh: () => matchProvider.loadMatches(),
              color: const Color(0xFF00FF87),
              backgroundColor: const Color(0xFF37003C),
              child: CustomScrollView(
                slivers: [
                  // Live Matches Section
                  if (liveMatches.isNotEmpty) ...[
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.circle, color: Colors.red, size: 12),
                            SizedBox(width: 8),
                            Text(
                              'LIVE NOW',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _MatchCard(match: liveMatches[index]),
                        childCount: liveMatches.length,
                      ),
                    ),
                  ],

                  // Upcoming Matches Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Upcoming Matches',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: const [Shadow(color: Colors.black54, blurRadius: 2)],
                        ),
                      ),
                    ),
                  ),
                  if (upcomingMatches.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.sports_tennis, size: 80, color: Colors.white54),
                            SizedBox(height: 16),
                            Text('No upcoming matches', style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _MatchCard(match: upcomingMatches[index]),
                        childCount: upcomingMatches.length,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Admin only
        },
        backgroundColor: const Color(0xFF37003C),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final Match match;

  const _MatchCard({required this.match});

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final tournamentProvider = Provider.of<TournamentProvider>(context, listen: false);

    final player1 = playerProvider.players.firstWhere(
      (p) => p.id == match.player1Id,
      orElse: () => null as dynamic,
    );
    final player2 = match.player2Id != null
        ? playerProvider.players.firstWhere(
            (p) => p.id == match.player2Id,
            orElse: () => null as dynamic,
          )
        : null;
    final tournament = tournamentProvider.getTournamentById(match.tournamentId);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (match.status != 'Completed') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MatchScoringScreen(matchId: match.id),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tournament name and round
              Row(
                children: [
                  Icon(Icons.emoji_events, size: 16, color: Colors.white70),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      tournament?.tournamentName ?? 'Tournament',
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ),
                  if (match.isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                match.round,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),

              // Player 1
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF37003C),
                    child: Text(
                      player1?.firstName[0] ?? 'P',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      player1?.fullName ?? 'Player 1',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Player 2
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF00FF87),
                    child: Text(
                      player2?.firstName[0] ?? 'B',
                      style: const TextStyle(color: Color(0xFF37003C), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      player2?.fullName ?? 'BYE',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: player2 == null ? Colors.white54 : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Time and court
              if (match.scheduledDate != null)
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('EEE, MMM d • HH:mm').format(match.scheduledDate!),
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    if (match.courtNumber != null) ...[
                      const SizedBox(width: 16),
                      Icon(Icons.location_on, size: 14, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text(
                        'Court ${match.courtNumber}',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ],
                ),

              // Action buttons
              if (match.status == 'Scheduled' || match.isLive)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MatchScoringScreen(matchId: match.id),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: match.isLive ? Colors.red : const Color(0xFF37003C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(match.isLive ? 'Score Match' : 'Start Match'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
