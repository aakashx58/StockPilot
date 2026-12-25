import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// StockPilot logo tile. The source artwork is navy/blue on transparent, so
/// it always sits on a white rounded tile to stay legible on any background
/// in both light and dark themes.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64, this.showShadow = true});

  /// Outer tile size in logical pixels (callers pass `.r` values).
  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.11),
      decoration: BoxDecoration(
        color: colors.onBrand,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: colors.primarySoft),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: size * 0.22,
                  offset: Offset(0, size * 0.08),
                ),
              ]
            : null,
      ),
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
        semanticLabel: 'StockPilot logo',
      ),
    );
  }
}
