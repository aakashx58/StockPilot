import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// One category entry shown in the Home category carousel.
typedef HomeCategoryEntry = ({String slug, String name});

/// Horizontal, logo-palette category tiles. Tapping one filters the Products
/// tab to that category.
class HomeCategoryRail extends StatelessWidget {
  const HomeCategoryRail({
    super.key,
    required this.categories,
    required this.padding,
    required this.onSelected,
  });

  final List<HomeCategoryEntry> categories;

  /// Outer page gutter so the rail scrolls edge-to-edge.
  final double padding;
  final ValueChanged<String> onSelected;

  static const _icons = <String, IconData>{
    'smartphones': Icons.smartphone_rounded,
    'laptops': Icons.laptop_mac_rounded,
    'fragrances': Icons.local_florist_rounded,
    'skincare': Icons.spa_rounded,
    'groceries': Icons.local_grocery_store_rounded,
    'home-decoration': Icons.chair_alt_rounded,
    'furniture': Icons.weekend_rounded,
    'tops': Icons.checkroom_rounded,
    'womens-dresses': Icons.dry_cleaning_rounded,
    'womens-shoes': Icons.ice_skating_rounded,
    'mens-shirts': Icons.style_rounded,
    'mens-shoes': Icons.hiking_rounded,
    'mens-watches': Icons.watch_rounded,
    'womens-watches': Icons.watch_later_rounded,
    'womens-bags': Icons.shopping_bag_rounded,
    'womens-jewellery': Icons.diamond_rounded,
    'sunglasses': Icons.sunny_snowing,
    'automotive': Icons.directions_car_filled_rounded,
    'motorcycle': Icons.two_wheeler_rounded,
    'lighting': Icons.lightbulb_rounded,
    'tablets': Icons.tablet_mac_rounded,
    'mobile-accessories': Icons.headphones_rounded,
    'vehicle': Icons.directions_car_filled_rounded,
    'kitchen-accessories': Icons.kitchen_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;

    return SizedBox(
      height: 116.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: padding),
        itemCount: categories.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final category = categories[index];
          final rawAccent =
              AppColors.accentPalette[index % AppColors.accentPalette.length];
          // Bright accents are decorative; deepen slightly on light surfaces
          // so the glyph keeps comfortable contrast.
          final accent = isLight
              ? Color.lerp(rawAccent, AppColors.logoBlue, 0.22)!
              : rawAccent;

          return SizedBox(
            width: 94.w,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(category.slug),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: AppColors
                              .accentSoftPalette[index %
                                  AppColors.accentSoftPalette.length],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _icons[category.slug] ?? Icons.category_rounded,
                          color: accent,
                          size: 21.r,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
