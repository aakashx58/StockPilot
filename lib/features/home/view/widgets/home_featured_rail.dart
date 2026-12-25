import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../data/models/product.dart';

/// Horizontal rail of featured product cards with quick add-to-cart.
class HomeFeaturedRail extends StatelessWidget {
  const HomeFeaturedRail({
    super.key,
    required this.products,
    required this.padding,
    required this.onOpenProduct,
    required this.onAddToCart,
  });

  final List<Product> products;
  final double padding;
  final ValueChanged<Product> onOpenProduct;
  final ValueChanged<Product>? onAddToCart;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 232.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: padding),
        itemCount: products.length,
        separatorBuilder: (_, _) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final product = products[index];
          return _FeaturedProductCard(
            product: product,
            onTap: () => onOpenProduct(product),
            onAdd: onAddToCart == null ? null : () => onAddToCart!(product),
          );
        },
      ),
    );
  }
}

class _FeaturedProductCard extends StatelessWidget {
  const _FeaturedProductCard({
    required this.product,
    required this.onTap,
    this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final outOfStock = product.stock <= 0;

    return SizedBox(
      width: 164.w,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 108.h,
                    color: colors.surfaceMutedSubtle,
                    padding: EdgeInsets.all(8.r),
                    child: ProductImage(
                      url: product.thumbnail,
                      fit: BoxFit.contain,
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.error,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          '-${product.discountPercentage.round()}%',
                          style: TextStyle(
                            color: scheme.onError,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (outOfStock)
                    Positioned(
                      bottom: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.imageScrim,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'Sold out',
                          style: TextStyle(
                            color: colors.onBrand,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(10.w, 8.h, 8.w, 9.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        [
                          if (product.brand?.isNotEmpty ?? false)
                            product.brand!,
                          product.categoryLabel,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.sp,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (product.hasDiscount)
                                  Text(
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
                                Text(
                                  Formatters.price(product.price),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: scheme.primary,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 14.r,
                                color: colors.rating,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                product.rating.toStringAsFixed(1),
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                          if (onAdd != null) ...[
                            SizedBox(width: 4.w),
                            IconButton(
                              tooltip: outOfStock
                                  ? 'Out of stock'
                                  : 'Add ${product.title} to cart',
                              onPressed: outOfStock ? null : onAdd,
                              icon: Icon(Icons.add_rounded, size: 18.r),
                              style: IconButton.styleFrom(
                                backgroundColor: scheme.primary,
                                foregroundColor: scheme.onPrimary,
                                disabledBackgroundColor: colors.border,
                                disabledForegroundColor: colors.textDisabled,
                                minimumSize: Size(32.w, 32.h),
                                maximumSize: Size(32.w, 32.h),
                                padding: EdgeInsets.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
