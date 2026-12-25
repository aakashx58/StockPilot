# StockPilot — Architecture

| Field | Value |
|---|---|
| App | StockPilot (Dart package `stockpilot`, application id `com.stockpilot.app`) |
| Framework | Flutter 3.50.3 / Dart 3.14.3 (package SDK constraint `^3.12.2`) |
| State management | `flutter_bloc` 9.1.x — event-driven `Bloc` only (no Cubit) |
| Related docs | [PRD](PRD.md) |

---

## 1. Overview

StockPilot is a feature-first Flutter application built around unidirectional data flow:

```text
Widget (View) ──dispatch Event──▶ Bloc ──call──▶ Repository ──▶ SharedPreferences / dummyjson API
     ▲                              │                              │
     └──────────── emit State ◀─────┴──────────── models ◀─────────┘
```

- **Core** holds cross-cutting infrastructure: DI, routing + auth/RBAC guard, theme, network, security, logging, shared widgets, utilities, errors.
- **Data** holds models and repositories (local user storage + auth session + dummyjson product gateway).
- **Features** are split by domain (`auth`, `dashboard`, `products`, `users`), each with `bloc/` and `view/`.
- **RBAC** is enforced in depth: model → router guard → role-aware UI → action/form boundary → repository invariants.
- **Logging** is a zero-dependency wrapper over `dart:developer` with tagged debug output.

## 2. Tech Stack

| Concern | Choice |
|---|---|
| UI / framework | Flutter (Material 3, `flutter_screenutil`) |
| State | `flutter_bloc` + `equatable` (Bloc events/states) |
| Routing | `go_router` (`StatefulShellRoute.indexedStack`, top-level redirect guard) |
| Dependency injection | `get_it` (singletons for infra/repos/`AuthBloc`, factories for screen blocs) |
| Local storage | `shared_preferences` |
| Networking | `dio` → `https://dummyjson.com` |
| Images | `cached_network_image` |
| Password hashing | `crypto` (salted SHA-256) |
| Dev tooling | `bloc_test`, `mocktail`, `flutter_lints` |
| Android build | Gradle wrapper 9.5.0, AGP 9.3.1, Kotlin 2.4.20 |

## 3. High-Level Diagram

```mermaid
flowchart TB
  subgraph Presentation["Presentation (features/*/view)"]
    Login[Login / Register / Splash]
    Shell[DashboardShell + SessionScope]
    Products[ProductsPage / ProductDetailPage / ProductFormPage]
    Users[UsersPage / UserFormSheet]
    Widgets[core/widgets: RoleSelector, PasswordField, ...]
  end

  subgraph State["State (features/*/bloc)"]
    AuthBloc
    ProductsBloc
    ProductDetailBloc
    ProductFormBloc
    UsersBloc
  end

  subgraph DataLayer["Data (data/)"]
    AuthRepo[AuthRepository]
    UserRepo[UserRepository]
    ProductRepo[ProductRepository]
    Models[AppUser · Product · ProductCategory]
  end

  subgraph Core["Core (core/)"]
    Router[AppRouter + AppRoutes guard]
    DI[get_it configureDependencies]
    Enums[Shared enums: user_role, app_environment, ...]
    Logger[AppLogger]
    Theme[AppTheme + Responsive]
    Net[Dio client + ApiException]
  end

  subgraph Storage["External"]
    Prefs[(SharedPreferences)]
    API[(dummyjson.com)]
  end

  Presentation --> State
  State --> DataLayer
  DataLayer --> Storage
  Core --> Presentation
  Core --> State
  AuthRepo --> UserRepo
```

## 4. Folder Structure

