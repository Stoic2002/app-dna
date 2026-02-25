import 'package:flutter/services.dart';
import '../models/app_info.dart';

class AppService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.appdna/apps',
  );

  static Future<List<AppInfo>> getInstalledApps({
    bool includeSystem = false,
  }) async {
    try {
      final List<dynamic>? result = await _channel.invokeMethod(
        'getInstalledApps',
        {'includeSystem': includeSystem},
      );

      if (result == null) return [];

      return result
          .map((item) => AppInfo.fromMap(item as Map<Object?, Object?>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get installed apps: $e');
    }
  }
}
