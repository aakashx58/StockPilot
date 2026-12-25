import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../data/models/order_receipt.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../cart/bloc/cart_bloc.dart';
import '../../cart/view/widgets/order_success_dialog.dart';
import '../../products/bloc/products_bloc.dart';
import '../../users/bloc/users_bloc.dart';

/// Provides the blocs and global side effects shared by every signed-in
/// screen (dashboard tabs, profile, cart, product detail and forms). Mounted
/// by the session `ShellRoute`, so the blocs are created on login and closed
/// on logout.
class SessionScope extends StatelessWidget {
  const SessionScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final session = context.select<AuthBloc, ({String? userId, bool canShop})>(
      (bloc) => switch (bloc.state) {
        // RBAC: the cart/checkout belong to shopper (role `user`) accounts.
        // Admins manage the catalogue and users instead.
        Authenticated(:final user) => (
          userId: user.id,
          canShop: !user.isAdmin,
        ),
        _ => (userId: null, canShop: false),
      },
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<UsersBloc>(
          create: (_) => getIt<UsersBloc>()..add(const UsersRequested()),
        ),
        BlocProvider<ProductsBloc>(
          create: (_) => getIt<ProductsBloc>()..add(const ProductsStarted()),
        ),
        BlocProvider<CartBloc>(
          create: (_) => getIt<CartBloc>()
            ..add(
              CartStarted(session.userId ?? '', canShop: session.canShop),
            ),
        ),
      ],
      child: _SessionListeners(child: child),
    );
  }
}

/// App-wide listeners for session blocs. Keeping these above the tab shell
/// means checkout receipts and mutations still show feedback on full-screen
/// routes such as `/cart` or product detail.
class _SessionListeners extends StatelessWidget {
  const _SessionListeners({required this.child});

  final Widget child;

  Future<void> _handleOrderPlaced(
    BuildContext context,
    OrderReceipt receipt,
  ) async {
    final notifications = context.read<NotificationService>();
    // Ask for OS notification permission at the moment of a successful
    // checkout (Android 13+ POST_NOTIFICATIONS / iOS authorization).
    final granted = await notifications.requestPermission();
    if (granted) {
      await notifications.showOrderConfirmed(receipt);
    }
    if (!context.mounted) return;
    await showOrderSuccessDialog(
      context,
      receipt: receipt,
      notificationsEnabled: granted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProductsBloc, ProductsState>(
          listenWhen: (p, c) => p.message != c.message && c.message != null,
          listener: (context, state) =>
              showAppSnackBar(context, state.message!),
        ),
        BlocListener<UsersBloc, UsersState>(
          listenWhen: (p, c) => p.message != c.message && c.message != null,
          listener: (context, state) =>
              showAppSnackBar(context, state.message!),
        ),
        BlocListener<CartBloc, CartState>(
          listenWhen: (p, c) => p.message != c.message && c.message != null,
          listener: (context, state) =>
              showAppSnackBar(context, state.message!),
        ),
        // Checkout finished: request notification permission, send the local
        // order notification and show the receipt dialog anywhere in the app.
        BlocListener<CartBloc, CartState>(
          listenWhen: (p, c) =>
              c.lastOrder != null && p.lastOrder?.id != c.lastOrder!.id,
          listener: (context, state) =>
              _handleOrderPlaced(context, state.lastOrder!),
        ),
        // The admin may have edited their own name/email.
        BlocListener<UsersBloc, UsersState>(
          listenWhen: (p, c) => p.users != c.users,
          listener: (context, _) =>
              context.read<AuthBloc>().add(const AuthUserRefreshed()),
        ),
      ],
      child: child,
    );
  }
}