```text
lib/
├── main.dart                     # ensureInitialized → configureDependencies → StockPilotApp
├── app.dart                      # ScreenUtilInit, BlocProvider<AuthBloc>, MaterialApp.router
├── core/
│   ├── di/injection.dart         # get_it registrations + default account seeding
│   ├── enums/                    # Shared enums: user_role, app_environment, users_status,
│   │                             # app_theme_mode, products_status, product_form_status, cart_status
│   ├── errors/app_exception.dart # AppException, ApiException, Dio mapping
│   ├── logging/app_logger.dart   # AppLogger (tagged, dart:developer + debugPrint)
│   ├── network/dio_client.dart   # createDio(): base URL, timeouts, interceptors
│   ├── router/
│   │   ├── app_router.dart       # GoRouter tree, refresh listenable
│   │   ├── app_routes.dart       # Path constants + redirect() auth/RBAC guard
│   │   └── stream_listenable.dart
│   ├── security/password_hasher.dart # Salt generation, SHA-256 hash/verify
│   ├── theme/app_theme.dart      # M3 light/dark + bounded text scaling workaround
│   ├── ui_message.dart           # Snackbar message model
│   ├── utils/                    # validators, formatters, responsive helpers
│   └── widgets/                  # Shared UI: role_selector, password_field, dialogs, ...
├── data/
│   ├── models/                   # app_user, product, product_category
│   └── repositories/             # auth_repository, user_repository, product_repository
└── features/
    ├── auth/
    │   ├── bloc/                 # AuthBloc + AuthEvent/AuthState (part files)
    │   └── view/                 # splash_page, login_page, register_page, auth_scaffold
    ├── cart/
    │   ├── bloc/                 # CartBloc + cart events/states
    │   └── view/                 # cart_page, widgets
    ├── dashboard/view/           # dashboard_shell (role-aware tabs/FAB/app bar actions), session_scope
    ├── orders/
    │   └── view/                 # orders_page (shopper order history)
    ├── products/
    │   ├── bloc/                 # ProductsBloc, ProductDetailBloc, ProductFormBloc
    │   └── view/                 # products_page, product_detail_page, product_form_page, widgets
    └── users/
        ├── bloc/                 # UsersBloc + events/states
        └── view/                 # users_page, user_form_sheet
```

## 5. Composition Root & Dependency Injection

`main()` → `configureDependencies()`:

1. Resolve `SharedPreferences`.
2. Register singletons:
   - `SharedPreferences`
   - `Dio` (lazy, disposed via `dio.close()`; injectable `httpAdapter` for tests)
   - `UserRepository`, `AuthRepository`, `ProductRepository` (lazy)
   - `AuthBloc` (lazy singleton, starts with `AuthStarted()`; closed by `get_it`)
3. Register factories:
   - `UsersBloc(UserRepository)`
   - `ProductsBloc(ProductRepository)`
   - `ProductFormBloc(ProductRepository)`
   - `ProductDetailBloc(ProductRepository, productId, initial)`
4. Seed default accounts (`_seedDefaultAccounts`):
   - `admin@gmail.com` / `password@123` → `UserRole.admin`
   - `user@gmail.com` / `password@123` → `UserRole.user`
   - Flags `default_admin_seeded` and `default_user_seeded` prevent re-seeding after edits/deletions; existing emails are skipped.

Widget ownership:

- `StockPilotApp` obtains the singleton `AuthBloc`, builds `AppRouter`, wraps `MaterialApp.router` with `ScreenUtilInit`, and exposes `AuthBloc` via `BlocProvider.value`.
- The session `ShellRoute` mounts `SessionScope` (`MultiBlocProvider`): creates `UsersBloc` (dispatches `UsersRequested`) and `ProductsBloc` (dispatches `ProductsStarted`) per signed-in session; leaving the shell (logout) disposes them.
- Route-level `BlocProvider`s create `ProductFormBloc` and `ProductDetailBloc` and close them when the page pops.

## 6. State Management

Only **event-driven `Bloc`** is used — no `Cubit` classes anywhere. Views depend on abstractions via `BlocProvider` / `context.read`, `BlocBuilder`, `BlocListener`, `BlocConsumer`, `MultiBlocListener`, and `context.select` for narrow rebuilds.

| Bloc | Events | State highlights | Responsibility |
|---|---|---|---|
| `AuthBloc` (singleton) | `AuthStarted`, `AuthLoginRequested`, `AuthRegisterRequested` (carries `UserRole`), `AuthLogoutRequested`, `AuthUserRefreshed` | `AuthInitial`, `AuthLoading`, `Authenticated(user)` (`isAdmin`), `Unauthenticated`, `AuthRegistered(email)`, `AuthFailure(message)` | Session restore, login/register/logout, refresh signed-in user after self edits. |
| `ProductsBloc` (session) | `ProductsStarted`, `ProductsRefreshed`, `ProductsNextPageRequested`, `ProductsQueryChanged`, `ProductsCategoryChanged`, `ProductSaved`, `ProductDeleteRequested` | status, products, total, categories, query, category, paging flags, deleting ids, message | Product list, paging, search/category debouncing effects, pull-to-refresh, delete, applying saved products. Stale responses dropped via request id. |
| `ProductDetailBloc` (route) | `ProductDetailRequested`, `ProductStockUpdateRequested`, `ProductDetailReplaced` | product, isRefreshing, isUpdatingStock, loadError, message | Loads detail, patches stock, syncs edited copy; notifies list via `ProductSaved`. |
| `ProductFormBloc` (route) | `ProductFormSubmitted(draft, isNew)` | idle/submitting/success/failure, saved, error | Create or replace product; pops saved product on success. |
| `UsersBloc` (session) | `UsersRequested`, `UserCreated(role)`, `UserUpdated(role?)`, `UserDeleted` | loading/ready, users (newest first), message | Local user CRUD, role assignment, error surfacing. |

