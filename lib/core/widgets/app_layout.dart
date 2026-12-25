import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared responsive layout system for every StockPilot screen.
///
/// - [AppLayout] centralizes breakpoints, gutters and content width.
/// - [AppScaffold] is the common root scaffold (optional app bar/nav/FAB and
///   consistent background) used by full-screen pages.
/// - [AppPageFrame] centres tab/page content at [AppLayout.maxContentWidth]
///   so phones stay edge-to-edge and tablets/desktop get balanced gutters.
/// - [AppSectionHeader] keeps section headings + \"See all\" actions uniform.
abstract final class AppLayout {
  const AppLayout._();

  /// Width at which the dashboard switches from a bottom bar to a side rail.
  static const double railBreakpoint = 840;

  /// Maximum content width (design units, scaled through `.w`).
  static const double maxContentWidth = 960;

  /// Standard page gutter (design units, scaled through `.w`).
  static const double gutterDesign = 16;

  /// Current scaled horizontal gutter.
  static double get gutter => gutterDesign.w;

  /// Standard page padding using the shared gutter.
  static EdgeInsets pagePadding({double top = 0, double bottom = 0}) =>
      EdgeInsets.fromLTRB(gutter, top.h, gutter, bottom.h);

  static bool useRail(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= railBreakpoint;
}

/// Common root [Scaffold] for full-screen pages.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      appBar: appBar,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}

/// Centres page content at [maxWidth] (design units) while giving children
/// tight bounded constraints, so scroll views / `Expanded` keep working.
class AppPageFrame extends StatelessWidget {
  const AppPageFrame({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidthPx = maxWidth.w;
        final width = constraints.maxWidth < maxWidthPx
            ? constraints.maxWidth
            : maxWidthPx;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : null;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: width, height: height, child: child),
        );
      },
    );
  }
}

/// Shared section heading with optional subtitle and a \"See all\" action.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                minimumSize: Size(0, 32.h),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: scheme.primary,
                textStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!),
                  SizedBox(width: 2.w),
                  Icon(Icons.chevron_right_rounded, size: 16.r),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

