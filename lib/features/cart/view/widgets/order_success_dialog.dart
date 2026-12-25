import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/order_receipt.dart';

/// Success dialog shown when a simulated checkout completes.
Future<void> showOrderSuccessDialog(
  BuildContext context, {
  required OrderReceipt receipt,
  required bool notificationsEnabled,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => _OrderSuccessDialog(
      receipt: receipt,
      notificationsEnabled: notificationsEnabled,
    ),
  );
}

class _OrderSuccessDialog extends StatelessWidget {
  const _OrderSuccessDialog({
    required this.receipt,
    required this.notificationsEnabled,
  });

  final OrderReceipt receipt;
  final bool notificationsEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final previewLines = receipt.lines.take(4).toList();
    final hiddenLines = receipt.lines.length - previewLines.length;

    return AlertDialog(
      icon: Container(
        width: 64.w,
        height: 64.w,
        decoration: BoxDecoration(
          color: colors.successSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          color: colors.success,
          size: 36.r,
        ),
      ),
      title: const Text('Order confirmed!'),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Your order has been placed successfully.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Order',
                      value: '#${receipt.shortId}',
                    ),
                    SizedBox(height: 6.h),
                    _InfoRow(
                      label: 'Placed',
                      value: Formatters.date(receipt.placedAt),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: Divider(height: 1, color: colors.divider),
                    ),
                    for (final line in previewLines)
                      Padding(
                        padding: EdgeInsets.only(bottom: 7.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${line.quantity}× ${line.title}',
                                maxLines: 1,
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
                    if (hiddenLines > 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '+$hiddenLines more item${hiddenLines == 1 ? '' : 's'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    Divider(height: 16.h, color: colors.divider),
                    Row(
                      children: [
                        Text(
                          'Total paid',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          receipt.formattedTotal,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (notificationsEnabled) ...[
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_active_rounded,
                      size: 16.r,
                      color: colors.success,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        'Order notification sent',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: Size(96.w, 44.h)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