Events/states extend `Equatable`; transient feedback is carried in `UiMessage` (text + `isError`), consumed by `BlocListener`s in dashboard/detail pages to show snackbars. `AuthState.isAdmin` is `true` only for `Authenticated` users with `UserRole.admin`.

## 7. Routing, Navigation & RBAC

### 7.1 Route Tree

```text
/splash
/login
 └── /login/register
[SessionScope ShellRoute]
 ├── StatefulShellRoute.indexedStack → DashboardShell
 │    ├── branch 0: /products
 │    └── branch 1: /users            (Admin only; hidden for User)
 ├── /products/new                     (Admin only; fullscreen dialog)
 ├── /products/:id/edit                (Admin only; requires Product in extra, else falls back to detail)
 └── /products/:id                     (detail)
├── /cart                             (User only; full-screen, outside tab shell)
└── /orders                           (User only; full-screen, outside tab shell)
```

`AppRouter` refreshes on `_authBloc.stream.map(_sessionStatus).distinct()` where status is:

- `AuthInitial` → `unknown`
- `Authenticated(user)` → `in:<user.id>:<role.name>`
- everything else → `signedOut`

Including user id and role means login, logout, account switching and role changes re-run redirects, while transient `AuthLoading`/`AuthFailure`/`AuthRegistered` states do not trigger stale-location restores.

### 7.2 Guard Logic (`AppRoutes.redirect`)

Pure static function `redirect(AuthState auth, Uri location)`:

1. **`AuthInitial`** (session not checked): allow `/splash`; otherwise go to `/splash?from=<location>` unless already on an auth page.
2. **`Authenticated`**:
   - On `/splash` or `/login...`: target = safe `from` query parameter or `/products`. If the role may access the target, go there; otherwise deny and go to `/products`.
   - On any other path: if role may not access it, deny and return `/products`; else stay (`null`).
3. **Signed out** (including loading/failure/registered): auth pages are allowed; otherwise redirect to `/login?from=<location>`.
4. `_safeFrom` rejects non-root paths, protocol-relative paths, and anything starting with `/splash` or `/login`.
5. `from` query values are re-encoded via `_withFrom` to avoid open redirects.

**Admin-only paths** (`_isAdminOnly`):

- `/users` and `/users/...`
- `/products/new`
- `/products/<segment>/edit`

`_allowedFor(role, location)` = `role.isAdmin || !_isAdminOnly(path)`. Denials emit `AppLogger.warn('Blocked <email> (<role>) from admin-only "<path>"', tag: 'rbac')`.

### 7.3 Role-Aware UI

| Surface | Admin | User |
|---|---|---|
| `DashboardShell` destinations | Products + Users | Products only |
| FAB | Add product (Products tab) / Add user (Users tab) | none |
| `ProductsPage` → `ProductCard` | action menu Edit/Delete | hidden (`onEdit`/`onDelete` null) |
| `ProductDetailPage` | bottom Edit/Delete bar + inventory Adjust | hidden (bottom bar null, trailing null) |
| `ProductFormPage` routes | reachable | redirected to `/products` |
| `UsersPage` | reachable; role badges + actions | route redirected to `/products` |
| `RoleSelector` on own account edit | disabled ("You can't change your own role.") | n/a |
| Account menu | email + role label | email + role label |

`DashboardShell` clamps `navigationShell.currentIndex` to the visible destination count to avoid out-of-range indexing during a role change rebuild.

### 7.4 Enforcement Layers (Defense in Depth)

1. **Model**: `UserRole` (`admin`, `user`) lives in `core/enums/user_role.dart`; `AppUser.isAdmin`, missing legacy role → `admin`.
2. **Routing**: `AppRoutes.redirect` blocks admin-only URLs and sanitizes remembered paths.
3. **UI**: tabs/FAB/menus/actions hidden or disabled for non-admins.
4. **Action boundary**: `openUserForm` computes `isSelf` and sends `role: null` on self-edit (no role change can be attempted); self-delete disabled.
5. **Repository invariants**: `UserRepository.update`/`delete` throw `AppException('At least one admin is required')` if demoting/deleting the final Admin (even if UI checks were bypassed).

