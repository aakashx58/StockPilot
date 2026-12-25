import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/enums/cart_status.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/order_receipt_card.dart';
import '../../cart/bloc/cart_bloc.dart';

/// Shopper order history: saved receipts from past checkouts. Opened from the
/// bottom navigation (user role only). Admins cannot shop, so they never see
/// this page (RBAC guard sends them back to Home).
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Your orders'),
        leading: context.canPop()
            ? BackButton(onPressed: () => context.pop())
            : IconButton(
                tooltip: 'Home',
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home_outlined),
              ),
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.status == CartStatus.initial ||
              state.status == CartStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!state.canShop) {
            return EmptyState(
              icon: Icons.lock_outline_rounded,
              title: 'Shopping is for user accounts',
              subtitle:
                  'Admin accounts manage the catalogue and users instead.',
              action: FilledButton.icon(
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Back to Home'),
              ),
            );
          }

          if (state.orders.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppLayout.gutter,
                24.h,
                AppLayout.gutter,
                32.h + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  subtitle:
                      'Place an order from the cart and your receipts will '
                      'appear here.',
                  action: FilledButton.icon(
                    onPressed: () => context.go(AppRoutes.cart),
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Go to Cart'),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppLayout.gutter,
              12.h,
              AppLayout.gutter,
              32.h + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              AppSectionHeader(
                title: 'Your orders',
                subtitle:
                    '${state.orders.length} saved '
                    '${state.orders.length == 1 ? 'receipt' : 'receipts'}',
              ),
              SizedBox(height: 10.h),
              for (final order in state.orders)
                Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: OrderReceiptCard(receipt: order),
                ),
            ],
          );
        },
      ),
    );
  }
}
