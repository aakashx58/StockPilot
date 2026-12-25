import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../data/models/app_user.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../cart/bloc/cart_bloc.dart';
import '../../products/view/product_actions.dart';
import '../../users/view/user_form_sheet.dart';

/// Navigation destination for one dashboard tab. Branch index in
/// [StatefulShellRoute] matches its position in [_destinations]:
/// 0 Home, 1 Products, 2 Users (admin only), 3 Profile.
class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Tab chrome for `/home`, `/products`, `/profile` and (admins only) `/users`.
/// Uses a go_router [StatefulShellRoute.indexedStack], so each branch keeps
/// its own scroll/search state.
///
/// Navigation bar always has at least 3 destinations for both roles:
/// - Admin: Home, Products, Users, Profile
/// - User: Home, Products, Profile
///
/// Cart/checkout is not a tab: shopper accounts open it from Profile, and the
/// app bar no longer hosts cart or theme toggles.
class DashboardShell extends StatelessWidget {
  const DashboardShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _Destination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _Destination(
      label: 'Products',
      icon: Icons.shopping_bag_outlined,
      selectedIcon: Icons.shopping_bag_rounded,
    ),
    _Destination(
      label: 'Users',
      icon: Icons.group_outlined,
      selectedIcon: Icons.group_rounded,
    ),
    _Destination(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  static const _homeBranch = 0;
  static const _productsBranch = 1;
  static const _usersBranch = 2;
  static const _profileBranch = 3;

  static const _adminBranches = [
    _homeBranch,
    _productsBranch,
    _usersBranch,
    _profileBranch,
  ];
  static const _userBranches = [_homeBranch, _productsBranch, _profileBranch];

  void _selectBranch(int branchIndex) => navigationShell.goBranch(
    branchIndex,
    // Tapping the active tab again returns it to its root.
    initialLocation: branchIndex == navigationShell.currentIndex,
  );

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
    final theme = Theme.of(context);
    final isAdmin = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isAdmin,
    );
    final user = context.select<AuthBloc, AppUser?>(
      (bloc) => switch (bloc.state) {
        Authenticated(:final user) => user,
        _ => null,
      },
    );
    final isWide = AppLayout.useRail(context);
    final visibleBranches = isAdmin ? _adminBranches : _userBranches;
    final currentBranch = navigationShell.currentIndex;
    final visibleIndex = visibleBranches.indexOf(currentBranch);
    final selectedIndex = visibleIndex < 0 ? 0 : visibleIndex;
    final destination =
        currentBranch >= 0 && currentBranch < _destinations.length
        ? _destinations[currentBranch]
        : _destinations.first;

    return AppScaffold(
      appBar: AppBar(
        toolbarHeight: 68.h,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (user != null)
              Text(
                'Welcome back, ${Formatters.firstName(user.name)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
        if (user != null)
          _AccountMenu(user: user, onLogout: () => _logout(context)),
        // Notification button with unread count badge.
        if (user != null) ...[
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              final unread = cartState.lastOrder != null ? 1 : 0;
              return IconButton(
                tooltip: 'Notifications',
                  onPressed: () => context.push('/notifications'),
                icon: Badge(
                  label: unread > 0 ? Text('$unread', style: const TextStyle(fontSize: 10)) : null,
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
            const SizedBox(width: 8),
        ] else ...[
            const SizedBox(width: 8),
        ],
      ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) =>
                      _selectBranch(visibleBranches[index]),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final branch in visibleBranches)
                      NavigationRailDestination(
                        icon: Icon(_destinations[branch].icon),
                        selectedIcon: Icon(_destinations[branch].selectedIcon),
                        label: Text(_destinations[branch].label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            )
          : navigationShell,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) =>
                  _selectBranch(visibleBranches[index]),
              destinations: [
                for (final branch in visibleBranches)
                  NavigationDestination(
                    icon: Icon(_destinations[branch].icon),
                    selectedIcon: Icon(_destinations[branch].selectedIcon),
                    label: _destinations[branch].label,
                  ),
              ],
            ),
      floatingActionButton: !isAdmin
          ? null
          : switch (currentBranch) {
              _homeBranch || _productsBranch => FloatingActionButton.extended(
                heroTag: 'add-product',
                onPressed: () => openProductForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add product'),
              ),
              _usersBranch => FloatingActionButton.extended(
                heroTag: 'add-user',
                onPressed: () => openUserForm(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Add user'),
              ),
              _ => null,
            },
    );
  }
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({required this.user, required this.onLogout});

  final AppUser user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Account',
      offset: const Offset(0, 52),
      onSelected: (value) {
        if (value == 'logout') onLogout();
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(user.name),
            subtitle: Text('${user.email} · ${user.role.label}'),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout_rounded),
            title: Text('Log out'),
          ),
        ),
      ],
    );
  }
}
