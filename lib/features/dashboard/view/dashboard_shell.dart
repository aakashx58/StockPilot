import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/formatters.dart';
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
/// - User: Home, Products, Profile, Cart
///
/// Cart is a shopper-only full-screen route outside the tab shell; admins
/// cannot shop, so they never see a Cart destination.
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

    // Shoppers see Orders before Profile so Profile stays last; admins see no
    // Orders (they cannot shop). Orders is a shopper-only route pushed outside
    // the tab shell, so it is not part of visibleBranches.
    final showOrders = !isAdmin;
    final List<NavigationDestination> navDests = [];
    final List<Object?> navActions = []; // branch index or 'orders'
    for (final branch in visibleBranches) {
      if (showOrders && branch == _profileBranch) {
        navDests.add(const NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'Orders',
        ));
        navActions.add('orders');
      }
      navDests.add(NavigationDestination(
        icon: Icon(_destinations[branch].icon),
        selectedIcon: Icon(_destinations[branch].selectedIcon),
        label: _destinations[branch].label,
      ));
      navActions.add(branch);
    }
    int navSelectedIndex = 0;
    for (var i = 0; i < navActions.length; i++) {
      if (navActions[i] is int && navActions[i] == currentBranch) {
        navSelectedIndex = i;
        break;
      }
    }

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
        if (user != null) ...[
          // Cart shortcut (shoppers only), placed before notifications.
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              final itemCount = cartState.itemCount;
              return IconButton(
                tooltip: 'Cart',
                onPressed: () => context.push(AppRoutes.cart),
                icon: itemCount > 0
                    ? Badge(
                        label: Text(
                          '$itemCount',
                          style: const TextStyle(fontSize: 10),
                        ),
                        child: const Icon(Icons.shopping_cart_outlined),
                      )
                    : const Icon(Icons.shopping_cart_outlined),
              );
            },
          ),
          const SizedBox(width: 4),
          // Notification button with badge only when there are unread items.
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              final unread = cartState.lastOrder != null ? 1 : 0;
              return IconButton(
                tooltip: 'Notifications',
                onPressed: () => context.push(AppRoutes.notifications),
                icon: unread > 0
                    ? Badge(
                        label: Text(
                          '$unread',
                          style: const TextStyle(fontSize: 10),
                        ),
                        child: const Icon(Icons.notifications_outlined),
                      )
                    : const Icon(Icons.notifications_outlined),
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
              selectedIndex: navSelectedIndex,
              onDestinationSelected: (index) {
                final action = navActions[index];
                if (action == 'orders') {
                  context.push(AppRoutes.orders);
                  return;
                }
                _selectBranch(action as int);
              },
              destinations: navDests,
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

