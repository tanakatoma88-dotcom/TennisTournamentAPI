import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/player_provider.dart';
import '../../models/match.dart';
import '../../models/player.dart';

class MatchScoringScreen extends StatefulWidget {
  final String matchId;

  const MatchScoringScreen({super.key, required this.matchId});

  @override
  State<MatchScoringScreen> createState() => _MatchScoringScreenState();
}

class SetScore {
  int setNumber;
  int player1Games;
  int player2Games;
  int? tiebreakScore;

  SetScore({
    required this.setNumber,
    required this.player1Games,
    required this.player2Games,
    this.tiebreakScore,
  });

  Map<String, dynamic> toJson() {
    return {
      'setNumber': setNumber,
      'player1Games': player1Games,
      'player2Games': player2Games,
      'tiebreakScore': tiebreakScore,
    };
  }
}

class _MatchScoringScreenState extends State<MatchScoringScreen> {
  Match? _match;
  Player? _player1;
  Player? _player2;
  late List<SetScore> _sets;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadMatch();
  }

  void _loadMatch() {
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);

    final match = matchProvider.getMatchById(widget.matchId);
    if (match != null) {
      _player1 = playerProvider.players.firstWhere(
        (p) => p.id == match.player1Id,
        orElse: () => Player(
          id: match.player1Id,
          firstName: 'Player',
          lastName: '1',
          dateOfBirth: DateTime.now(),
          gender: 'Male',
          email: '',
          createdAt: DateTime.now(),
        ),
      );

      if (match.player2Id != null) {
        _player2 = playerProvider.players.firstWhere(
          (p) => p.id == match.player2Id,
          orElse: () => Player(
            id: match.player2Id!,
            firstName: 'Player',
            lastName: '2',
            dateOfBirth: DateTime.now(),
            gender: 'Female',
            email: '',
            createdAt: DateTime.now(),
          ),
        );
      }

      setState(() {
        _match = match;
        _sets = [];
      });
    }
  }

  void _updateSet(int setNum, int p1Games, int p2Games) {
    final index = _sets.indexWhere((s) => s.setNumber == setNum);
    if (index != -1) {
      _sets[index].player1Games = p1Games;
      _sets[index].player2Games = p2Games;
    } else {
      _sets.add(SetScore(
        setNumber: setNum,
        player1Games: p1Games,
        player2Games: p2Games,
      ));
    }
    _sets.sort((a, b) => a.setNumber.compareTo(b.setNumber));
    setState(() {});
  }

  Future<void> _saveSets() async {
    if (_sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter at least one set'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    final setsJson = _sets.map((s) => s.toJson()).toList();
    final error = await matchProvider.updateMatchSets(widget.matchId, setsJson);

    if (mounted) {
      setState(() => _isSaving = false);
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sets updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadMatch();
      }
    }
  }

  Future<void> _completeMatch() async {
    if (_sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter at least one set'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Calculate winner based on sets
    int p1Sets = 0, p2Sets = 0;
    for (var s in _sets) {
      if (s.player1Games > s.player2Games) {
        p1Sets++;
      } else if (s.player2Games > s.player1Games) {
        p2Sets++;
      }
    }

    final winnerId = p1Sets > p2Sets ? _match!.player1Id : _match!.player2Id;

    if (winnerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not determine winner'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Save sets first
    setState(() => _isSaving = true);
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    final setsJson = _sets.map((s) => s.toJson()).toList();
    final setError = await matchProvider.updateMatchSets(widget.matchId, setsJson);

    if (setError != null && mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving sets: $setError'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Then set the winner
    final winnerError = await matchProvider.setMatchWinner(widget.matchId, winnerId);

    if (mounted) {
      setState(() => _isSaving = false);
      if (winnerError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(winnerError),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Match completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_match == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Scoring: ${_player1?.fullName ?? 'P1'} vs ${_player2?.fullName ?? 'P2'}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.white),
            onPressed: _isSaving ? null : _saveSets,
            tooltip: 'Save Sets',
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Player info with glass container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Flexible(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: const Color(0xFF37003C),
                          child: Text(
                            _player1?.firstName[0] ?? 'P',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _player1?.fullName ?? 'Player 1',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'VS',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Flexible(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: const Color(0xFF00FF87),
                          child: Text(
                            _player2?.firstName[0] ?? 'P',
                            style: const TextStyle(
                              color: Color(0xFF37003C),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _player2?.fullName ?? 'Player 2',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Set inputs
            ...List.generate(5, (index) {
              final setNum = index + 1;
              final set = _sets.firstWhere(
                (s) => s.setNumber == setNum,
                orElse: () =>
                    SetScore(setNumber: setNum, player1Games: 0, player2Games: 0),
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Set $setNum',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: set.player1Games.toString(),
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: _player1?.firstName ?? 'P1',
                                labelStyle: const TextStyle(color: Colors.white70),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                              ),
                              onChanged: (val) {
                                final games = int.tryParse(val) ?? 0;
                                _updateSet(setNum, games, set.player2Games);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              initialValue: set.player2Games.toString(),
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: _player2?.firstName ?? 'P2',
                                labelStyle: const TextStyle(color: Colors.white70),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                              ),
                              onChanged: (val) {
                                final games = int.tryParse(val) ?? 0;
                                _updateSet(setNum, set.player1Games, games);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),

            // Complete match button
            ElevatedButton(
              onPressed: _isSaving ? null : _completeMatch,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Complete Match',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
