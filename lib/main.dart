import 'package:flutter/material.dart';
import 'theme/pixel_theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppDNA());
}

class AppDNA extends StatelessWidget {
  const AppDNA({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AppDNA',
      theme: PixelTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
