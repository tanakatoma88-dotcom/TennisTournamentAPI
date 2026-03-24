import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tournament_provider.dart';
import '../../providers/venue_provider.dart';
import '../../models/tournament.dart';

class AddTournamentScreen extends StatefulWidget {
  final Tournament? tournament;

  const AddTournamentScreen({super.key, this.tournament});

  @override
  State<AddTournamentScreen> createState() => _AddTournamentScreenState();
}

class _AddTournamentScreenState extends State<AddTournamentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedVenueId;
  String _selectedCategory = 'Men\'s Singles';
  String _selectedAgeGroup = 'Adult';
  String _selectedType = 'Singles';
  int _selectedDrawSize = 32;
  bool _isSaving = false;

  final List<String> _categories = [
    'Men\'s Singles',
    'Women\'s Singles',
    'Men\'s Doubles',
    'Women\'s Doubles',
    'Mixed Doubles',
    'Junior Boys',
    'Junior Girls'
  ];
  
  final List<String> _ageGroups = ['Adult', 'Junior', 'Under 16', 'Under 11'];
  final List<String> _types = ['Singles', 'Doubles'];
  
  final Map<String, int> _drawSizeMap = {
    'Round of 64': 64,
    'Round of 32': 32,
    'Round of 16': 16,
    'Quarterfinals': 8,
    'Semifinals': 4,
    'Final': 2,
  };

  @override
  void initState() {
    super.initState();
    // Load venues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<VenueProvider>(context, listen: false).loadVenues();
    });

    // If editing, populate fields
    if (widget.tournament != null) {
      final t = widget.tournament!;
      _nameController.text = t.tournamentName;
      _descriptionController.text = t.description ?? '';
      _startDate = t.startDate;
      _endDate = t.endDate;
      _selectedVenueId = t.venueId;
      _selectedCategory = t.category ?? _categories.first;
      _selectedAgeGroup = t.ageGroup ?? _ageGroups.first;
      _selectedType = t.tournamentType ?? _types.first;
      _selectedDrawSize = t.drawSize;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.tournament != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Tournament' : 'Add Tournament',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Tournament Name
              _buildGlassContainer(
                child: TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Tournament Name',
                    hintText: 'e.g., Summer Championship 2026',
                    prefixIcon: const Icon(Icons.emoji_events, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    labelStyle: const TextStyle(color: Colors.white70),
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter tournament name';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Venue Selection
              Consumer<VenueProvider>(
                builder: (context, venueProvider, _) {
                  if (venueProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator(color: Colors.white));
                  }
                  final venues = venueProvider.venues;
                  return _buildGlassContainer(
                    child: DropdownButtonFormField<String>(
                      value: _selectedVenueId,
                      dropdownColor: Colors.black.withOpacity(0.8),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Venue',
                        prefixIcon: const Icon(Icons.stadium, color: Colors.white70),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        labelStyle: const TextStyle(color: Colors.white70),
                      ),
                      items: venues.map((venue) {
                        return DropdownMenuItem<String>(
                          value: venue.id,
                          child: Text(venue.name, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedVenueId = value);
                      },
                      validator: (value) {
                        if (value == null) return 'Please select a venue';
                        return null;
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Start Date
              _buildGlassContainer(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _startDate == null
                        ? 'Select Start Date'
                        : 'Start: ${_startDate!.toLocal()}'.split(' ')[0],
                    style: const TextStyle(color: Colors.white),
                  ),
                  leading: const Icon(Icons.calendar_today, color: Colors.white70),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _startDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() => _startDate = date);
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),

              // End Date
              _buildGlassContainer(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _endDate == null
                        ? 'Select End Date'
                        : 'End: ${_endDate!.toLocal()}'.split(' ')[0],
                    style: const TextStyle(color: Colors.white),
                  ),
                  leading: const Icon(Icons.event, color: Colors.white70),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _endDate ?? (_startDate ?? DateTime.now()),
                      firstDate: _startDate ?? DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() => _endDate = date);
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Category
              _buildGlassContainer(
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  dropdownColor: Colors.black.withOpacity(0.8),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    labelStyle: const TextStyle(color: Colors.white70),
                  ),
                  items: _categories
                      .map((cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat, style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategory = value!);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Age Group
              _buildGlassContainer(
                child: DropdownButtonFormField<String>(
                  value: _selectedAgeGroup,
                  dropdownColor: Colors.black.withOpacity(0.8),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Age Group',
                    prefixIcon: const Icon(Icons.group, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    labelStyle: const TextStyle(color: Colors.white70),
                  ),
                  items: _ageGroups
                      .map((age) => DropdownMenuItem(
                    value: age,
                    child: Text(age, style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedAgeGroup = value!);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Tournament Type
              _buildGlassContainer(
                child: DropdownButtonFormField<String>(
                  value: _selectedType,
                  dropdownColor: Colors.black.withOpacity(0.8),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Tournament Type',
                    prefixIcon: const Icon(Icons.sports_tennis, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    labelStyle: const TextStyle(color: Colors.white70),
                  ),
                  items: _types
                      .map((type) => DropdownMenuItem(
                    value: type,
                    child: Text(type, style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedType = value!);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Draw Size
              _buildGlassContainer(
                child: DropdownButtonFormField<int>(
                  value: _selectedDrawSize,
                  dropdownColor: Colors.black.withOpacity(0.8),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Draw Size',
                    prefixIcon: const Icon(Icons.account_tree, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    labelStyle: const TextStyle(color: Colors.white70),
                  ),
                  items: _drawSizeMap.entries
                      .map((entry) => DropdownMenuItem(
                    value: entry.value,
                    child: Text(entry.key, style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedDrawSize = value ?? 32);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Description
              _buildGlassContainer(
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Tournament details...',
                    prefixIcon: const Icon(Icons.description, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    labelStyle: const TextStyle(color: Colors.white70),
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveTournament,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF37003C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  widget.tournament != null ? 'Update Tournament' : 'Create Tournament',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: child,
      ),
    );
  }

  Future<void> _saveTournament() async {
    if (_formKey.currentState!.validate() &&
        _startDate != null &&
        _endDate != null &&
        _selectedVenueId != null) {
      setState(() => _isSaving = true);

      // Create tournament object matching the API DTO structure
      final tournament = Tournament(
        id: widget.tournament?.id ?? '',
        tournamentName: _nameController.text,
        venueId: _selectedVenueId!,
        startDate: _startDate!,
        endDate: _endDate!,
        category: _selectedCategory,
        ageGroup: _selectedAgeGroup,
        tournamentType: _selectedType,
        drawSize: _selectedDrawSize,
        status: widget.tournament?.status ?? 'Upcoming',
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        createdAt: widget.tournament?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = Provider.of<TournamentProvider>(context, listen: false);
      String? error;
      
      if (widget.tournament != null) {
        // Update existing tournament
        error = await provider.updateTournament(widget.tournament!.id, tournament);
      } else {
        // Create new tournament
        error = await provider.addTournament(tournament);
      }

      if (mounted) {
        setState(() => _isSaving = false);
        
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
            SnackBar(
              content: Text(
                widget.tournament != null
                    ? 'Tournament updated successfully!'
                    : 'Tournament created successfully!',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          
          // Pop navigation after a short delay
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }
}
