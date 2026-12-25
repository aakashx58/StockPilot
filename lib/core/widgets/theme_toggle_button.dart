import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/theme_bloc.dart';

/// Toggles between the logo-palette light and dark themes.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, this.foreground});

  /// Optional icon colour when the button sits on a coloured surface.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) => IconButton(
        tooltip: state.isDark ? 'Switch to light mode' : 'Switch to dark mode',
        icon: Icon(
          state.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          color: foreground,
        ),
        onPressed: () => context.read<ThemeBloc>().add(const ThemeToggled()),
      ),
    );
  }
}
