import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tournament_provider.dart';
import '../../models/tournament.dart';
import 'create_draw_screen.dart';

class DrawScheduleScreen extends StatelessWidget {
  const DrawScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Draws & Scheduling',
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
        child: Consumer<TournamentProvider>(
          builder: (context, tournamentProvider, _) {
            if (tournamentProvider.isLoading && tournamentProvider.tournaments.isEmpty) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }
            final tournaments = tournamentProvider.tournaments
                .where((t) => t.status == 'Upcoming')
                .toList();
            if (tournaments.isEmpty) {
              return const Center(
                child: Text(
                  'No upcoming tournaments to create draws.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tournaments.length,
              itemBuilder: (context, index) {
                final tournament = tournaments[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: ListTile(
                    title: Text(
                      tournament.tournamentName,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${tournament.category ?? 'General'} • Draw Size: ${tournament.drawSize}',
                      style: TextStyle(color: Colors.white.withOpacity(0.7)),
                    ),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CreateDrawScreen(tournament: tournament),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF37003C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Create Draw'),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
