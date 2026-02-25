import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../widgets/app_card.dart';
import 'app_detail_screen.dart';

class GroupedScreen extends StatelessWidget {
  final List<AppInfo> apps;

  const GroupedScreen({super.key, required this.apps});

  @override
  Widget build(BuildContext context) {
    if (apps.isEmpty) {
      return const Center(child: Text('NO APPS FOUND'));
    }

    final groupedApps = <String, List<AppInfo>>{};
    for (var app in apps) {
      groupedApps.putIfAbsent(app.framework, () => []).add(app);
    }

    // Sort keys alphabetically
    final sortedKeys = groupedApps.keys.toList()..sort();

    return ListView.builder(
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final framework = sortedKeys[index];
        final frameworkApps = groupedApps[framework]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 24,
                bottom: 8,
              ),
              child: Text(
                '$framework (${frameworkApps.length})'.toUpperCase(),
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(color: Colors.grey.shade400),
              ),
            ),
            ...frameworkApps.map(
              (app) => AppCard(
                app: app,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AppDetailScreen(app: app),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