## 8. Data Layer

### 8.1 SharedPreferences Keys

| Key | Type | Purpose |
|---|---|---|
| `registered_users` | JSON string (array) | All accounts (`AppUser` list). |
| `session_user_id` | String | Logged-in user's id (so email changes don't log the user out). |
| `default_admin_seeded` | bool | Default admin was seeded once. |
| `default_user_seeded` | bool | Default user was seeded once. |

### 8.2 Models

**`AppUser`** (`data/models/app_user.dart`):

```json
{
  "id": "…",
  "name": "Jane Admin",
  "email": "jane@test.com",
  "passwordHash": "…",
  "salt": "…",
  "createdAt": "2026-12-25T10:00:00.000",
  "role": "admin" | "user"
}
```

- `UserRole` enum (`core/enums/user_role.dart`) with `isAdmin` and `label` (`Admin`/`User`).
- `fromJson` maps `role` `'admin'`/`'user'`; any missing/unknown value defaults to `admin` for legacy records saved before RBAC existed.
- `toJson` persists `role.name`. `copyWith` supports name/email/passwordHash/salt/role. Equatable includes `role`.
- `First` initials helper for avatars.

**`Product` / `ProductCategory`**: API-shaped model with nullable brand, gallery images, `isLocal` flag for session-created products, discount/stock/rating helpers.

### 8.3 Repositories

**`UserRepository`** (local source of truth):

- `normalizeEmail(email)` → trim + lowercase.
- `getAll()` parses JSON; corrupt data returns `[]` instead of crashing.
- `findById`, `findByEmail`, `isEmailTaken(email, {exceptUserId})`.
- `create({name, email, password, role = UserRole.user})` → unique email check, random salt, hash, new id (microseconds + random radix-36), persist; default role is least privilege.
- `update(id, {name, email, role, newPassword})` → checks existence + unique email; `role == null` keeps current role; blocks demoting the last admin; blank `newPassword` keeps current password; changing password regenerates salt/hash; persists.
- `delete(id)` → no-op if missing; blocks deleting the last admin; persists.

**`AuthRepository`**:

- `register({... role = UserRole.user})` → delegates to `UserRepository.create`.
- `login({email, password})` → finds by normalized email, verifies salted hash; failure throws `AppException('Invalid email or password')` (same for unknown email/wrong password); stores `session_user_id`.
- `currentUser()` → reads session id, loads user; clears session if user was deleted.
- `logout()` → removes session id.

**`PasswordHasher`**: `generateSalt()` uses `Random.secure()` + base64url; `hash(password, salt)` = hex SHA-256 of `"salt:password"`; `verify`.

**`ProductRepository`** (dummyjson gateway + session overlay):

- Endpoints: `GET /products`, `/products/search?q=`, `/products/category/{slug}`, `/products/categories`, `/products/{id}`, `POST /products/add`, `PUT /products/{id}`, `PATCH /products/{id}`, `DELETE /products/{id}`.
- Overlay state: `_created` list, `_edited` map, `_deleted` set; applied on every fetch for paging/search/category and detail.
- Created products get local ids starting at 1,000,000 (`isLocal: true`) because dummyjson reuses the same id for every add; local updates/deletes mutate memory only.
- Parsing errors (`TypeError`) → `ApiException('Received unexpected data from the server.')`; `DioException` → mapped `ApiException` with API message and status code.
- Paging helper `fetchProducts(skip, limit, query, category)` returns `ProductPage(items, nextSkip, total, hasMore)`; search takes precedence over category because the API cannot combine them.

## 9. Networking & Error Handling

- `createDio(adapter, logging)` configures base URL `https://dummyjson.com`, connect/receive timeouts, JSON headers, optional Dio logging interceptor in debug builds.
- `AppException` — domain/validation errors whose `message` is safe to show to users.
- `ApiException extends AppException` — network/API failures with optional `statusCode`; `DioException.toApiException()` maps timeouts, connection errors, and JSON error messages (e.g., `{ "message": "..." }`).
- Blocs catch `AppException`/`ApiException` and emit either an error state, an error `UiMessage`, or a failure status so the UI shows snackbars/empty/error views with retry actions; unexpected exceptions propagate.

## 10. Auth & Session Lifecycle

