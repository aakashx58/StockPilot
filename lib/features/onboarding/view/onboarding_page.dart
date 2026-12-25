import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../data/repositories/onboarding_repository.dart';

/// Four-slide first-launch onboarding shown before Login until completed.
///
/// Uses the deep brand gradient in both themes so it always renders white
/// typography over the navy -> blue logo palette.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.from});

  /// Safe return path preserved from the router guard (`/login?from=...`).
  final String? from;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;
  bool _finishing = false;

  static const _slides = [
    _SlideData(
      eyebrow: 'DISCOVER',
      title: 'Find your next favorite',
      subtitle:
          'Browse a curated catalogue of electronics, style and everyday '
          'essentials — all in one polished storefront.',
    ),
    _SlideData(
      eyebrow: 'CART & CHECKOUT',
      title: 'Fill your cart in a tap',
      subtitle:
          'Add products instantly, adjust quantities and watch your order '
          'total update in real time.',
    ),
    _SlideData(
      eyebrow: 'FAST ORDERS',
      title: 'Checkout without the wait',
      subtitle:
          'Place an order in seconds and keep every receipt safely on your '
          'device for later.',
    ),
    _SlideData(
      eyebrow: 'STAY UPDATED',
      title: 'Stay in the loop',
      subtitle:
          'Get instant order confirmations with local notifications on '
          'Android and iOS, in light or dark mode.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    _finish();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await context.read<OnboardingRepository>().complete();
    if (!mounted) return;
    context.go(AppRoutes.loginWithFrom(widget.from));
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final gradient = colors.brandGradient;
    final isLast = _page == _slides.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AppScaffold(
        backgroundColor: gradient.first,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -90,
                right: -70,
                child: _Glow(
                  size: 260,
                  color: colors.secondaryGlow,
                ),
              ),
              const Positioned(
                bottom: 120,
                left: -110,
                child: const _Glow(
                  size: 240,
                  color: AppColors.logoAzureGlow,
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 6.h, 10.w, 0),
                      child: Row(
                        children: [
                          const _MiniBrand(),
                          const Spacer(),
                          TextButton(
                            onPressed: _finishing ? null : _finish,
                            style: TextButton.styleFrom(
                              foregroundColor: colors.onBrandMuted,
                            ),
                            child: const Text('Skip'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: _slides.length,
                        onPageChanged: (page) => setState(() => _page = page),
                        itemBuilder: (_, index) => _OnboardingSlide(
                          data: _slides[index],
                          artworkIndex: index,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.w, 4.h, 24.w, 16.h),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 560.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(_slides.length, (i) {
                                  final active = i == _page;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                                    width: active ? 24.w : 8.w,
                                    height: 8.r,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? colors.onBrand
                                          : AppColors.onBrandMutedFill,
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                  );
                                }),
                              ),
                              SizedBox(height: 18.h),
                              SizedBox(
                                width: double.infinity,
                                height: 52.h,
                                child: FilledButton(
                                  onPressed: _finishing ? null : _next,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colors.onBrand,
                                    foregroundColor: AppColors.logoNavy,
                                    disabledBackgroundColor:
                                        AppColors.onBrandDisabled,
                                    disabledForegroundColor: AppColors.logoNavy,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    textStyle: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  child: _finishing
                                      ? SizedBox.square(
                                          dimension: 20.r,
                                          child:
                                              const CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: AppColors.logoNavy,
                                          ),
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              isLast ? 'Get started' : 'Next',
                                            ),
                                            SizedBox(width: 8.w),
                                            Icon(
                                              isLast
                                                  ? Icons.check_circle_rounded
                                                  : Icons.arrow_forward_rounded,
                                              size: 20.r,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _MiniBrand extends StatelessWidget {
  const _MiniBrand();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 34.r,
          height: 34.r,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 8.w),
        Text(
          'StockPilot',
          style: TextStyle(
            color: colors.onBrand,
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.data,
    required this.artworkIndex,
  });

  final _SlideData data;
  final int artworkIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 6.h, 24.w, 4.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 760.w),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compactLandscape =
                  constraints.maxHeight < 330 && constraints.maxWidth > 520;
              if (compactLandscape) {
                return Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _SlideArtwork(index: artworkIndex),
                        ),
                      ),
                    ),
                    SizedBox(width: 28.w),
                    Expanded(
                      child: _FittedSlideCopy(
                        data: data,
                        textAlign: TextAlign.left,
                        compact: true,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _SlideArtwork(index: artworkIndex),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  ConstrainedBox(
                    // Cap copy height so it scales down instead of overflowing
                    // on short screens or with large system text scaling.
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.6,
                    ),
                    child: _FittedSlideCopy(
                      data: data,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Scales the slide copy down when the available box is too short, keeping
/// text wrapped at the available width so compact landscape never overflows.
class _FittedSlideCopy extends StatelessWidget {
  const _FittedSlideCopy({
    required this.data,
    required this.textAlign,
    this.compact = false,
  });

  final _SlideData data;
  final TextAlign textAlign;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: textAlign == TextAlign.left
              ? Alignment.centerLeft
              : Alignment.topCenter,
          child: SizedBox(
            width: width,
            child: _SlideCopy(
              data: data,
              textAlign: textAlign,
              compact: compact,
            ),
          ),
        );
      },
    );
  }
}

class _SlideCopy extends StatelessWidget {
  const _SlideCopy({
    required this.data,
    required this.textAlign,
    this.compact = false,
  });

  final _SlideData data;
  final TextAlign textAlign;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final align = textAlign == TextAlign.left
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: AppColors.onBrandTint,
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(
              color: AppColors.onBrandBorder,
            ),
          ),
          child: Text(
            data.eyebrow,
            style: TextStyle(
              color: colors.onBrand,
              fontSize: 10.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          data.title,
          textAlign: textAlign,
          style: TextStyle(
            color: colors.onBrand,
            fontSize: (compact ? 23 : 26).sp,
            fontWeight: FontWeight.w800,
            height: 1.12,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          data.subtitle,
          textAlign: textAlign,
          style: TextStyle(
            color: colors.onBrandMuted,
            fontSize: 14.sp,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

/// Fixed-size illustration scaled down by [FittedBox] so it never overflows.
class _SlideArtwork extends StatelessWidget {
  const _SlideArtwork({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    // The illustration is decorative and fixed-layout; keep its labels from
    // reflowing under large system text scaling. The real slide copy below
    // still scales and wraps responsively.
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: 300,
        height: 260,
        child: switch (index) {
          0 => const _DiscoverArtwork(),
          1 => const _CartArtwork(),
          2 => const _CheckoutArtwork(),
          _ => const _NotificationsArtwork(),
        },
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(14),
    this.radius = 22,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.onBrandTint,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.onBrandBorder),
      ),
      child: child,
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(14),
    this.radius = 22,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.onBrand,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.logoNavyShadow,
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({
    required this.icon,
    this.size = 56,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? AppColors.onBrandTintStrong,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.onBrandBorder),
      ),
      child: Icon(icon, color: foreground ?? colors.onBrand, size: size * 0.48),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.width, this.height = 7});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.logoBlueSoft,
        borderRadius: BorderRadius.circular(height),
      ),
    );
  }
}

class _DiscoverArtwork extends StatelessWidget {
  const _DiscoverArtwork();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 4,
          top: 10,
          child: _WhiteCard(
            width: 62,
            height: 62,
            padding: const EdgeInsets.all(8),
            radius: 20,
            child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
          ),
        ),
        Positioned(
          right: 2,
          top: 18,
          child: _CircleIcon(
            icon: Icons.star_rounded,
            background: colors.onBrand,
            foreground: colors.rating,
            size: 52,
          ),
        ),
        Positioned(
          left: 14,
          top: 82,
          child: _GlassCard(
            width: 250,
            height: 96,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: colors.onBrand,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: AppColors.logoBright,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Search products…',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.logoBlueMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    _MiniChip(label: 'Deals', color: colors.brandSecondary),
                    const SizedBox(width: 6),
                    _MiniChip(label: 'Tech', color: colors.brandPrimary),
                    const SizedBox(width: 6),
                    _MiniChip(label: 'Home', color: colors.brandTertiary),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 10,
          bottom: 14,
          child: _WhiteCard(
            width: 118,
            height: 86,
            padding: const EdgeInsets.all(11),
            radius: 20,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.headphones_rounded,
                    color: AppColors.logoBright,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Line(width: 44, height: 6),
                      const SizedBox(height: 6),
                      const _Line(width: 32, height: 6),
                      const SizedBox(height: 7),
                      Text(
                        '\$129',
                        style: TextStyle(
                          color: colors.brandTertiary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 4,
          bottom: 26,
          child: _GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            radius: 14,
            child: Row(
              children: [
                Icon(Icons.trending_up_rounded, color: colors.onBrand, size: 16),
                const SizedBox(width: 6),
                Text(
                  'New arrivals',
                  style: TextStyle(
                    color: colors.onBrand,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.of(context).softTintFor(color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CartArtwork extends StatelessWidget {
  const _CartArtwork();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 18,
          top: 24,
          child: _WhiteCard(
            width: 224,
            height: 196,
            padding: const EdgeInsets.all(16),
            radius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Your cart',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.brandTertiary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '3 items',
                        style: TextStyle(
                          color: colors.brandPrimary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _CartRow(
                  icon: Icons.watch_rounded,
                  accent: colors.brandPrimary,
                  titleWidth: 76,
                  price: '\$199',
                ),
                const SizedBox(height: 10),
                _CartRow(
                  icon: Icons.headphones_rounded,
                  accent: colors.brandSecondary,
                  titleWidth: 64,
                  price: '\$49',
                ),
                const Spacer(),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            color: colors.tertiaryMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '\$248.00',
                          style: TextStyle(
                            color: colors.brandTertiary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: colors.brandAccentGradient),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: colors.onBrand,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _CircleIcon(
                icon: Icons.shopping_cart_checkout_rounded,
                size: 62,
                background: colors.brandPrimary,
                foreground: colors.onBrand,
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.onBrand,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.logoNavyShadow,
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Text(
                    '3',
                    style: TextStyle(
                      color: colors.brandPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 6,
          bottom: 10,
          child: _GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            radius: 15,
            child: Row(
              children: [
                Icon(Icons.local_shipping_rounded, color: colors.onBrand, size: 17),
                const SizedBox(width: 7),
                Text(
                  'Free shipping',
                  style: TextStyle(
                    color: colors.onBrand,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({
    required this.icon,
    required this.accent,
    required this.titleWidth,
    required this.price,
  });

  final IconData icon;
  final Color accent;
  final double titleWidth;
  final String price;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.softTintFor(accent),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Line(width: titleWidth, height: 6),
            const SizedBox(height: 6),
            const _Line(width: 30, height: 6),
          ],
        ),
        const Spacer(),
        Text(
          price,
          style: TextStyle(
            color: colors.brandTertiary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CheckoutArtwork extends StatelessWidget {
  const _CheckoutArtwork();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 38,
          top: 14,
          child: _WhiteCard(
            width: 224,
            height: 208,
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            radius: 24,
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.successSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    color: colors.success,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Order confirmed',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: colors.brandTertiary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Receipt #SP-4821',
                  style: TextStyle(
                    color: colors.tertiaryMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const _ReceiptRow(label: '2 items', value: '\$248.00'),
                const SizedBox(height: 4),
                const _ReceiptRow(label: 'Shipping', value: 'Free'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: _Line(width: 192, height: 1),
                ),
                Row(
                  children: [
                    Text(
                      'Paid',
                      style: TextStyle(
                        color: colors.tertiaryMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$248.00',
                      style: TextStyle(
                        color: colors.brandPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 6,
          top: 12,
          child: _CircleIcon(
            icon: Icons.bolt_rounded,
            size: 54,
            background: colors.brandSecondary,
            foreground: colors.onBrand,
          ),
        ),
        Positioned(
          left: 2,
          bottom: 14,
          child: _GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            radius: 15,
            child: Row(
              children: [
                Icon(Icons.verified_rounded, color: colors.onBrand, size: 17),
                const SizedBox(width: 7),
                Text(
                  'Saved on device',
                  style: TextStyle(
                    color: colors.onBrand,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.tertiaryMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: colors.brandTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _NotificationsArtwork extends StatelessWidget {
  const _NotificationsArtwork();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 24,
          top: 20,
          child: _WhiteCard(
            width: 244,
            height: 92,
            padding: const EdgeInsets.all(13),
            radius: 22,
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'StockPilot',
                            style: TextStyle(
                              color: colors.brandTertiary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'now',
                            style: TextStyle(
                              color: colors.tertiaryMuted,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Order confirmed',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: colors.brandTertiary,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      const _Line(width: 140, height: 5),
                      const SizedBox(height: 4),
                      const _Line(width: 92, height: 5),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 4,
          top: 4,
          child: _CircleIcon(
            icon: Icons.notifications_active_rounded,
            size: 58,
            background: colors.brandPrimary,
            foreground: colors.onBrand,
          ),
        ),
        Positioned(
          left: 6,
          bottom: 16,
          child: _GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            radius: 16,
            child: Row(
              children: [
                const _CircleIcon(
                  icon: Icons.dark_mode_rounded,
                  size: 28,
                  background: AppColors.onBrandTintStrong,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dark mode',
                      style: TextStyle(
                        color: colors.onBrand,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Easy on the eyes',
                      style: TextStyle(
                        color: colors.onBrandMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 8,
          bottom: 22,
          child: _WhiteCard(
            width: 98,
            height: 74,
            padding: const EdgeInsets.all(10),
            radius: 18,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.light_mode_rounded,
                      color: colors.rating,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.dark_mode_rounded,
                      color: colors.brandPrimary,
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Light & dark',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: colors.brandTertiary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
