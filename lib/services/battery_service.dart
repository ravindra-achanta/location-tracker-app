import 'package:flutter/services.dart';

// Provides battery information via a platform channel.
// The native side should implement the 'getBatteryLevel' method.
class BatteryService {
  static const MethodChannel _channel = MethodChannel(
    'com.location_tracker/battery',
  );

  Future<int> getBatteryLevel() async {
    final int batteryLevel = await _channel.invokeMethod('getBatteryLevel');
    return batteryLevel;
  }
}
