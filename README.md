# Climate Control

A personal Flutter app for iOS and Android that shows room temperature and
humidity from BLE thermometers. Allows many phones to view the readings from
any number of sensors simultaneously.

<a href="release/climate-control.apk?raw=true"><img src="docs/download.png" width="432" alt="Download Climate Control for Android"></a>

Open the downloaded file on your phone and allow your browser to install apps
when Android asks.

<p align="center">
  <img src="docs/photo.jpg" width="480" alt="Climate Control on an iPhone and a OnePlus phone beside a Govee H5075 thermometer, all reading 77.9 °F">
  <br>
  <em>Climate Control app running on an iPhone 15 Pro Max and OnePlus 8T</em>
</p>

## Screenshots

| Home | History | Devices |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240" alt="Home screen"> | <img src="docs/screenshots/history.png" width="240" alt="History screen"> | <img src="docs/screenshots/devices.png" width="240" alt="Devices screen"> |
| Live reading for the selected sensor and the last 3 hours | Temperature or humidity over 1 hour, 24 hours or 7 days | Every sensor in range, with signal and battery |

| Settings | Sensor | Find |
|:---:|:---:|:---:|
| <img src="docs/screenshots/settings.png" width="240" alt="Settings screen"> | <img src="docs/screenshots/sensor.png" width="240" alt="Sensor screen"> | <img src="docs/screenshots/find.png" width="240" alt="Find screen"> |
| Temperature unit and stored readings | What the sensor broadcasts, decoded byte by byte | Signal strength as a guide to where the sensor is |

The screenshots use sample data.

## Architecture

```mermaid
flowchart LR
    subgraph ui ["UI (lib/ui)"]
        screens["Screens"] --> viewModels["View models"]
    end
    subgraph data ["Data (lib/data)"]
        repository["SensorRepository"]
        bluetooth["BluetoothService"]
        database["DatabaseService"]
    end
    subgraph platform ["Packages and native code"]
        ble["universal_ble<br>MainActivity.kt"]
        sqlite["sqflite"]
    end
    viewModels --> repository
    repository --> bluetooth --> ble
    repository --> database --> sqlite
```

1. `BluetoothService` scans for Bluetooth broadcasts and decodes the H5075's
   readings with `decodeGovee`.
2. `SensorRepository` is the single source of truth. It keeps the live state of
   each sensor, saves one reading per sensor per minute, and holds the settings.
3. Each feature's view model listens to the repository and exposes what its
   screens show.
4. Screens watch their view model and call its methods. `provider` supplies the
   repository to the whole app and creates each view model with its screen.

The models in `lib/domain/models.dart` are shared by every layer.

```text
lib/
├── main.dart                   Opens the database and starts the app
├── domain/models.dart          Reading, GoveeRecord, Sensor, ScanProblem
├── data/
│   ├── bluetooth_service.dart  Scanning, permissions, H5075 decoding
│   ├── database_service.dart   SQLite storage
│   └── sensor_repository.dart  Live sensors, saved readings, settings
└── ui/
    ├── core/                   Theme and shared widgets
    ├── home/                   Bottom navigation and Home tab
    ├── history/                History tab
    ├── devices/                Devices tab
    ├── settings/               Settings tab
    └── sensor/                 Sensor details and Find
test/                           Unit tests, in the same layout as lib/
release/climate-control.apk     The Android app behind the download link
```

## Running the app

You need:

- [Flutter](https://docs.flutter.dev/get-started) 3.50.2 or later
- A Govee H5075 thermometer

Then fetch the packages:

```sh
flutter pub get
```

### Android

Requires Android 7.0 or later, and Android Studio or the Android SDK
(`flutter doctor` lists anything missing).

1. Turn on USB debugging on the phone (Settings > Developer options) and
   connect it.
2. Run `flutter run`.
3. When the app asks, allow Nearby devices and Location with Precise on, and
   keep Location turned on.

### iOS

Requires a Mac with Xcode 15 or later, an iPhone on iOS 15 or later, and an
Apple ID signed in to Xcode (a free account works). CocoaPods is not needed:
Flutter uses Swift Package Manager for the iOS packages.

1. Turn on Developer Mode on the iPhone (Settings > Privacy & Security >
   Developer Mode) and connect it.
2. Run `open ios/Runner.xcworkspace`. Select the Runner target, open Signing &
   Capabilities, and choose your team. If Xcode says the bundle identifier is
   not available, change it to one of your own, such as
   `com.yourname.climatecontrol`.
3. Run `flutter run`.
4. With a free Apple account, iOS blocks the first launch until you trust the
   developer in Settings > General > VPN & Device Management.
5. Allow Bluetooth when the app asks.

### Tests

```sh
flutter test
flutter analyze
```

The app uses the Figtree font, under the SIL Open Font License
(`assets/fonts/OFL.txt`).
