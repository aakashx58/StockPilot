import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:stockpilot/core/enums/cart_status.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/product_image.dart';
import '../../../data/models/cart_item.dart';
import '../../../data/models/order_receipt.dart';
import '../bloc/cart_bloc.dart';

/// Shopper cart: stock-capped quantities, persisted order receipts and
/// simulated checkout. Opened from Profile (not a bottom-nav tab, and
/// blocked for admin accounts by RBAC). The success dialog + notification are
/// triggered globally by `SessionScope` when [CartBloc] emits a new
/// `lastOrder`.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        leading: context.canPop()
            ? BackButton(onPressed: () => context.pop())
            : IconButton(
                tooltip: 'Home',
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home_outlined),
              ),
      ),
      body: AppPageFrame(
        child: BlocBuilder<CartBloc, CartState>(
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

            final bloc = context.read<CartBloc>();
            final bottomInset = 32.h + MediaQuery.paddingOf(context).bottom;
            final horizontal = AppLayout.gutter;

          if (state.items.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontal,
                24.h,
                horizontal,
                bottomInset,
              ),
              children: [
                EmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Your cart is empty',
                  subtitle:
                      'Explore the catalogue and add something you love.',
                  action: FilledButton.icon(
                    onPressed: () => context.go(AppRoutes.products),
                    icon: const Icon(Icons.storefront_outlined),
                    label: const Text('Browse products'),
                  ),
                ),
                if (state.orders.isNotEmpty) ...[
                  SizedBox(height: 18.h),
                  AppSectionHeader(
                    title: 'Recent orders',
                    subtitle:
                        '${state.orders.length} saved '
                        '${state.orders.length == 1 ? 'receipt' : 'receipts'}',
                  ),
                  SizedBox(height: 10.h),
                  for (final order in state.orders)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _OrderReceiptCard(receipt: order),
                    ),
                ],
              ],
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              12.h,
              horizontal,
              bottomInset,
            ),
            children: [
              AppSectionHeader(
                title: 'Your cart',
                subtitle:
                    '${state.itemCount} '
                    '${state.itemCount == 1 ? 'item' : 'items'} ready to order',
                actionLabel: state.isCheckingOut ? null : 'Clear',
                onAction: () => bloc.add(const CartCleared()),
              ),
              SizedBox(height: 12.h),
              if (state.hasOutOfStockItem) ...[
                _OutOfStockNotice(
                  onRemove: state.isCheckingOut
                      ? null
                      : () {
                          for (final item in state.items) {
                            if (item.product.stock <= 0) {
                              bloc.add(CartItemRemoved(item.product.id));
                            }
                          }
                        },
                ),
                SizedBox(height: 10.h),
              ],
              for (final item in state.items)
                Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _CartItemCard(
                    item: item,
                    enabled: !state.isCheckingOut,
                    onRemove: () =>
                        bloc.add(CartItemRemoved(item.product.id)),
                    onQuantityChanged: (quantity) => bloc.add(
                      CartItemQuantityChanged(item.product.id, quantity),
                    ),
                  ),
                ),
              SizedBox(height: 6.h),
              _OrderSummaryCard(
                itemCount: state.itemCount,
                subtotal: state.subtotal,
                isCheckingOut: state.isCheckingOut,
                onCheckout: () =>
                    bloc.add(const CartCheckoutRequested()),
              ),
              if (state.orders.isNotEmpty) ...[
                SizedBox(height: 26.h),
                AppSectionHeader(
                  title: 'Recent orders',
                  subtitle:
                      '${state.orders.length} saved '
                      '${state.orders.length == 1 ? 'receipt' : 'receipts'}',
                ),
                SizedBox(height: 10.h),
                for (final order in state.orders)
                  Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: _OrderReceiptCard(receipt: order),
                  ),
              ],
            ],
          );
          },
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.enabled,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  final CartItem item;
  final bool enabled;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final product = item.product;
    final outOfStock = product.stock <= 0;
    final atMaxStock = item.quantity >= product.stock;

    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 6.w, 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 64.w,
                height: 64.w,
                color: colors.surfaceMutedSubtle,
                padding: EdgeInsets.all(4.r),
                child: ProductImage(
                  url: product.thumbnail,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    [
                      if (product.brand?.isNotEmpty ?? false) product.brand!,
                      product.categoryLabel,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10.5.sp,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    Formatters.price(product.price),
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (outOfStock) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Out of stock — remove to checkout',
                      style: TextStyle(
                        color: scheme.error,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else if (atMaxStock) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Max stock: ${product.stock}',
                      style: TextStyle(
                        color: colors.stockLow,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 4.w),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Remove ${product.title}',
                  onPressed: enabled ? onRemove : null,
                  icon: Icon(Icons.delete_outline_rounded, size: 18.r),
                  style: IconButton.styleFrom(
                    foregroundColor: scheme.error,
                    minimumSize: Size(32.w, 30.h),
                    maximumSize: Size(32.w, 30.h),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _QtyButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Decrease quantity',
                      onPressed: enabled && item.quantity > 1
                          ? () => onQuantityChanged(item.quantity - 1)
                          : null,
                    ),
                    SizedBox(
                      width: 24.w,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Increase quantity',
                      onPressed: enabled && !outOfStock && !atMaxStock
                          ? () => onQuantityChanged(item.quantity + 1)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 14.r),
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceMuted,
        foregroundColor: scheme.onSurface,
        disabledBackgroundColor: colors.surfaceMutedSubtle,
        disabledForegroundColor: colors.textDisabled,
        minimumSize: Size(26.w, 26.h),
        maximumSize: Size(26.w, 26.h),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _OutOfStockNotice extends StatelessWidget {
  const _OutOfStockNotice({required this.onRemove});

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18.r,
            color: scheme.onErrorContainer,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Some items are out of stock. Remove them to check out.',
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onRemove != null)
            TextButton(
              onPressed: onRemove,
              style: TextButton.styleFrom(
                foregroundColor: scheme.onErrorContainer,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                minimumSize: Size(0, 32.h),
              ),
              child: const Text('Remove'),
            ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.itemCount,
    required this.subtotal,
    required this.isCheckingOut,
    required this.onCheckout,
  });

  final int itemCount;
  final double subtotal;
  final bool isCheckingOut;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Order summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 12.h),
            _SummaryRow(
              label: 'Subtotal ($itemCount ${itemCount == 1 ? 'item' : 'items'})',
              value: Formatters.price(subtotal),
            ),
            SizedBox(height: 8.h),
            _SummaryRow(
              label: 'Shipping',
              value: 'Free',
              valueColor: colors.success,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Divider(height: 1, color: colors.divider),
            ),
            _SummaryRow(
              label: 'Total',
              value: Formatters.price(subtotal),
              emphasize: true,
            ),
            SizedBox(height: 16.h),
            SizedBox(
              height: 50.h,
              child: FilledButton.icon(
                onPressed: isCheckingOut ? null : onCheckout,
                icon: isCheckingOut
                    ? SizedBox.square(
                        dimension: 18.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: scheme.onPrimary,
                        ),
                      )
                    : Icon(
                        Icons.shopping_cart_checkout_rounded,
                        size: 19.r,
                      ),
                label: Text(
                  isCheckingOut
                      ? 'Placing order…'
                      : 'Checkout · ${Formatters.price(subtotal)}',
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 12.r,
                  color: scheme.onSurfaceVariant,
                ),
                SizedBox(width: 4.w),
                Flexible(
                  child: Text(
                    'Simulated checkout — no real payment is taken.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelStyle = emphasize
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)
        : theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final valueStyle = emphasize
        ? theme.textTheme.titleMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w900,
          )
        : theme.textTheme.bodyMedium?.copyWith(
            color: valueColor ?? scheme.onSurface,
            fontWeight: FontWeight.w700,
          );
    return Row(
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        SizedBox(width: 8.w),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _OrderReceiptCard extends StatelessWidget {
  const _OrderReceiptCard({required this.receipt});

  final OrderReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
        childrenPadding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
        leading: Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(
            color: colors.successSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: colors.success,
            size: 20.r,
          ),
        ),
        title: Text(
          'Order #${receipt.shortId}',
          style: TextStyle(
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          '${Formatters.date(receipt.placedAt)} · ${receipt.itemCount} '
          '${receipt.itemCount == 1 ? 'item' : 'items'}',
          style: TextStyle(
            fontSize: 11.sp,
            color: scheme.onSurfaceVariant,
          ),
        ),
        trailing: Text(
          receipt.formattedTotal,
          style: TextStyle(
            color: scheme.primary,
            fontSize: 14.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
        children: [
          Divider(height: 1, color: colors.divider),
          SizedBox(height: 10.h),
          for (final line in receipt.lines)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${line.quantity}× ${line.title}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    Formatters.price(line.lineTotal),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 8.h, color: colors.divider),
          Row(
            children: [
              Text(
                'Total paid',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                receipt.formattedTotal,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
