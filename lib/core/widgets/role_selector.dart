import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/app_user.dart';

/// Admin/User role picker shared by registration and the user form.
class RoleSelector extends StatelessWidget {
  const RoleSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.helperText,
  });

  final UserRole value;
  final ValueChanged<UserRole>? onChanged;
  final bool enabled;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final helper = helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Role',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        SegmentedButton<UserRole>(
          segments: const [
            ButtonSegment(value: UserRole.user, label: Text('User')),
            ButtonSegment(value: UserRole.admin, label: Text('Admin')),
          ],
          selected: {value},
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          onSelectionChanged: enabled && onChanged != null
              ? (selection) => onChanged!(selection.first)
              : null,
        ),
        if (helper != null) ...[
          SizedBox(height: 6.h),
          Text(
            helper,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
