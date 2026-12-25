import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_bloc.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/app_user.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../cart/bloc/cart_bloc.dart';

typedef _LegalSection = ({String heading, String body});

const _appVersion = '1.0.0';

const _termsSections = <_LegalSection>[
  (
    heading: '1. Using StockPilot',
    body:
        'StockPilot is a demonstration catalogue, cart and stock-management '
        'app. By creating an account or signing in you agree to use the app '
        'only for lawful purposes and to keep your sign-in details private.',
  ),
  (
    heading: '2. Accounts and roles',
    body:
        'Accounts are created locally on your device. Admin accounts manage '
        'the product catalogue and other accounts. User accounts (shoppers) '
        'can browse, add products to their cart and place simulated orders.',
  ),
  (
    heading: '3. Orders and payments',
    body:
        'Checkout is simulated: no real payment is taken and no goods are '
        'shipped. Order receipts are stored on this device for your reference '
        'and can be cleared by removing the app or its local data.',
  ),
  (
    heading: '4. Product information',
    body:
        'Product details, prices, ratings and stock levels are provided for '
        'demonstration purposes and may change or be refreshed from the '
        'catalogue service without notice. Stock levels shown in the cart are '
        'limited to the latest known availability.',
  ),
  (
    heading: '5. Acceptable use',
    body:
        'Do not attempt to bypass role restrictions, disrupt the app or use '
        'it in a way that harms other users. Access to admin tools is limited '
        'to accounts with the Admin role.',
  ),
  (
    heading: '6. Changes to these terms',
    body:
        'These terms may be updated as StockPilot evolves. Continued use after '
        'an update means you accept the revised terms. This demo does not '
        'provide a warranty of uninterrupted or error-free operation.',
  ),
];

const _privacySections = <_LegalSection>[
  (
    heading: 'What we store',
    body:
        'Your account name, email address, hashed password, role, onboarding '
        'progress, theme preference, cart items and order receipts are stored '
        'locally on this device. No analytics or advertising identifiers are '
        'collected.',
  ),
  (
    heading: 'Catalogue requests',
    body:
        'Product information is loaded from a public demo catalogue service. '
        'Those requests do not include your password or local account details. '
        'Standard network information required to make the request may be '
        'processed by that service.',
  ),
  (
    heading: 'Notifications',
    body:
        'If you allow notifications, StockPilot uses them only to show local '
        'order confirmations on this device. You can turn notifications off '
        'at any time in your device settings.',
  ),
  (
    heading: 'Your choices',
    body:
        'You can edit your account details from an admin account, change the '
        'theme from Profile, or clear the cart at any time. Deleting the app '
        'or clearing its storage removes the local data held by StockPilot.',
  ),
  (
    heading: 'Contact',
    body:
        'This is a demonstration app, so there is no external privacy desk. '
        'For questions about how data is handled, review this policy together '
        'with the Terms & Conditions in the app.',
  ),
];

