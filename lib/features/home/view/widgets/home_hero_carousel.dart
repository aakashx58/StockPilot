import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../data/models/product.dart';

/// Auto-playing featured deal carousel at the top of Home.
///
/// Shows up to 4 deals; advances every 4 seconds when there is more than one
/// slide. Uses the logo gradient palette in both light and dark themes.
class HomeHeroCarousel extends StatefulWidget {
  const HomeHeroCarousel({
    super.key,
    required this.deals,
    required this.onOpenProduct,
  });

  final List<Product> deals;
  final ValueChanged<Product> onOpenProduct;

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant HomeHeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds = oldWidget.deals.map((p) => p.id).join(',');
    final newIds = widget.deals.map((p) => p.id).join(',');
    if (oldIds == newIds) return;
    _page = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      if (widget.deals.length > _page) {
        _controller.jumpToPage(_page);
      }
    });
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (widget.deals.length < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients || widget.deals.isEmpty) return;
      final next = (_page + 1) % widget.deals.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  List<Color> _gradientFor(int index, AppColors colors) => switch (index % 3) {
    1 => colors.brandAccentGradient,
    2 => const [AppColors.logoNavy, AppColors.logoBright],
    _ => colors.brandGradient,
  };

  @override
  Widget build(BuildContext context) {
    if (widget.deals.isEmpty) return const SizedBox.shrink();
    final colors = AppColors.of(context);
    final count = widget.deals.length;

    return Column(
      children: [
        SizedBox(
          height: 208.h,
          child: PageView.builder(
            controller: _controller,
            itemCount: count,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) {
              final product = widget.deals[index];
              final gradient = _gradientFor(index, colors);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.w),
                child: _HeroDealCard(
                  product: product,
                  gradient: gradient,
                  onTap: () => widget.onOpenProduct(product),
                ),
              );
            },
          ),
        ),
        if (count > 1) ...[
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(count, (index) {
              final active = index == _page;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: active ? 22.w : 7.w,
                height: 7.r,
                decoration: BoxDecoration(
                  color: active ? colors.brandPrimary : colors.borderStrong,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _HeroDealCard extends StatelessWidget {
  const _HeroDealCard({
    required this.product,
    required this.gradient,
    required this.onTap,
  });

  final Product product;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final label = product.hasDiscount
        ? '-${product.discountPercentage.round()}% OFF TODAY'
        : 'CURATED TOP PICK';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 22.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -36.w,
            top: -46.h,
            child: IgnorePointer(
              child: Container(
                width: 158.w,
                height: 158.w,
                decoration: const BoxDecoration(
                  color: AppColors.onBrandFaint,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            right: 54.w,
            bottom: -64.h,
            child: IgnorePointer(
              child: Container(
                width: 140.w,
                height: 140.w,
                decoration: const BoxDecoration(
                  color: AppColors.onBrandFaint,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.onBrandTintStrong,
                          borderRadius: BorderRadius.circular(999.r),
                          border: Border.all(
                            color: AppColors.onBrandBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              product.hasDiscount
                                  ? Icons.local_offer_rounded
                                  : Icons.auto_awesome_rounded,
                              color: colors.onBrand,
                              size: 12.r,
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.onBrand,
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onBrand,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 2.h,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            Formatters.price(product.price),
                            style: TextStyle(
                              color: colors.onBrand,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (product.hasDiscount)
                            Text(
                              Formatters.price(product.originalPrice),
                              style: TextStyle(
                                color: colors.onBrandMuted,
                                fontSize: 11.5.sp,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: colors.onBrandMuted,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      FilledButton(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.onBrand,
                          foregroundColor: AppColors.logoNavy,
                          minimumSize: Size(0, 34.h),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Shop deal'),
                            SizedBox(width: 4.w),
                            Icon(Icons.arrow_forward_rounded, size: 14.r),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  width: 108.w,
                  height: 108.w,
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: colors.onBrand,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.logoNavySoft,
                        blurRadius: 16.r,
                        offset: Offset(0, 6.h),
                      ),
                    ],
                  ),
                  child: ProductImage(
                    url: product.thumbnail,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
