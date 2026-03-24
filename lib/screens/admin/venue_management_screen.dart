import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/venue_provider.dart';
import '../../models/venue.dart';
import 'add_venue_screen.dart';

class VenueManagementScreen extends StatefulWidget {
  const VenueManagementScreen({super.key});

  @override
  State<VenueManagementScreen> createState() => _VenueManagementScreenState();
}

class _VenueManagementScreenState extends State<VenueManagementScreen> {
  @override
  void initState() {
    super.initState();
    // Load venues when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<VenueProvider>(context, listen: false).loadVenues();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Venue Management',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddVenueScreen()),
              );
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
        child: Consumer<VenueProvider>(
          builder: (context, venueProvider, _) {
            if (venueProvider.isLoading && venueProvider.venues.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
            if (venueProvider.errorMessage != null) {
              return Center(
                child: Text(
                  'Error: ${venueProvider.errorMessage}',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }
            final venues = venueProvider.venues;
            if (venues.isEmpty) {
              return const Center(
                child: Text(
                  'No venues yet. Tap + to add one.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => venueProvider.loadVenues(),
              color: const Color(0xFF00FF87),
              backgroundColor: const Color(0xFF37003C),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: venues.length,
                itemBuilder: (context, index) {
                  final venue = venues[index];
                  return _VenueCard(
                    venue: venue,
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddVenueScreen(venue: venue),
                        ),
                      );
                    },
                    onDelete: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete Venue'),
                          content: Text('Delete ${venue.name}?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        final error = await venueProvider.deleteVenue(venue.id);
                        if (error != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error), backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VenueCard extends StatelessWidget {
  final Venue venue;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _VenueCard({
    required this.venue,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    venue.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.lightBlueAccent),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${venue.address}, ${venue.city}, ${venue.country}',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
            const SizedBox(height: 4),
            Text(
              'Courts: ${venue.numberOfCourts} • Surface: ${venue.courtSurface}',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                if (venue.isIndoor)
                  Chip(
                    label: const Text('Night Lighting'),
                    backgroundColor: Colors.green.withOpacity(0.3),
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                if (venue.hasLockerRooms)
                  Chip(
                    label: const Text('Locker Rooms'),
                    backgroundColor: Colors.blue.withOpacity(0.3),
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                if (venue.hasParking)
                  Chip(
                    label: const Text('Parking'),
                    backgroundColor: Colors.orange.withOpacity(0.3),
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
              ],
            ),
            if (venue.description != null) ...[
              const SizedBox(height: 8),
              Text(
                venue.description!,
                style: TextStyle(color: Colors.white.withOpacity(0.5)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
