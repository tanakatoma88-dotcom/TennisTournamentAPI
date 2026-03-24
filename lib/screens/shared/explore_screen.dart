import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tournament_provider.dart';
import '../../providers/player_provider.dart';
import '../../models/tournament.dart';
import '../../models/player.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Load data
    Provider.of<TournamentProvider>(context, listen: false).loadTournaments();
    Provider.of<PlayerProvider>(context, listen: false).loadPlayers();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore',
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Popular Searches',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Tournaments Section
              const Text(
                'Tournaments',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Consumer<TournamentProvider>(
                builder: (context, tp, _) {
                  final tournaments = tp.tournaments.take(5).toList();
                  return Column(
                    children: tournaments.map((t) => _buildTournamentTile(t)).toList(),
                  );
                },
              ),
              const Divider(color: Colors.white30),

              // Players Section
              const Text(
                'Players',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Consumer<PlayerProvider>(
                builder: (context, pp, _) {
                  final players = pp.players.take(5).toList();
                  return Column(
                    children: players.map((p) => _buildPlayerTile(p)).toList(),
                  );
                },
              ),
              const Divider(color: Colors.white30),

              // Videos Section (hardcoded for demo)
              const Text(
                'Videos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              _buildVideoTile('Best Of Carlos Alcaraz: Doha 2026'),
              _buildVideoTile('Rio 2026 Tournament Review'),
              _buildVideoTile('Tommy Paul vs Sebastian Korda'),
              const Divider(color: Colors.white30),

              // Features Section
              const Text(
                'Features',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              _buildFeatureTile('Rio 2026 Doubles Final Highlights'),
              _buildFeatureTile('Roger Federer vs Novak Djokovic'),
              _buildFeatureTile('Replay • Dubai • 2011 • Final'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTournamentTile(Tournament t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: const Icon(Icons.emoji_events, color: Color(0xFF00FF87)),
        title: Text(
          t.tournamentName,
          style: const TextStyle(color: Colors.white),
        ),
        onTap: () {},
      ),
    );
  }

  Widget _buildPlayerTile(Player p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF37003C),
          child: Text(
            p.firstName[0],
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          p.fullName,
          style: const TextStyle(color: Colors.white),
        ),
        onTap: () {},
      ),
    );
  }

  Widget _buildVideoTile(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: const Icon(Icons.play_circle_fill, color: Colors.red),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        onTap: () {},
      ),
    );
  }

  Widget _buildFeatureTile(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: const Icon(Icons.featured_play_list, color: Colors.amber),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        onTap: () {},
      ),
    );
  }
}
