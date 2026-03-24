import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/tournament_provider.dart';
import '../../providers/venue_provider.dart';
import '../../models/tournament.dart';

class TournamentScreen extends StatelessWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tournaments',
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
            final tournaments = tournamentProvider.tournaments;
            if (tournaments.isEmpty) {
              return const Center(
                child: Text(
                  'No tournaments found.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tournaments.length,
              itemBuilder: (context, index) {
                final tournament = tournaments[index];
                return _TournamentCard(tournament: tournament);
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Admin only
        },
        backgroundColor: const Color(0xFF37003C),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TournamentCard extends StatelessWidget {
  final Tournament tournament;

  const _TournamentCard({required this.tournament});

  @override
  Widget build(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context);
    final venue = venueProvider.getVenueById(tournament.venueId);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tournament.tournamentName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  '${DateFormat('MMM d').format(tournament.startDate)} - ${DateFormat('MMM d, yyyy').format(tournament.endDate)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    venue?.name ?? 'Unknown Venue',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.category, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  '${tournament.category} • ${tournament.ageGroup} • ${tournament.tournamentType}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(tournament.status),
                  backgroundColor: tournament.status == 'Upcoming'
                      ? Colors.blue.withOpacity(0.3)
                      : tournament.status == 'Ongoing'
                      ? Colors.green.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.3),
                  labelStyle: const TextStyle(color: Colors.white),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to tournament details
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF00FF87),
                  ),
                  child: const Text('View Draw →'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
