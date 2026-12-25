import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  }) : _stock = null;

  /// Colour-coded stock badge: out of stock / low stock / in stock.
  ///
  /// Status colours are resolved from [AppColors] in [build].
  factory StatusBadge.stock(int stock) => StatusBadge._stock(stock);

  const StatusBadge._stock(int stock)
    : _stock = stock,
      label = '',
      color = AppColors.transparent,
      icon = null;

  final String label;
  final Color color;
  final IconData? icon;
  final int? _stock;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final stock = _stock;
    final String resolvedLabel;
    final Color resolvedColor;
    final IconData? resolvedIcon;

    if (stock == null) {
      resolvedLabel = label;
      resolvedColor = color;
      resolvedIcon = icon;
    } else if (stock <= 0) {
      resolvedLabel = 'Out of stock';
      resolvedColor = colors.stockOut;
      resolvedIcon = Icons.remove_shopping_cart_outlined;
    } else if (stock < 10) {
      resolvedLabel = 'Low stock · $stock';
      resolvedColor = colors.stockLow;
      resolvedIcon = Icons.warning_amber_rounded;
    } else {
      resolvedLabel = 'In stock · $stock';
      resolvedColor = colors.stockIn;
      resolvedIcon = Icons.inventory_2_outlined;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: colors.softTintFor(resolvedColor),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (resolvedIcon != null) ...[
            Icon(resolvedIcon, size: 13.r, color: resolvedColor),
            SizedBox(width: 4.w),
          ],
          // Ellipsize rather than overflow in tight spots (list tiles,
          // narrow phones, large system text).
          Flexible(
            child: Text(
              resolvedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: resolvedColor,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
