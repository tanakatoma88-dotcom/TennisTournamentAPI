import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/auth_provider.dart';
import 'match_scoring_screen.dart';

class AssignedMatchesScreen extends StatefulWidget {
  const AssignedMatchesScreen({super.key});

  @override
  State<AssignedMatchesScreen> createState() => _AssignedMatchesScreenState();
}

class _AssignedMatchesScreenState extends State<AssignedMatchesScreen> {
  @override
  void initState() {
    super.initState();
    // Load matches when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MatchProvider>(context, listen: false).loadMatches();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assigned Matches',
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
            if (matchProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            final matches = matchProvider.matches;

            if (matches.isEmpty) {
              return const Center(
                child: Text(
                  'No matches assigned.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final match = matches[index];
                final isLive = match.status == 'Live';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: ListTile(
                    title: Text(
                      'Match ${match.id.toString().substring(0, 8)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${match.round} • ${match.status}',
                          style: TextStyle(color: Colors.white.withOpacity(0.7)),
                        ),
                        Text(
                          'Scheduled: ${match.scheduledDate.toLocal()}'.split(' ')[0],
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MatchScoringScreen(matchId: match.id),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLive ? Colors.red : const Color(0xFF37003C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(isLive ? 'Score' : 'Start'),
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
