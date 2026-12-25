import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/config/app_environment.dart';
import 'core/di/injection.dart';
import 'core/notifications/notification_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_bloc.dart';
import 'core/utils/responsive.dart';
import 'data/repositories/onboarding_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';

class StockPilotApp extends StatefulWidget {
  const StockPilotApp({super.key});

  @override
  State<StockPilotApp> createState() => _StockPilotAppState();
}

class _StockPilotAppState extends State<StockPilotApp> {
  final _authBloc = getIt<AuthBloc>();
  final _themeBloc = getIt<ThemeBloc>();
  final _onboardingRepository = getIt<OnboardingRepository>();
  final _notificationService = getIt<NotificationService>();
  final _environment = getIt<AppEnvironment>();
  late final _appRouter = AppRouter(_authBloc, _onboardingRepository);

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds on resize/rotation: the design size is derived from the
    // screen so screenutil's scale stays a bounded, uniform zoom
    // (see Responsive).
    final screen = MediaQuery.sizeOf(context);

    return ScreenUtilInit(
      designSize: Responsive.designSizeFor(screen),
      minTextAdapt: true,
      fontSizeResolver: FontSizeResolvers.radius,
      // The theme uses `.sp`/`.r`, so it must be built inside the builder,
      // after ScreenUtil has been configured.
      builder: (context, _) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider<OnboardingRepository>.value(
            value: _onboardingRepository,
          ),
          RepositoryProvider<NotificationService>.value(
            value: _notificationService,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            // DI singletons; the router holds _authBloc too. `.value` keeps
            // lifecycle ownership with get_it.
            BlocProvider<AuthBloc>.value(value: _authBloc),
            BlocProvider<ThemeBloc>.value(value: _themeBloc),
          ],
          child: BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) => MaterialApp.router(
              title: _environment.appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: themeState.materialMode,
              routerConfig: _appRouter.router,
            ),
          ),
        ),
      ),
    );
  }
}