```text
Launch → configureDependencies() → seeds defaults once
       → AuthBloc created (DI singleton) → AuthStarted
       → AuthRepository.currentUser()
           ├── user found    → Authenticated(user) → guard allows dashboard
           └── none          → Unauthenticated    → guard sends to /login
Login  → AuthLoginRequested → AuthLoading → login() → Authenticated(user) | AuthFailure(message)
Register → AuthRegisterRequested(role) → AuthLoading → create user → AuthRegistered(email) → pop to login (no auto-login)
Logout → confirm dialog → AuthLogoutRequested → clear session → Unauthenticated → /login
Self edit in Users → UsersBloc state change → listener dispatches AuthUserRefreshed → re-reads user
Role change        → session status key changes → router refresh → guard re-evaluates
```

## 11. UI, Theme & Responsive Design

- **App entry**: `StockPilotApp` wraps `MaterialApp.router` in `ScreenUtilInit(designSize: Responsive.designSizeFor(screen), minTextAdapt: true, fontSizeResolver: FontSizeResolvers.radius)` and rebuilds on size changes.
- **Theme**: `AppTheme.light()` / `AppTheme.dark()` Material 3 schemes. `app_theme.dart` builds a scaled text theme with `inherit: true` on every style (previously `Typography.material2021().englishLike` styles had `inherit: false`, dropping resolved colors so text rendered invisible), and guards against a zero-size first frame by falling back to scale factor `1` so font sizes never collapse to `0.sp` (which tripped `StrutStyle` assertions).
- **Responsive helpers**: `Responsive.scaleFor` clamps scale to 0.85–1.3; `Robust` content padding uses `horizontalPaddingFor(width)`; dashboard switches bottom `NavigationBar` ↔ `NavigationRail` at 840 px width.
- **Key shared widgets**: `RoleSelector` (SegmentedButton Admin/User; disabled + helper when locked), `PasswordField` (visibility toggle), `LoadingButton`, `UserAvatar`, `ProductImage`, `StatusBadge`, `EmptyState`, `AppDialogs` (`showConfirmDialog`, `showAppSnackBar`), `NotFoundPage`.
- **Branding**: the StockPilot name is used everywhere — `MaterialApp.title`, Android launcher label (`AndroidManifest`), web title/manifest, iOS display/name, Windows project/binary/window title, Dart package `stockpilot`, Android namespace/application id and iOS bundle id `com.stockpilot.app`, the auth `BrandMark`, and the logger namespace.
- **Theme/UI listeners**: `DashboardShell` centralizes snackbars for `ProductsBloc`/`UsersBloc` messages and refreshes `AuthBloc` when users change; `ProductDetailPage` syncs fetched/edited products back into `ProductsBloc`.

## 12. Logging & Observability

`AppLogger` (`core/logging/app_logger.dart`) — zero external dependencies:

| Method | Marker | `dart:developer` level | Use |
|---|---|---|---|
| `debug` | `D` | 500 (FINE) | Verbose diagnostics |
| `info` | `I` | 800 (INFO) | Successful lifecycle/CRUD events |
| `warn` | `W` | 900 (WARNING) | Rejected logins, RBAC denials, failed operations |
| `error` | `E` | 1000 (SEVERE) | Unexpected errors (accepts `error`, `stackTrace`) |

- Output format in debug console: `[I/auth] Login succeeded for jane@test.com (Admin)`; entries also recorded under name `stockpilot.<tag>` for DevTools Logging.
- `AppLogger.enabled` defaults to `kDebugMode`; set false to silence.
- **Instrumented**: auth (`Session restored`, `No active session`, `Login succeeded/failed` (never password), `Registered`, `User logged out`), RBAC (`Blocked <email> (<role>) from admin-only "<path>"`), users (`User created/updated/deleted`, failures), products (`Product created/updated/deleted`, `Stock updated`, failures), DI seeding (`Seeded default admin/user`).
- **Privacy rule**: passwords, salts and hashes are never logged; emails are logged as account identifiers.

## 13. Build, Run & Configuration

- **Flutter/Dart**: tested with Flutter 3.50.3 / Dart 3.14.3 (SDK constraint `^3.12.2`).
- **Android**: Gradle wrapper `9.5.0` (`android/gradle/wrapper/gradle-wrapper.properties`), AGP `9.3.1`, Kotlin `2.4.20` (`android/settings.gradle.kts`); namespace/applicationId `com.stockpilot.app`; launcher label `StockPilot`; Dart package `stockpilot`.
- **Commands**:

