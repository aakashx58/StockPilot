import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_layout.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/theme_toggle_button.dart';

/// Shared layout for login/register: gradient backdrop, brand mark and a
/// centred card holding the form.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
    this.showBack = false,
  });

  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AppScaffold(
        backgroundColor: colors.brandGradient.first,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.brandGradient,
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 32.h, 20.w, 24.h),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 440.w),
                    child: Column(
                      children: [
                        const BrandMark(),
                        SizedBox(height: 24.h),
                        Card(
                          elevation: 6,
                          shadowColor: colors.shadow,
                          child: Padding(
                            padding: EdgeInsets.all(24.r),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  subtitle,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                form,
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        footer,
                      ],
                    ),
                  ),
                ),
              ),
              if (showBack)
                Positioned(
                  left: 4,
                  top: 4,
                  child: BackButton(color: colors.onBrand),
                ),
              Positioned(
                right: 4,
                top: 4,
                child: ThemeToggleButton(foreground: colors.onBrand),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.onDark = true});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final foreground = onDark ? colors.onBrand : scheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(size: 72.r),
        SizedBox(height: 12.h),
        Text(
          'StockPilot',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
        Text(
          'Catalogue & access manager',
          style: TextStyle(
            color: onDark ? colors.onBrandMuted : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Footer line on the gradient, e.g. "Don't have an account? Create one".
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: TextStyle(color: colors.onBrandMuted)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(foregroundColor: colors.onBrand),
          child: Text(
            action,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: colors.onBrand,
            ),
          ),
        ),
      ],
    );
  }
}
