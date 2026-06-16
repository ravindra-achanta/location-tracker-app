import 'package:flutter/material.dart';
import 'package:location_tracker/providers/home_screen_provider.dart';
import 'package:location_tracker/routes/app_route.dart';
import 'package:location_tracker/widgets/button.dart';
import 'package:location_tracker/widgets/info_card.dart';
import 'package:intl/intl.dart';
import 'package:location_tracker/widgets/status_tag.dart';
import 'package:provider/provider.dart';

// Home screen showing battery, current location, tracking status, and recent
// saved locations. It also controls starting/stopping the background service.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Load initial state after the first frame.
    Future.microtask(() {
      final provider = context.read<HomeScreenProvider>();
      provider.loadLocations();
      provider.startBatteryMonitoring();
      provider.getCurrentAddress();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final provider = context.read<HomeScreenProvider>();
      provider.loadLocations();
      provider.checkTrackingStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 200, 213, 246),
        title: const Text(
          'Location Tracker',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 22, 60, 150),
          ),
        ),
        leading: const Icon(
          Icons.location_on,
          color: Color.fromARGB(255, 22, 60, 150),
        ),
      ),
      body: Consumer<HomeScreenProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                const SizedBox(height: 16),
                provider.currentAddress == 'Failed'
                    ? Column(
                        children: [
                          const Text(
                            "Location Permission denied!",
                            style: TextStyle(color: Colors.red),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Future.microtask(() {
                                final provider = context
                                    .read<HomeScreenProvider>();
                                provider.loadLocations();
                                provider.startBatteryMonitoring();
                                provider.getCurrentAddress();
                              });
                            },
                            child: const Text("Retry Location"),
                          ),
                        ],
                      )
                    : const SizedBox(),
                info_cards(provider),
                const SizedBox(height: 10),
                buildCardContainer(provider),
                const SizedBox(height: 10),
                buildStartStopButtons(provider),
                const SizedBox(height: 20),
                buildListHeading(provider),
                const Divider(),
                buildLocationList(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget info_cards(provider) {
    return Row(
      children: [
        Flexible(
          child: InfoCard(
            title: "Battery",
            value: "${provider.batteryPercentage}%",
            icon: Icons.battery_charging_full,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: InfoCard(
            title: "Location",
            value: provider.currentAddress,
            icon: Icons.location_pin,
          ),
        ),
      ],
    );
  }

  // Shows the current tracking state with an icon and status tag.
  Widget buildCardContainer(provider) {
    return SizedBox(
      height: 150,
      width: double.infinity,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(
            color: Color.fromARGB(255, 22, 60, 150),
            width: 1,
          ),
        ),
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              provider.isTracking ? Icons.gps_fixed : Icons.location_disabled,
              size: 60,
              color: provider.isTracking ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 12),
            StatusTag(
              name: provider.isTracking
                  ? "Tracking Location"
                  : "Start Tracking",
              color: provider.isTracking ? Colors.green : Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStartStopButtons(provider) {
    return provider.status == TrackingStatus.loading
        ? const CircularProgressIndicator()
        : MyButton(
            buttonText: provider.isTracking
                ? "STOP TRACKING"
                : "START TRACKING",
            backgroundColor: provider.isTracking
                ? Colors.red
                : const Color.fromARGB(255, 22, 60, 150),
            icon: provider.isTracking ? Icons.stop : Icons.play_arrow,
            onButtonClicked: provider.isTracking
                ? provider.stopTracking
                : provider.startTracking,
          );
  }

  Widget buildListHeading(provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_history,
                color: Color.fromARGB(255, 22, 60, 150),
              ),
              const SizedBox(width: 10),
              Text(
                'Recent locations (${provider.locations.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 22, 60, 150),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.history);
            },
            child: const Text(
              "See all",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${DateFormat('MMM dd, yyyy').format(location.timestamp)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '• ${DateFormat('HH:mm').format(location.timestamp)}',
                              style: const TextStyle(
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
                              style: const TextStyle(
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
