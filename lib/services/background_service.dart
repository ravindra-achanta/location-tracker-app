import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:location_tracker/services/location_service.dart';

import '../data/models/location_model.dart';

// Configures and starts the native background service for periodic location logging.
class BackgroundTrackingService {
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    // Create an Android notification channel for the background service.
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'location_tracking',
      'Location Tracking',
      description: 'Location tracking service',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin notifications =
        FlutterLocalNotificationsPlugin();

    await notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        foregroundServiceNotificationId: 100,
        notificationChannelId: 'location_tracking',
        initialNotificationTitle: 'Location Tracking',
        initialNotificationContent: 'Tracking location every 60 seconds',
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  debugPrint('IOS BACKGROUND CALLBACK');
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  debugPrint('BACKGROUND SERVICE STARTED');

  try {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LocationModelAdapter());
    }

    final box = await Hive.openBox<LocationModel>('locations');

    // Save the current location to Hive and notify the UI.
    Future<void> saveLocation() async {
      try {
        final position = await LocationService().getCurrentLocation();

        final location = LocationModel(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
          timestamp: DateTime.now(),
        );

        await box.add(location);
        debugPrint('LOCATION SAVED => ${box.length}');

        service.invoke('locationSaved', {'count': box.length});
      } catch (e) {
        debugPrint('SAVE ERROR => $e');
      }
    }

    // Immediately save once and then repeat every 60 seconds.
    await saveLocation();
    Timer.periodic(const Duration(seconds: 60), (_) async {
      debugPrint('CLOCKING TIME ===================>');
      await saveLocation();
    });

    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  } catch (e, s) {
    debugPrint(e.toString());
    debugPrint(s.toString());
  }
}
