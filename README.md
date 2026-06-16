# 📍 Location Tracker

A Flutter application that tracks and stores the device's location at regular intervals. The app supports background location tracking, local data storage, battery monitoring, and location history management.

---

## 🚀 Features

- ✅ Real-time location tracking
- ✅ Background location updates
- ✅ Location history storage using Hive
- ✅ Battery percentage monitoring
- ✅ Reverse geocoding (Latitude/Longitude → Address)
- ✅ Start and Stop tracking controls
- ✅ Provider state management
- ✅ Android foreground service support
- ✅ iOS location tracking support
- ✅ Location accuracy tracking
- ✅ Persistent tracking state after app restart

---

## 📱 Screens

### Home Screen
- Current location address
- Battery percentage
- Tracking status
- Start/Stop tracking button
- Recent location history

### History Screen
- Complete location tracking history
- Timestamp for each location
- Location accuracy details

---

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|----------|
| Flutter | Cross-platform app development |
| Provider | State Management |
| Hive | Local Database |
| Geolocator | Location Services |
| Geocoding | Address Conversion |
| Flutter Background Service | Background Execution |
| Permission Handler | Runtime Permissions |
| Flutter Local Notifications | Foreground Service Notifications |

---

## 📦 Dependencies

```yaml
provider:
hive:
hive_flutter:
hive_generator:
build_runner:
geolocator:
geocoding:
permission_handler:
flutter_background_service:
flutter_background_service_android:
flutter_local_notifications:
```

---

## ⚙️ Installation

### Clone Repository

### Install Dependencies

```bash
flutter pub get
```

### Generate Hive Files

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Run Application

```bash
flutter run
```

---

## 🔐 Permissions

### Android

Required permissions:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION"/>
```

---

### iOS

Add the following keys to `Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access while in use.</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs location access to track your location in the background.</string>

<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs location access to track your location in the background.</string>
```

Enable:

- Background Modes
  - Location Updates


## 📊 Stored Location Data

Each location record contains:

```dart
{
  latitude,
  longitude,
  accuracy,
  timestamp
}
```

---

## 🔄 Tracking Flow

```text
User Starts Tracking
          ↓
Permission Check
          ↓
Background Service Starts
          ↓
Location Retrieved
          ↓
Saved to Hive Database
          ↓
UI Updated Automatically
```