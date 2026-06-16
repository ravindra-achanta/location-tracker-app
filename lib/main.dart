// Main entry point for the Location Tracker application.
// Initializes Flutter binding, device orientation, Hive storage, and the background service.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:location_tracker/data/models/location_model.dart';
import 'package:location_tracker/providers/home_screen_provider.dart';
import 'package:location_tracker/routes/app_route.dart';
import 'package:location_tracker/routes/route_generator.dart';
import 'package:location_tracker/services/background_service.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait orientation for the app.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Initialize Hive local storage and register the location data adapter.
  await Hive.initFlutter();
  Hive.registerAdapter(LocationModelAdapter());
  await Hive.openBox<LocationModel>('locations');

  // Prepare the background tracking service before the UI starts.
  await BackgroundTrackingService.initialize();

  // Start the app with a provider for the home screen state.
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => HomeScreenProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Location Tracker',
      initialRoute: AppRoutes.home,
      onGenerateRoute: RouteGenerator.generateRoute,
    );
  }
}
