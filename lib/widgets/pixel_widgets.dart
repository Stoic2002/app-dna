import 'package:flutter/material.dart';
import '../theme/pixel_theme.dart';
import 'package:flutter_svg/flutter_svg.dart';

Widget getFrameworkIcon(String framework, {double size = 24}) {
  String assetName;
  switch (framework) {
    case 'Flutter':
      assetName = 'flutter.svg';
      break;
    case 'React Native':
      assetName = 'react_native.svg';
      break;
    case 'Xamarin':
      assetName = 'xamarin.svg';
      break;
    case 'Cordova/Ionic':
      assetName = 'ionic.svg';
      break;
    case 'Unity':
      assetName = 'unity.svg';
      break;
    case 'Lynx':
      assetName = 'lynx.svg';
      break;
    case 'Native':
      assetName = 'native.svg';
      break;
    default:
      assetName = 'unknown.png';
      return const Icon(Icons.help_outline);
  }
  return SvgPicture.asset(
    'assets/frameworks/$assetName',
    width: size,
    height: size,
  );
}

class PixelContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  const PixelContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.margin = EdgeInsets.zero,
    this.backgroundColor = PixelTheme.surface,
    this.borderColor = PixelTheme.borderColor,
    this.borderWidth = 2.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget container = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: container);
    }
    return container;
  }
}

class FrameworkBadge extends StatelessWidget {
  final String framework;

  const FrameworkBadge({super.key, required this.framework});

  @override
  Widget build(BuildContext context) {
    final color = PixelTheme.getFrameworkColor(framework);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          getFrameworkIcon(framework, size: 16),
          const SizedBox(width: 8),
          Text(
            framework.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class PixelInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? labelColor;
  final Color? valueColor;

  const PixelInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.labelColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: labelColor ?? Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: valueColor ?? Colors.white,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
