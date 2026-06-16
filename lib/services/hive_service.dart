import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:location_tracker/data/models/location_model.dart';

// A lightweight wrapper around Hive storage logic for location records.
class HiveService {
  static const String boxName = 'locations';

  // Load all saved locations from Hive.
  Future<List<LocationModel>> getLocations() async {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box<LocationModel>(boxName).close();
    }

    final box = await Hive.openBox<LocationModel>(boxName);
    debugPrint('Reading Hive Records. Total: ${box.length}');
    return box.values.toList();
  }

  // Remove all saved locations from the local Hive box.
  Future<void> clearLocations() async {
    final box = await Hive.openBox<LocationModel>(boxName);
    await box.clear();
  }
}
