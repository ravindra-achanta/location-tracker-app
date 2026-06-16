import 'package:flutter/material.dart';
import 'package:location_tracker/routes/app_route.dart';
import 'package:location_tracker/screens/home_screen.dart';
import 'package:location_tracker/screens/location_history.dart';

// Central route generator for the app.
// Converts named routes into material page routes with the correct screen widget.
class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case AppRoutes.history:
        return MaterialPageRoute(builder: (_) => const LocationHistory());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(body: Center(child: Text('No Route Found'))),
        );
    }
  }
}
