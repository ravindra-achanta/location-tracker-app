import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:location_tracker/providers/home_screen_provider.dart';
import 'package:provider/provider.dart';

// Screen that displays the full list of saved location history records.
class LocationHistory extends StatefulWidget {
  const LocationHistory({super.key});

  @override
  State<LocationHistory> createState() => _LocationHistoryState();
}

class _LocationHistoryState extends State<LocationHistory> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 200, 213, 246),
        title: const Text(
          'Location History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 22, 60, 150),
          ),
        ),
      ),
      body: Consumer<HomeScreenProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Tracking History",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 22, 60, 150),
                  ),
                ),
                buildLocationList(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  // Builds the list of history cards or shows loading/empty states.
  Widget buildLocationList(provider) {
    return Expanded(
      child: provider.isLoadingLocations
          ? const Center(child: CircularProgressIndicator())
          : provider.locations.isEmpty
          ? const Center(child: Text('No Locations Found'))
          : Builder(
              builder: (context) {
                final locations = provider.locations.reversed.toList();

                return ListView.builder(
                  itemCount: locations.length,
                  itemBuilder: (context, index) {
                    final location = locations[index];

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          size: 35,
                          color: Color.fromARGB(255, 22, 60, 150),
                        ),
                        title: Row(
                          mainAxisAlignment: .spaceBetween,
                          children: [
                            Text(
                              '${DateFormat('MMM dd, yyyy').format(location.timestamp)}',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '• ${DateFormat('HH:mm').format(location.timestamp)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${location.latitude} , ${location.longitude}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                                color: Color.fromARGB(255, 22, 60, 150),
                              ),
                            ),
                            Text(
                              'Accuracy: ${location.accuracy.toStringAsFixed(2)} m',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
