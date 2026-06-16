import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location_tracker/data/models/location_model.dart';
import 'package:location_tracker/services/battery_service.dart';
import 'package:location_tracker/services/hive_service.dart';
import 'package:location_tracker/services/location_service.dart';
import 'package:permission_handler/permission_handler.dart';

// Represents the current tracking state of the app.
enum TrackingStatus { initial, loading, tracking, stopped, error }

// Provider used by the home screen to manage app state, background service status,
// battery updates, location history, and address lookups.
class HomeScreenProvider extends ChangeNotifier {
  final HiveService _hiveService = HiveService();
  final BatteryService _batteryService = BatteryService();
  bool isLoadingLocations = false;

  int batteryPercentage = 0;
  List<LocationModel> locations = [];
  TrackingStatus status = TrackingStatus.initial;
  Position? currentPosition;
  String currentAddress = "....";
  String? errorMessage;

  Timer? _batteryTimer;
  StreamSubscription? _locationSubscription;

  HomeScreenProvider() {
    _listenForLocationUpdates();
    checkTrackingStatus();
  }

  bool get isTracking => status == TrackingStatus.tracking;

  // Fetch current GPS position and resolve it to a human-friendly address.
  Future<void> getCurrentAddress() async {
    try {
      await LocationService().requestLocationPermission();
      debugPrint('PERMISSION => ${(await Geolocator.checkPermission())}');
      final position = await LocationService().getCurrentLocation();

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      currentAddress = placemarks.first.locality ?? "Unknown";
      notifyListeners();
    } catch (e) {
      currentAddress = "Failed";
      notifyListeners();
    }
  }

  // Determine whether the background service is currently running.
  Future<void> checkTrackingStatus() async {
    try {
      final service = FlutterBackgroundService();
      final isRunning = await service.isRunning();

      status = isRunning ? TrackingStatus.tracking : TrackingStatus.stopped;
      debugPrint('SERVICE RUNNING => $isRunning');
      debugPrint('STATUS => ${status.name}');

      notifyListeners();
    } catch (e) {
      debugPrint('CHECK STATUS ERROR => $e');
    }
  }

  // Listen for events from the background service so the UI updates when new
  // locations are saved.
  void _listenForLocationUpdates() {
    final service = FlutterBackgroundService();

    _locationSubscription = service.on('locationSaved').listen((event) async {
      debugPrint('LOCATION SAVED EVENT RECEIVED');
      await loadLocations();
      isLoadingLocations = false;
      notifyListeners();
    });
  }

  // Start the background tracking service.
  Future<void> startTracking() async {
    try {
      debugPrint('START TRACKING CLICKED');
      isLoadingLocations = true;
      status = TrackingStatus.loading;
      notifyListeners();

      await Permission.notification.request();
      final service = FlutterBackgroundService();
      await service.startService();
      status = TrackingStatus.tracking;
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      isLoadingLocations = false;
      status = TrackingStatus.error;
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Stop the background tracking service.
  Future<void> stopTracking() async {
    try {
      final service = FlutterBackgroundService();
      service.invoke('stopService');
      status = TrackingStatus.stopped;
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // Start periodic battery level updates.
  void startBatteryMonitoring() {
    loadBatteryPercentage();
    _batteryTimer?.cancel();
    _batteryTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) async => await loadBatteryPercentage(),
    );
  }

  // Load the current battery percentage from the platform service.
  Future<void> loadBatteryPercentage() async {
    try {
      batteryPercentage = await _batteryService.getBatteryLevel();
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // Load saved locations from Hive storage.
  Future<void> loadLocations() async {
    try {
      debugPrint('Loading locations from Hive');
      locations = await _hiveService.getLocations();
      debugPrint('Locations Loaded => ${locations.length}');
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
    }
  }

  @override
  void dispose() {
    _batteryTimer?.cancel();
    _locationSubscription?.cancel();
    super.dispose();
  }
}
