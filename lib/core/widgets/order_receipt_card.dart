import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order_receipt.dart';

/// Read-only order receipt card shown on the Profile page (and formerly on
/// the Cart page). Non-interactive: shoppers can view past receipts here.
class OrderReceiptCard extends StatelessWidget {
  const OrderReceiptCard({super.key, required this.receipt});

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
