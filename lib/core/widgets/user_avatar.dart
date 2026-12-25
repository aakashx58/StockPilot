import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/app_user.dart';
import '../theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius = 22});

  final AppUser user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // Stable colour per user (String.hashCode is not stable across runs).
    final seed = user.email.codeUnits.fold<int>(0, (sum, c) => sum + c);
    final index = seed % AppColors.avatarPalette.length;
    final color = AppColors.avatarPalette[index];

    return CircleAvatar(
      radius: radius.r,
      backgroundColor: AppColors.avatarSoftPalette[index],
      child: Text(
        user.initials,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: (radius * 0.72).sp,
        ),
      ),
    );
  }
}