```bash
flutter pub get
flutter analyze
flutter test
flutter run                # pick emulator/device, or -d chrome / -d windows
adb install -r build/app/outputs/flutter-apk/app-debug.apk   # if building APK directly
```

- On the emulator, `adb logcat` / `flutter logs` shows `[I/auth] …`-style lines from debug builds.
- `flutter analyze` currently reports only SDK-wide `package:flutter/material.dart` deprecation infos (pre-existing; no errors/warnings from app code).

## 14. Testing Strategy

Existing test suite in `test/`:

| File | Coverage |
|---|---|
| `auth_bloc_test.dart` | AuthBloc start/session restore, register (no auto-login, duplicate email), login (normalization, wrong password), logout, UserRepository hashing/password retention/deleted-session behavior |
| `product_repository_test.dart` | dummyjson paging params, local create/id, delete overlay, PATCH fields, local edits, 404 error mapping |
| `app_routes_test.dart` | Auth/RBAC redirect matrix (splash, signed-out redirect with `from`, unsafe `from` rejection, authenticated allowed paths; fixture uses an Admin user) |
| `app_flow_test.dart` | End-to-end: register as Admin → login → dashboard → product detail Edit → Users tab → logout; existing session skips login; fixtures select the Admin role on registration |
| `responsive_layout_test.dart` | Responsive scale clamp + login/dashboard/detail/users layout at 5 screen sizes without overflow (fixture creates an Admin account) |

- Test fixtures were adjusted for the RBAC model (role on `AppUser`, choosing Admin on registration / seeding Admin for admin flows). Per project instruction, no new test cases were added for RBAC/logger; recommended additions: role redirect matrix for a User account, `UserRepository` last-admin guard, `RoleSelector` self-role lock, and `AppLogger` output capture.

## 15. Architectural Decisions & Trade-offs

| Decision | Rationale | Trade-off |
|---|---|---|
| Event-driven `Bloc` only (no Cubit) | Consistent, traceable events; matches existing 5 state holders and test setup | More boilerplate for simple screens |
| Local auth via `shared_preferences` + salted SHA-256 | Zero backend, works offline, sufficient for demo/emulator | Not production-secure (unencrypted storage, fast hash, client-side only) |
| Client-side RBAC + repository invariants | Enforce at route, UI, action and data layers | Device owner can still edit local prefs; real security requires backend |
| Legacy role missing → `admin` | Preserves access for accounts created before RBAC | Assumes old data trust; new creations default to `user` |
| Admin creation allowed on public registration | Lets both role experiences be exercised in a local demo | Production should restrict Admin creation |
| dummyjson session overlay | API simulates writes; overlay makes CRUD feel real across paging/refresh | Mutations lost on app restart |
| Pure `AppRoutes.redirect` function | Unit-testable without router/widgets; easy to reason about | Role check lives client-side |
| `get_it` singletons + factory blocs | Router needs the same `AuthBloc`; session/screen blocs follow widget lifecycle | Must respect `BlocProvider.value` vs create ownership |
| ScreenUtil with bounded scale + explicit text theme | Reproducible responsive sizing and fixes invisible text/zero-size frames | `.sp`/`.h` calls throughout views; theme built after ScreenUtil init |
| `AppLogger` over `dart:developer` | No added dependency; works with DevTools and debug console | Not persisted/remote-shipped; debug-mode default only |
| Full StockPilot rebrand (`stockpilot` package, `com.stockpilot.app` id) | One consistent name across UI, package, platform projects and logs | New application id is a fresh install; data stored under the old app id is not migrated |

## 16. Known Limitations & Risks

- RBAC and account data are only as trustworthy as the device storage; no server enforcement.
- Product changes are session-only due to dummyjson behavior.
- Open registration includes an Admin option; anyone with device access can create an Admin.
- SHA-256 is fast; use Argon2/bcrypt when a backend arrives.
- `UsersBloc` is created for every signed-in session (even User role) and loads the local user list; harmless locally, could be lazy in a networked version.
- AppLogger writes to debug console/DevTools only; no file/remote sink, and logs are disabled outside debug builds.

## 17. Future Evolution

1. Replace local auth with a real backend (JWT/OAuth), server-side RBAC, encrypted session storage, stronger KDF.
2. Persist products/users in a real database; remove session overlay.
3. Add persisted audit log + in-app log viewer; structured JSON logging.
4. Restrict Admin creation, invite flow, password reset/change, profile editing.
5. Add automated RBAC/logger test coverage and CI workflow.
