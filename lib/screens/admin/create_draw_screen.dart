import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/tournament.dart';
import '../../models/player.dart';
import '../../providers/player_provider.dart';
import '../../providers/match_provider.dart';

class CreateDrawScreen extends StatefulWidget {
  final Tournament tournament;

  const CreateDrawScreen({super.key, required this.tournament});

  @override
  State<CreateDrawScreen> createState() => _CreateDrawScreenState();
}

class _CreateDrawScreenState extends State<CreateDrawScreen> {
  final List<String> _selectedPlayerIds = [];
  String _searchQuery = '';
  final _searchController = TextEditingController();
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    // Load players when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PlayerProvider>(context, listen: false).loadPlayers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get requiredPlayers {
    // drawSize is now an int (32, 64, 16, 8, 4, 2)
    return widget.tournament.drawSize;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Draw',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_isGenerating)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(child: CircularProgressIndicator(color: Colors.white)),
            )
          else
            TextButton(
              onPressed: _selectedPlayerIds.length == requiredPlayers
                  ? _generateDraw
                  : null,
              child: const Text(
                'Generate',
                style: TextStyle(color: Colors.white),
              ),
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
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF37003C).withOpacity(0.9),
                    const Color(0xFF00FF87).withOpacity(0.9),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    widget.tournament.tournamentName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.tournament.drawSize} Players - ${widget.tournament.tournamentType ?? 'Singles'}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Selected: ${_selectedPlayerIds.length}/$requiredPlayers',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: _buildGlassContainer(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search players...',
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white70),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        });
                      },
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
            ),

            // Player List
            Expanded(
              child: Consumer<PlayerProvider>(
                builder: (context, playerProvider, _) {
                  if (playerProvider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  List<Player> players;

                  // Filter by gender if tournament category is specific
                  if (widget.tournament.category?.contains('Men') ?? false) {
                    players = playerProvider.malePlayers;
                  } else if (widget.tournament.category?.contains('Women') ?? false) {
                    players = playerProvider.femalePlayers;
                  } else {
                    players = playerProvider.players;
                  }

                  // Apply search filter
                  if (_searchQuery.isNotEmpty) {
                    players = playerProvider.searchPlayers(_searchQuery);
                  }

                  if (players.isEmpty) {
                    return Center(
                      child: Text(
                        playerProvider.errorMessage ?? 'No eligible players found',
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      final isSelected = _selectedPlayerIds.contains(player.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF00FF87).withOpacity(0.2)
                              : Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF00FF87)
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                if (_selectedPlayerIds.length < requiredPlayers) {
                                  _selectedPlayerIds.add(player.id);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Maximum $requiredPlayers players allowed',
                                      ),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                }
                              } else {
                                _selectedPlayerIds.remove(player.id);
                              }
                            });
                          },
                          title: Text(
                            player.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Icon(
                                player.gender == 'Male' ? Icons.male : Icons.female,
                                size: 14,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${player.age} yrs • ${player.rankingStatus}',
                                style: TextStyle(color: Colors.white.withOpacity(0.7)),
                              ),
                            ],
                          ),
                          secondary: CircleAvatar(
                            backgroundColor: isSelected
                                ? const Color(0xFF00FF87)
                                : const Color(0xFF37003C),
                            child: Text(
                              player.firstName[0],
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF37003C)
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          checkboxShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          activeColor: const Color(0xFF00FF87),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: child,
    );
  }

  Future<void> _generateDraw() async {
    if (_selectedPlayerIds.length != requiredPlayers) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select exactly $requiredPlayers players'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isGenerating = true);

    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    final error = await matchProvider.generateDraw(
      tournamentId: widget.tournament.id,
      playerIds: _selectedPlayerIds,
    );

    if (mounted) {
      setState(() => _isGenerating = false);

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Draw generated successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Navigate back after a short delay
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    }
  }
}
