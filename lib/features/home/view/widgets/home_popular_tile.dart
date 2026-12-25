import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../data/models/product.dart';

/// "Popular right now" row with quick add-to-cart.
class HomePopularTile extends StatelessWidget {
  const HomePopularTile({
    super.key,
    required this.product,
    this.rank,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final int? rank;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final outOfStock = product.stock <= 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 10.h, 6.w, 10.h),
          child: Row(
            children: [
              if (rank != null) ...[
                SizedBox(
                  width: 22.w,
                  child: Text(
                    '$rank',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: rank! <= 3 ? scheme.primary : scheme.onSurfaceVariant,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
              ],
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 13.r,
                          color: colors.rating,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            ' · ${product.categoryLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10.5.sp,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5.h),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            Formatters.price(product.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.primary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              Formatters.price(product.originalPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 10.sp,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (onAdd != null) ...[
                SizedBox(width: 4.w),
                IconButton(
                  tooltip: outOfStock
                      ? 'Out of stock'
                      : 'Add ${product.title} to cart',
                  onPressed: outOfStock ? null : onAdd,
                  icon: Icon(Icons.add_shopping_cart_rounded, size: 18.r),
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    disabledBackgroundColor: colors.surfaceMuted,
                    disabledForegroundColor: colors.textDisabled,
                    minimumSize: Size(36.w, 36.h),
                    maximumSize: Size(36.w, 36.h),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
