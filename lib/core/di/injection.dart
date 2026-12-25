import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/app_user.dart';
import '../../data/models/product.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/onboarding_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/cart/bloc/cart_bloc.dart';
import '../../features/products/bloc/product_detail_bloc.dart';
import '../../features/products/bloc/product_form_bloc.dart';
import '../../features/products/bloc/products_bloc.dart';
import '../../features/users/bloc/users_bloc.dart';
import '../config/app_environment.dart';
import '../logging/app_logger.dart';
import '../network/dio_client.dart';
import '../notifications/notification_service.dart';
import '../theme/theme_bloc.dart';

/// Global service locator.
final getIt = GetIt.instance;

/// Registers every dependency. Lifetimes:
/// - **Singletons**: infrastructure, repositories and the app-wide [AuthBloc]
///   (the router listens to it for redirects).
/// - **Factories**: screen/session blocs. `get_it` only constructs them; the
///   widget tree owns their lifecycle through `BlocProvider`, which closes
///   them when their screen/session goes away.
///
/// [httpAdapter] lets tests fake the API transport while keeping the real
/// Dio configuration. [environment] overrides [AppEnvironment.current] so a
/// specific environment can be wired explicitly (useful in tests/diagnostics).
Future<void> configureDependencies({
  HttpClientAdapter? httpAdapter,
  AppEnvironment? environment,
}) async {
  final appEnvironment = environment ?? AppEnvironment.current;
  final prefs = await SharedPreferences.getInstance();
  AppLogger.enabled = appEnvironment.enableLogging && kDebugMode;

  getIt
    // Infrastructure
    ..registerSingleton<AppEnvironment>(appEnvironment)
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<Dio>(
      () => createDio(
        adapter: httpAdapter,
        baseUrl: appEnvironment.apiBaseUrl,
        logging:
            appEnvironment.enableNetworkLogging &&
            kDebugMode &&
            httpAdapter == null,
      ),
      dispose: (dio) => dio.close(),
    )
    // Repositories
    ..registerLazySingleton<UserRepository>(() => UserRepository(getIt()))
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepository(getIt(), getIt()),
    )
    ..registerLazySingleton<ProductRepository>(() => ProductRepository(getIt()))
    ..registerLazySingleton<CartRepository>(() => CartRepository(getIt()))
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepository(getIt()),
    )
    // Infrastructure services
    ..registerLazySingleton<NotificationService>(NotificationService.new)
    // App-wide blocs
    // AuthBloc restores the session as soon as it is created.
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(getIt())..add(const AuthStarted()),
      dispose: (bloc) => bloc.close(),
    )
    // ThemeBloc restores the persisted light/dark choice (default: light).
    ..registerLazySingleton<ThemeBloc>(
      () => ThemeBloc(getIt())..add(const ThemeStarted()),
      dispose: (bloc) => bloc.close(),
    )
    // Session / screen blocs
    ..registerFactory<UsersBloc>(() => UsersBloc(getIt()))
    ..registerFactory<ProductsBloc>(() => ProductsBloc(getIt()))
    ..registerFactory<ProductFormBloc>(() => ProductFormBloc(getIt()))
    ..registerFactory<CartBloc>(() => CartBloc(getIt()))
    ..registerFactoryParam<ProductDetailBloc, int, Product?>(
      (productId, initial) =>
          ProductDetailBloc(getIt(), productId: productId, initial: initial),
    );

  // First launch: seed the default admin and user accounts so both roles
  // are usable out of the box.
  if (appEnvironment.seedDefaultAccounts) {
    await _seedDefaultAccounts(prefs);
  }
}

/// Default accounts created on first launch (both use `password@123`):
/// - admin: `admin@gmail.com` — full access.
/// - user: `user@gmail.com` — browse, cart and purchase.
///
/// A flag per account records the seeding, so if an account is later edited
/// or deleted from the Users screen it is not recreated on the next launch.
const String _defaultPassword = 'password@123';
const String _defaultAdminName = 'Admin';
const String _defaultAdminEmail = 'admin@gmail.com';
const String _defaultAdminSeededKey = 'default_admin_seeded';
const String _defaultUserName = 'User';
const String _defaultUserEmail = 'user@gmail.com';
const String _defaultUserSeededKey = 'default_user_seeded';

Future<void> _seedDefaultAccounts(SharedPreferences prefs) async {
  final users = getIt<UserRepository>();

  if (!(prefs.getBool(_defaultAdminSeededKey) ?? false)) {
    if (!users.isEmailTaken(_defaultAdminEmail)) {
      await users.create(
        name: _defaultAdminName,
        email: _defaultAdminEmail,
        password: _defaultPassword,
        role: UserRole.admin,
      );
      AppLogger.info('Seeded default admin ($_defaultAdminEmail)', tag: 'di');
    }
    await prefs.setBool(_defaultAdminSeededKey, true);
  }

  if (!(prefs.getBool(_defaultUserSeededKey) ?? false)) {
    if (!users.isEmailTaken(_defaultUserEmail)) {
      await users.create(
        name: _defaultUserName,
        email: _defaultUserEmail,
        password: _defaultPassword,
        role: UserRole.user,
      );
      AppLogger.info('Seeded default user ($_defaultUserEmail)', tag: 'di');
    }
    await prefs.setBool(_defaultUserSeededKey, true);
  }
}
