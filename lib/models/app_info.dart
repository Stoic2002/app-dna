import 'dart:typed_data';
import 'dart:convert';

class AppInfo {
  final String packageName;
  final String appName;
  final String versionName;
  final int versionCode;
  final int apkSize;
  final String framework;
  final Uint8List? icon;
  final bool isSystemApp;
  final DateTime installTime;
  final DateTime updateTime;
  final int minSdkVersion;
  final int targetSdkVersion;
  final List<String> permissions;

  AppInfo({
    required this.packageName,
    required this.appName,
    required this.versionName,
    required this.versionCode,
    required this.apkSize,
    required this.framework,
    this.icon,
    required this.isSystemApp,
    required this.installTime,
    required this.updateTime,
    required this.minSdkVersion,
    required this.targetSdkVersion,
    required this.permissions,
  });

  factory AppInfo.fromMap(Map<Object?, Object?> map) {
    Uint8List? decodedIcon;
    final iconBase64 = map['icon'] as String?;
    if (iconBase64 != null && iconBase64.isNotEmpty) {
      try {
        decodedIcon = base64Decode(iconBase64);
      } catch (e) {
        // Ignore decode errors
      }
    }

    List<String> parsedPermissions = [];
    if (map['permissions'] != null) {
      final perms = map['permissions'] as List<dynamic>;
      parsedPermissions = perms.map((e) => e.toString()).toList();
    }

    return AppInfo(
      packageName: map['packageName'] as String? ?? 'Unknown',
      appName: map['appName'] as String? ?? 'Unknown',
      versionName: map['versionName'] as String? ?? 'Unknown',
      versionCode: (map['versionCode'] as num?)?.toInt() ?? 0,
      apkSize: (map['apkSize'] as num?)?.toInt() ?? 0,
      framework: map['framework'] as String? ?? 'Native',
      icon: decodedIcon,
      isSystemApp: map['isSystemApp'] as bool? ?? false,
      installTime: DateTime.fromMillisecondsSinceEpoch(
        (map['installTime'] as num?)?.toInt() ?? 0,
      ),
      updateTime: DateTime.fromMillisecondsSinceEpoch(
        (map['updateTime'] as num?)?.toInt() ?? 0,
      ),
      minSdkVersion: (map['minSdkVersion'] as num?)?.toInt() ?? 0,
      targetSdkVersion: (map['targetSdkVersion'] as num?)?.toInt() ?? 0,
      permissions: parsedPermissions,
    );
  }
}
