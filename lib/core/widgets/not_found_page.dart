import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_routes.dart';
import 'app_layout.dart';
import 'empty_state.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(),
      body: AppPageFrame(
        child: EmptyState(
          icon: Icons.explore_off_outlined,
          title: 'Page not found',
          subtitle: message ?? "The page you're looking for doesn't exist.",
          action: FilledButton.icon(
            onPressed: () => context.go(AppRoutes.home),
            icon: const Icon(Icons.home_outlined),
            label: const Text('Go to Home'),
          ),
        ),
      ),
    );
  }
}
