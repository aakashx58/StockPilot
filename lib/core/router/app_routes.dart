import '../../data/models/app_user.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../enums/user_role.dart';
import '../logging/app_logger.dart';

/// Route paths, in one place so screens never hard-code URLs.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/login/register';

  /// Signed-in landing tab: Home.
  static const home = '/home';
  static const products = '/products';
  static const profile = '/profile';
  static const cart = '/cart';
  static const orders = '/orders';
  static const notifications = '/notifications';
  static const users = '/users';
  static const productNew = '/products/new';

  /// Default destination after login/restore.
  static const defaultRoute = home;

  static String productDetail(int id) => '/products/$id';
  static String productEdit(int id) => '/products/$id/edit';

  static const fromParam = 'from';

  /// Sanitized login URL remembering a same-app [from] path.
  static String loginWithFrom(String? from) => _withFrom(login, _safeFrom(from));

  /// Auth + onboarding + RBAC guard used by the router's top-level `redirect`.
  /// A pure function of the auth state and requested location, so it is
  /// unit-testable.
  ///
  /// [onboardingCompleted] defaults to `true` so pure routing tests can focus
  /// on auth; the live router passes [OnboardingRepository.isCompleted].
  ///
  /// - Session not checked yet -> splash (remembering the requested page).
  /// - Signed in -> away from splash/login/onboarding to the remembered page
  ///   or [defaultRoute] (Home).
  /// - Signed out + onboarding not completed -> onboarding (remembering the
  ///   deep link), except onboarding itself.
  /// - Signed out + onboarding completed -> login (except auth pages);
  ///   onboarding redirects to login.
  /// - Signed in without the admin role -> admin-only pages fall back to
  ///   [defaultRoute] (Home).
  /// - Signed in as admin -> shopper-only pages (cart/checkout) fall back to
  ///   [defaultRoute] (Home). Browsing, profile and details stay available to
  ///   everyone.
  static String? redirect(
    AuthState auth,
    Uri location, {
    bool onboardingCompleted = true,
  }) {
    final path = location.path;
    final isSplash = path == splash;
    final isOnboarding = path == onboarding;
    final isAuthPage = path == login || path.startsWith('$login/');
    final from = _safeFrom(location.queryParameters[fromParam]);

    if (auth is AuthInitial) {
      if (isSplash || isOnboarding) return null;
      return _withFrom(
        splash,
        isAuthPage || isOnboarding ? null : location.toString(),
      );
    }

    if (auth is Authenticated) {
      if (isSplash || isAuthPage || isOnboarding) {
        final target = from ?? defaultRoute;
        if (_allowedFor(auth.user.role, target)) return target;
        _deny(auth.user, target);
        return defaultRoute;
      }
      if (!_allowedFor(auth.user.role, location.toString())) {
        _deny(auth.user, location.toString());
        return defaultRoute;
      }
      return null;
    }

    // Signed out (also covers loading/failure/registered on the auth pages).
    if (!onboardingCompleted) {
      if (isOnboarding) return null;
      final remembered = isSplash || isAuthPage ? from : location.toString();
      return _withFrom(onboarding, remembered);
    }
    if (isOnboarding) return loginWithFrom(from);
    if (isAuthPage) return null;
    return _withFrom(login, isSplash ? from : location.toString());
  }

  /// Admin-only screens: user management, adding products and editing them.
  static bool _isAdminOnly(String path) =>
      path == users ||
      path.startsWith('$users/') ||
      path == productNew ||
      RegExp(r'^/products/[^/]+/edit$').hasMatch(path);

  /// Shopper-only screens: cart, checkout and receipts belong to role `user`.
  static bool _isUserOnly(String path) =>
      path == cart ||
      path.startsWith('$cart/') ||
      path == orders ||
      path.startsWith('$orders/');

  static bool _allowedFor(UserRole role, String location) {
    final path = Uri.tryParse(location)?.path ?? location;
    if (_isAdminOnly(path)) return role.isAdmin;
    if (_isUserOnly(path)) return !role.isAdmin;
    return true;
  }

  static void _deny(AppUser user, String location) {
    final path = Uri.tryParse(location)?.path ?? location;
    final requirement = _isAdminOnly(path) ? 'admin-only' : 'user-only';
    AppLogger.warn(
      'Blocked ${user.email} (${user.role.label}) from $requirement "$path"',
      tag: 'rbac',
    );
  }

  static String _withFrom(String path, String? from) => from == null
      ? path
      : Uri(path: path, queryParameters: {fromParam: from}).toString();

  /// Only same-app paths, and never back into splash/onboarding/login (no
  /// loops or open redirects).
  static String? _safeFrom(String? from) {
    if (from == null || !from.startsWith('/') || from.startsWith('//')) {
      return null;
    }
    if (from.startsWith(splash) ||
        from.startsWith(onboarding) ||
        from.startsWith(login)) {
      return null;
    }
    return from;
  }
}
