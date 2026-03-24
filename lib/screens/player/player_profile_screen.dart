import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/match_provider.dart';

class PlayerProfileScreen extends StatelessWidget {
  const PlayerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final playerProvider = Provider.of<PlayerProvider>(context);

    // Find the current player from the player list (assuming email matches)
    final currentPlayer = playerProvider.players.isNotEmpty
        ? playerProvider.players.firstWhere(
            (p) => p.email == auth.userEmail,
            orElse: () => playerProvider.players.first,
          )
        : null;

    if (currentPlayer == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Player Profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.black.withOpacity(0.5),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: const Center(
          child: Text(
            'Player data not found',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Player Profile',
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: const Color(0xFF37003C),
                      backgroundImage: currentPlayer.profileImageUrl != null
                          ? NetworkImage(currentPlayer.profileImageUrl!)
                          : null,
                      child: currentPlayer.profileImageUrl == null
                          ? Text(
                        currentPlayer.firstName[0],
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildInfoRow(Icons.person, 'Name', currentPlayer.fullName),
                  _buildInfoRow(Icons.email, 'Email', currentPlayer.email),
                  _buildInfoRow(
                    Icons.format_list_numbered,
                    'Wins',
                    currentPlayer.wins.toString(),
                  ),
                  _buildInfoRow(
                    Icons.close,
                    'Losses',
                    currentPlayer.losses.toString(),
                  ),
                  _buildInfoRow(
                    Icons.flag,
                    'Nationality',
                    currentPlayer.nationality ?? 'N/A',
                  ),
                  _buildInfoRow(Icons.cake, 'Age', '${currentPlayer.age} years'),
                  _buildInfoRow(
                    Icons.star,
                    'Ranking',
                    currentPlayer.rankingStatus,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Recent Matches',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black54, blurRadius: 2)],
              ),
            ),
            const SizedBox(height: 8),
            Consumer<MatchProvider>(
              builder: (context, mp, _) {
                final matches = mp.matches
                    .where((m) =>
                        m.player1Id == currentPlayer.id ||
                        m.player2Id == currentPlayer.id)
                    .toList()
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                if (matches.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Center(
                      child: Text(
                        'No matches found.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: matches.length > 5 ? 5 : matches.length,
                  itemBuilder: (context, index) {
                    final match = matches[index];
                    final opponentId = match.player1Id == currentPlayer.id
                        ? match.player2Id
                        : match.player1Id;
                    final opponent = opponentId != null
                        ? playerProvider.players.firstWhere(
                            (p) => p.id == opponentId,
                            orElse: () => null as dynamic,
                          )
                        : null;
                    final isWinner = match.winnerId == currentPlayer.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              isWinner ? Colors.green : Colors.grey,
                          child: Text(
                            match.round[0],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          'vs ${opponent?.fullName ?? 'Unknown'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          match.status,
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
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
