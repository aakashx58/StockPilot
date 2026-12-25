import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Pulsing skeleton shown while the curated Home feed loads.
class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({super.key, required this.padding});

  final double padding;

  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    upperBound: 0.9,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final padding = widget.padding;

    Widget box({double? width, required double height, double radius = 14}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(radius.r),
          ),
        );

    Widget sectionTitle() => Row(
      children: [
        Expanded(child: box(height: 18.h, radius: 8)),
        SizedBox(width: 80.w),
        box(width: 44.w, height: 12.h, radius: 6),
      ],
    );

    return FadeTransition(
      opacity: _controller,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(padding, 8.h, padding, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box(height: 50.h, radius: 16),
            SizedBox(height: 16.h),
            box(height: 208.h, radius: 24),
            SizedBox(height: 18.h),
            Row(
              children: [
                Expanded(child: box(height: 74.h, radius: 16)),
                SizedBox(width: 8.w),
                Expanded(child: box(height: 74.h, radius: 16)),
                SizedBox(width: 8.w),
                Expanded(child: box(height: 74.h, radius: 16)),
              ],
            ),
            SizedBox(height: 22.h),
            sectionTitle(),
            SizedBox(height: 12.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                children: [
                  for (var i = 0; i < 5; i++) ...[
                    if (i > 0) SizedBox(width: 8.w),
                    box(width: 94.w, height: 112.h, radius: 16),
                  ],
                ],
              ),
            ),
            SizedBox(height: 22.h),
            box(height: 138.h, radius: 22),
            SizedBox(height: 22.h),
            sectionTitle(),
            SizedBox(height: 12.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) SizedBox(width: 10.w),
                    box(width: 164.w, height: 220.h, radius: 18),
                  ],
                ],
              ),
            ),
            SizedBox(height: 22.h),
            sectionTitle(),
            SizedBox(height: 12.h),
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(height: 10.h),
              box(height: 84.h, radius: 18),
            ],
          ],
        ),
      ),
    );
  }
}
