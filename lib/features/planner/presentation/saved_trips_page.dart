import 'package:flutter/material.dart';
import 'package:wanderly/features/planner/domain/itinerary.dart';

class SavedTripsPage extends StatelessWidget {
  const SavedTripsPage({required this.trips, required this.onOpen, super.key});
  final List<Itinerary> trips;
  final void Function(Itinerary) onOpen;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved trips')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (trips.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Save a draft itinerary and it will appear here.'),
            ),
          ),
        for (final trip in trips)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.landscape_outlined),
              ),
              title: Text(
                trip.destination,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${trip.days.length} days · ${trip.mode == 'live' ? 'AI draft' : 'Template draft'}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                onOpen(trip);
                Navigator.pop(context);
              },
            ),
          ),
        const Text(
          'Saved drafts are accessible in this app session; persistent offline storage is not implemented.',
        ),
      ],
    ),
  );
}