/// Signed-in Profile hub: account summary, shopper cart shortcut, appearance
/// (theme mode) and legal/future settings. Role-specific actions live here
/// instead of crowding the app bar or bottom navigation.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to access StockPilot.',
      confirmLabel: 'Log out',
      icon: Icons.logout_rounded,
    );
    // The router's auth guard takes care of navigating to /login.
    if (confirmed) authBloc.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthBloc, AppUser?>(
      (bloc) => switch (bloc.state) {
        Authenticated(:final user) => user,
        _ => null,
      },
    );
    if (user == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final padding = AppLayout.gutter;

    return AppPageFrame(
      child: ListView(
        padding: EdgeInsets.fromLTRB(padding, 12.h, padding, 36.h),
        children: [
          _ProfileHeader(user: user),
          SizedBox(height: 22.h),
          if (!user.isAdmin) ...[
            const AppSectionHeader(
              title: 'Shopping',
              subtitle: 'Your cart, checkout and saved receipts',
            ),
            SizedBox(height: 10.h),
            _CartShortcutCard(
              onTap: () => context.push(AppRoutes.cart),
            ),
            SizedBox(height: 22.h),
          ],
          const AppSectionHeader(
            title: 'Appearance',
            subtitle: 'Personalise how StockPilot looks',
          ),
          SizedBox(height: 10.h),
          const _ThemeModeCard(),
          SizedBox(height: 22.h),
          const AppSectionHeader(
            title: 'Legal & more',
            subtitle: 'Policies, support and app information',
          ),
          SizedBox(height: 10.h),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.description_outlined,
                title: 'Terms & Conditions',
                subtitle: 'Rules for using StockPilot',
                onTap: () => _showLegalSheet(
                  context,
                  title: 'Terms & Conditions',
                  sections: _termsSections,
                ),
              ),
              Divider(height: 1, color: colors.divider),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                subtitle: 'How your data is handled',
                onTap: () => _showLegalSheet(
                  context,
                  title: 'Privacy Policy',
                  sections: _privacySections,
                ),
              ),
              Divider(height: 1, color: colors.divider),
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'About StockPilot',
                subtitle: 'Version $_appVersion',
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
          // SizedBox(height: 12.h),
          // Text(
          //   'More settings and support options will appear here as StockPilot '
          //   'grows.',
          //   textAlign: TextAlign.center,
          //   style: theme.textTheme.bodySmall?.copyWith(
          //     color: scheme.onSurfaceVariant,
          //   ),
          // ),
          SizedBox(height: 22.h),
          SizedBox(
            height: 48.h,
            child: OutlinedButton.icon(
              onPressed: () => _logout(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: colors.border),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
            ),
          ),
        ],
      ),
    );
  }
}

void _showLegalSheet(
  BuildContext context, {
  required String title,
  required List<_LegalSection> sections,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final scheme = theme.colorScheme;
      return SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 8.w, 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.of(sheetContext).divider),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
                itemCount: sections.length,
                separatorBuilder: (_, _) => SizedBox(height: 16.h),
                itemBuilder: (_, index) {
                  final section = sections[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.heading,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        section.body,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _showAboutDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return AlertDialog(
        icon: Image.asset(
          'assets/images/logo.png',
          width: 56.r,
          height: 56.r,
        ),
        title: const Text('StockPilot'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Version $_appVersion',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'A stock-aware catalogue, cart and role-management app built '
                'with Flutter.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAdmin = user.isAdmin;
    final badgeBackground = isAdmin
        ? scheme.tertiaryContainer
        : scheme.primaryContainer;
    final badgeForeground = isAdmin
        ? scheme.onTertiaryContainer
        : scheme.onPrimaryContainer;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(user: user, radius: 28),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBackground,
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                    child: Text(
                      isAdmin ? 'Admin · manages store' : 'User · shopper',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: badgeForeground,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartShortcutCard extends StatelessWidget {
  const _CartShortcutCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final count = state.itemCount;
        final orderCount = state.orders.length;
        final String subtitle;
        if (count > 0) {
          subtitle =
              '$count ${count == 1 ? 'item' : 'items'} · '
              '${Formatters.price(state.subtotal)}';
        } else if (orderCount > 0) {
          subtitle =
              '$orderCount saved ${orderCount == 1 ? 'order' : 'orders'}';
        } else {
          subtitle = 'Your cart is empty';
        }

        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 6.h,
            ),
            onTap: onTap,
            leading: Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: colors.primarySoft,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                color: scheme.primary,
                size: 21.r,
              ),
            ),
            title: Text(
              'My cart & orders',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (count > 0) ...[
                  Container(
                    constraints: BoxConstraints(
                      minWidth: 22.w,
                      minHeight: 22.w,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                ],
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemeModeCard extends StatelessWidget {
  const _ThemeModeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        final isDark = state.isDark;
        return Card(
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 6.h,
            ),
            value: isDark,
            onChanged: (_) =>
                context.read<ThemeBloc>().add(const ThemeToggled()),
            secondary: Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: colors.primarySoft,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: scheme.primary,
                size: 21.r,
              ),
            ),
            title: Text(
              'Dark mode',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              isDark
                  ? 'Blackish dark surfaces are on'
                  : 'Light surfaces are on',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
      onTap: onTap,
      leading: Container(
        width: 38.w,
        height: 38.w,
        decoration: BoxDecoration(
          color: colors.surfaceMutedSubtle,
          borderRadius: BorderRadius.circular(11.r),
        ),
        child: Icon(icon, color: scheme.primary, size: 19.r),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
