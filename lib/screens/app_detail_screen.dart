import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../theme/pixel_theme.dart';
import '../widgets/pixel_widgets.dart';

class AppDetailScreen extends StatelessWidget {
  final AppInfo app;

  const AppDetailScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('APP DETAILS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildAppInfo(context),
            const SizedBox(height: 16),
            _buildSdkInfo(context),
            const SizedBox(height: 16),
            _buildFrameworkDetected(context),
            const SizedBox(height: 16),
            _buildPermissions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return PixelContainer(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              border: Border.all(color: PixelTheme.borderColor, width: 2),
            ),
            child: app.icon != null
                ? Image.memory(app.icon!, fit: BoxFit.cover)
                : const Icon(
                    Icons.android,
                    size: 40,
                    color: PixelTheme.primaryAccess,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.appName,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  app.packageName,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                FrameworkBadge(framework: app.framework),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfo(BuildContext context) {
    final formatInstall =
        '${app.installTime.year}-${app.installTime.month.toString().padLeft(2, '0')}-${app.installTime.day.toString().padLeft(2, '0')}';
    final formatUpdate =
        '${app.updateTime.year}-${app.updateTime.month.toString().padLeft(2, '0')}-${app.updateTime.day.toString().padLeft(2, '0')}';
    final sizeMb = (app.apkSize / (1024 * 1024)).toStringAsFixed(2);

    return PixelContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('APP INFO', style: Theme.of(context).textTheme.displaySmall),
          const Divider(
            color: PixelTheme.borderColor,
            thickness: 2,
            height: 24,
          ),
          PixelInfoRow(label: 'Version:', value: app.versionName),
          PixelInfoRow(
            label: 'Version Code:',
            value: app.versionCode.toString(),
          ),
          PixelInfoRow(label: 'APK Size:', value: '$sizeMb MB'),
          PixelInfoRow(
            label: 'Type:',
            value: app.isSystemApp ? 'SYSTEM APP' : 'USER APP',
            valueColor: app.isSystemApp ? Colors.red : PixelTheme.primaryAccess,
          ),
          PixelInfoRow(label: 'Install Date:', value: formatInstall),
          PixelInfoRow(label: 'Update Date:', value: formatUpdate),
        ],
      ),
    );
  }

  Widget _buildSdkInfo(BuildContext context) {
    return PixelContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SDK INFO', style: Theme.of(context).textTheme.displaySmall),
          const Divider(
            color: PixelTheme.borderColor,
            thickness: 2,
            height: 24,
          ),
          PixelInfoRow(label: 'Min SDK:', value: 'API ${app.minSdkVersion}'),
          PixelInfoRow(
            label: 'Target SDK:',
            value: 'API ${app.targetSdkVersion}',
          ),
        ],
      ),
    );
  }

  Widget _buildFrameworkDetected(BuildContext context) {
    final color = PixelTheme.getFrameworkColor(app.framework);
    String desc;

    switch (app.framework) {
      case 'Flutter':
        desc =
            'Built with Flutter using Dart. Found libflutter.so or flutter_assets.';
        break;
      case 'React Native':
        desc =
            'Built with React Native. Found libreactnativejni.so or index.android.bundle.';
        break;
      case 'Xamarin':
        desc =
            'Built with Xamarin. Found libmono-android.so or .dll assemblies.';
        break;
      case 'Cordova/Ionic':
        desc = 'Built with Cordova/Ionic. Found assets/www/cordova.js.';
        break;
      case 'Unity':
        desc = 'Built with Unity. Found libunity.so or Unity data folders.';
        break;
      case 'Lynx':
        desc = 'Built with ByteDance Lynx. Found liblynx.so or liblynxcore.so.';
        break;
      case 'Native':
        desc =
            'Likely built natively with Java/Kotlin. No cross-platform signatures found.';
        break;
      default:
        desc = 'Unknown framework.';
    }

    return PixelContainer(
      borderColor: color,
      backgroundColor: color.withValues(alpha: 0.05),
      child: Column(
        children: [
          Text(
            'FRAMEWORK DETECTED',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 16),
          getFrameworkIcon(app.framework, size: 64),
          const SizedBox(height: 16),
          Text(
            app.framework.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissions(BuildContext context) {
    final dangerous = [
      'CAMERA',
      'LOCATION',
      'CONTACTS',
      'SMS',
      'PHONE',
      'STORAGE',
      'RECORD_AUDIO',
    ];

    return PixelContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PERMISSIONS (${app.permissions.length})',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const Divider(
            color: PixelTheme.borderColor,
            thickness: 2,
            height: 24,
          ),
          if (app.permissions.isEmpty)
            const Text('No permissions requested.')
          else
            ...app.permissions.map((p) {
              final isDangerous = dangerous.any(
                (d) => p.toUpperCase().contains(d),
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 12,
                      color: isDangerous
                          ? Colors.red
                          : PixelTheme.primaryAccess,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        p.replaceFirst('android.permission.', ''),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDangerous
                              ? Colors.red.shade300
                              : Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
