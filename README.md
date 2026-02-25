# AppDNA 🧬

AppDNA is a Flutter-based Android application that analyzes all installed apps on your device to determine which framework they were built with. It supports detecting a wide variety of modern mobile app development frameworks by performing deep ZIP composition analysis on installed APKs.

## Features

- **Deep Framework Detection**: Scans the internal APK structure to identify signatures for:
  - **Flutter** (`libflutter.so`, `flutter_assets`)
  - **React Native** (`libreactnativejni.so`, `index.android.bundle`)
  - **Xamarin** (`libmono-android.so`, `.dll` assemblies)
  - **Unity** (`libunity.so`, `assets/bin/Data/`)
  - **Cordova / Ionic** (`assets/www/cordova.js`)
  - **Lynx (ByteDance)** (`liblynx.so`, `liblynxcore.so`)
  - **Native App** (Java/Kotlin native Android applications)
- **Detailed App Parsing**: Extracts and displays app Name, Package Name, Version Code, Base64 App Icon, APK Size, Minimum & Target SDKs, and Timestamps. 
- **Permission Analysis**: Lists requested Android permissions, highlighting dangerous/system-level permissions in red.
- **Data Visualization**: Includes interactive Pie and Bar charts to visualize framework market share on your device at a glance.
- **Pixel Aesthetic UI**: Designed with a unique retro 8-bit, blocky dark mode aesthetic inspired by Minecraft / VT323 typography.

## How It Works

AppDNA utilizes a custom `MethodChannel` bridging the Flutter UI layer with native Android Kotlin code. 
Instead of relying solely on package names, the Native layer queries `PackageManager.getInstalledApplications` and directly mounts each target APK as a `ZipFile`. It then scans the root directories and shared libraries within the zip for specific engine binaries and structures, granting a highly accurate detection rate.

## Getting Started 🚀

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (The project uses `fvm` - Flutter Version Management)
- Android Studio / Android SDK
- A physical Android device or Emulator running Android 11+ (API 30+)

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/stoic2002/appdna.git
   cd appdna
   ```

2. Install dependencies:
   ```bash
   fvm flutter pub get
   ```

3. Run the application:
   ```bash
   fvm flutter run
   ```

*Note: The app requires the `QUERY_ALL_PACKAGES` permission in `AndroidManifest.xml` to list installed applications.*


