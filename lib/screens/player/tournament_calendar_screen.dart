import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/tournament_provider.dart';
import '../../providers/venue_provider.dart';
import '../../models/tournament.dart';

class TournamentCalendarScreen extends StatelessWidget {
  const TournamentCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tournament Calendar',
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
            if (tournamentProvider.isLoading &&
                tournamentProvider.tournaments.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            final tournaments = tournamentProvider.tournaments;
            if (tournaments.isEmpty) {
              return const Center(
                child: Text(
                  'No tournaments scheduled.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            final now = DateTime.now();
            final upcoming = tournaments
                .where((t) => t.endDate.isAfter(now))
                .toList();

            if (upcoming.isEmpty) {
              return const Center(
                child: Text(
                  'No upcoming tournaments.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            upcoming.sort((a, b) => a.startDate.compareTo(b.startDate));

            Map<String, List<Tournament>> grouped = {};
            for (var t in upcoming) {
              final monthYear = DateFormat('MMMM yyyy').format(t.startDate);
              grouped.putIfAbsent(monthYear, () => []).add(t);
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: grouped.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 2)
                          ],
                        ),
                      ),
                    ),
                    ...entry.value
                        .map((t) => _TournamentTile(tournament: t))
                        .toList(),
                  ],
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

class _TournamentTile extends StatelessWidget {
  final Tournament tournament;

  const _TournamentTile({required this.tournament});

  @override
  Widget build(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context, listen: false);
    final venue = venueProvider.getVenueById(tournament.venueId);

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
          tournament.tournamentName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${DateFormat('MMM d').format(tournament.startDate)} - ${DateFormat('MMM d, yyyy').format(tournament.endDate)}',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
            Text(
              venue?.name ?? 'Unknown Venue',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ],
        ),
        trailing: Chip(
          label: Text(
            tournament.status,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          backgroundColor: tournament.status == 'Upcoming'
              ? Colors.blue.withOpacity(0.7)
              : tournament.status == 'Ongoing'
                  ? Colors.green.withOpacity(0.7)
                  : Colors.grey.withOpacity(0.7),
        ),
        onTap: () {
          // Navigate to tournament details if needed
        },
      ),
    );
  }
}
