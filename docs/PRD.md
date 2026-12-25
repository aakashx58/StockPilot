# StockPilot — Product Requirements Document (PRD)

| Field | Value |
|---|---|
| Product | StockPilot |
| Version | 1.0 |
| Date | 2026-12-25 |
| Status | Implemented (Flutter mobile/desktop/web app) |
| Platform | Flutter 3.50.3 / Dart 3.14.3 (Android emulator verified, responsive across phone/tablet/desktop) |
| Related docs | [Architecture](ARCHITECTURE.md) |

---

## 1. Overview

**StockPilot** is a product catalogue, user and role management console. It ships as a single Flutter application with two role-based experiences:

- **Admin app** — full catalogue management (create, edit, delete, adjust stock) plus user administration (create, edit, delete, change role).
- **User app** — read-only catalogue browsing (search, filter, view product details).

Authentication is local to the device (`shared_preferences`); product data comes from the [dummyjson](https://dummyjson.com/docs/products) API. The app is reachable on phones, tablets, landscape and desktop widths with light and dark themes.

## 2. Problem Statement & Goals

Previously the app was an undifferentiated admin console: every registered account had full access to users and products, and there was no way to separate a read-only shopper/team-member experience from an administrator one. StockPilot introduces role-based access control (RBAC), a default account per role, and operational logging.

### Goals

| ID | Goal |
|---|---|
| G1 | Support two roles — **Admin** and **User** — in one app with clearly different capabilities. |
| G2 | Enforce RBAC at every layer: router guard, UI visibility, action dispatch, and repository invariants. |
| G3 | Keep local authentication safe-by-default (salted password hashes, generic login errors, no secrets in logs). |
| G4 | Seed one working account per role on first launch so both experiences are usable out of the box. |
| G5 | Provide a complete product catalogue flow: search, category filter, infinite pagination, detail view, and admin CRUD + stock adjustment. |
| G6 | Provide user administration with role management and lockout protections (self-delete, self-role change, last-admin rules). |
| G7 | Remain responsive and readable from 320 px phones to 1440 px desktops. |
| G8 | Add lightweight app-wide logging for auth, RBAC, user and product operations. |

### Non-Goals

- No remote backend, multi-device sync or server-side authorization (all auth and RBAC enforcement is client-side on local data).
- No audit-log UI, password reset/email verification, or invite-only onboarding.
- Product mutations are not persisted across app restarts (dummyjson simulates writes; the app keeps a session overlay).

## 3. Personas & Roles

| Persona | Role | Description |
|---|---|---|
| Store / operations manager | **Admin** | Manages the catalogue and team accounts. Full access to Products, Users, product CRUD, stock, and role assignment. |
| Team member / viewer | **User** | Needs to look up products, prices, stock and descriptions without changing anything. |

### 3.1 Permission Matrix

| Capability | Admin | User |
|---|:---:|:---:|
| Register an account | ✓ (choose Admin or User) | ✓ (choose Admin or User) |
| Sign in / sign out | ✓ | ✓ |
| Restore existing session on launch | ✓ | ✓ |
| Browse, search, filter products | ✓ | ✓ |
| View product detail | ✓ | ✓ |
| Add product | ✓ | ✗ |
| Edit product | ✓ | ✗ |
| Delete product | ✓ | ✗ |
| Adjust stock | ✓ | ✗ |
| See Users tab | ✓ | ✗ |
| View registered users | ✓ | ✗ |
| Add / edit users | ✓ | ✗ |
| Change another user's role | ✓ | ✗ |
| Change own role | ✗ (blocked) | ✗ |
| Delete own account | ✗ (blocked) | ✗ |
| Delete/demote the last admin | ✗ (blocked) | ✗ |

### 3.2 Default Accounts

Seeded once on first launch (each guarded by a preference flag so later edits/deletions are not undone):

| Role | Name | Email | Password |
|---|---|---|---|
| Admin | Admin | `admin@gmail.com` | `password@123` |
| User | User | `user@gmail.com` | `password@123` |

New registrations default to **User**; an Admin can promote/demote other accounts from the Users screen.

## 4. Functional Requirements

### 4.1 Authentication & Session

| ID | Requirement |
|---|---|
| AUTH-1 | **Register**: full name, email, password (min 6 chars), confirm password, and role selector (User default / Admin). On success, return to Login with email prefilled and Do **not** auto-login. |
| AUTH-2 | Registration email is trimmed and lowercased; duplicates fail with "An account with this email already exists". |
| AUTH-3 | **Login**: email is normalized (trim, case-insensitive); wrong email or password yields the same generic message: "Invalid email or password". |
| AUTH-4 | Successful login stores the session (`session_user_id`) and routes to `/products` or the originally requested safe path. |
| AUTH-5 | App launch dispatches `AuthStarted`; a valid stored session restores straight to the dashboard, otherwise the router sends the user to Login. |
| AUTH-6 | **Logout** (from the account menu, with confirmation) clears the session and returns to Login. |
| AUTH-7 | Passwords are never stored in plain text (salted SHA-256 with random salt per user). |
| AUTH-8 | Corrupt user storage must not lock the app out; it is treated as an empty user list. |

### 4.2 RBAC & Access Control

| ID | Requirement |
|---|---|
| RBAC-1 | Each account has a persisted role: `admin` or `user`. |
| RBAC-2 | Legacy accounts saved before RBAC (no `role` field) are treated as `admin` so existing users keep access. |
| RBAC-3 | Admin-only routes: `/users`, `/users/*`, `/products/new`, `/products/:id/edit`. A signed-in User hitting them is redirected to `/products`. |
| RBAC-4 | The redirect preserves a remembered `from` path only when the role may access it; otherwise it falls back to `/products`. |
| RBAC-5 | Non-admin UI hides the Users tab, Add product/Add user FABs, product card action menus, product detail Edit/Delete buttons, and stock Adjust action. |
| RBAC-6 | The product detail page and all browsing/search/filter features remain available to Users. |
| RBAC-7 | Router refresh triggers when session status, user id, or role changes, so a role change re-evaluates guards immediately. |
| RBAC-8 | An account cannot change its own role (role selector disabled; event sends no role change). |
| RBAC-9 | The repository rejects deleting or demoting the last remaining Admin with "At least one admin is required". |
| RBAC-10 | The UI prevents deleting your own account ("Can't delete yourself"). |
| RBAC-11 | Every blocked admin-only route attempt is logged with email, role and path (tag `rbac`). |

### 4.3 Products

| ID | Requirement |
|---|---|
| PROD-1 | Products tab lists products with title, image, brand/category, price, discount, rating, stock badge and optional "Local" badge. |
| PROD-2 | Infinite pagination (10 per page) auto-loads near the end and shows a retry footer if loading more fails. |
| PROD-3 | Search box (400 ms debounce) queries by text; clearing search restores the full list. |
| PROD-4 | Category chips filter by category; searching clears the category and picking a category clears the search. |
| PROD-5 | Pull-to-refresh reloads products; initial/loading skeleton, empty state and failure state with "Try again". |
| PROD-6 | Product detail shows image gallery, category/brand/local badges, title, price, discount, rating, stock, description and supports retry on load failure. |
| PROD-7 | **Admin only**: add product (`/products/new`), edit product (`/products/:id/edit`), delete product (confirmed, optimistic list update with progress), adjust stock (dialog → PATCH `stock`). |
| PROD-8 | dummyjson does not persist writes, so created/edited/deleted products are overlaid in memory for the session and reflected across paging/search/category/refresh. |
| PROD-9 | Locally created products get unique ids ≥ 1,000,000 and are marked `isLocal`; subsequent edits remain in memory. |

### 4.4 Users

| ID | Requirement |
|---|---|
| USR-1 | Users tab (Admin only) lists accounts with avatar, name, role badge, "You" badge for the current account, email, join date, and search by name/email. |
| USR-2 | Add user via bottom sheet: name, email, password, role (default User). |
| USR-3 | Edit user via bottom sheet: name, email, optional new password (blank keeps current), role (disabled for your own account). |
| USR-4 | Delete user via popup menu + confirmation; disabled for the current account and blocked for the last Admin. |
| USR-5 | Email uniqueness is enforced case-insensitively. |
| USR-6 | After edits that affect the signed-in user, the auth session refreshes (name/email in the app bar). |
| USR-7 | Users screen shows the account's role as an Admin/User badge; the account menu shows email and role. |

### 4.5 Branding, UI & Logging

| ID | Requirement |
|---|---|
| UI-1 | App name/launcher label/MaterialApp title is **StockPilot**; login/register brand shows StockPilot with tagline "Catalogue & access manager". |
| UI-2 | Material 3 light/dark themes; consistent typography; text remains visible on all screens (theme text styles inherit colors; zero-size first frame does not break ScreenUtil scaling). |
| UI-3 | Responsive layouts: compact bottom navigation bar under 840 px width, navigation rail at ≥ 840 px; content padded and clamped across 320–1440 px. |
| UI-4 | Account menu shows current name, email + role, and Log out. |
| LOG-1 | App-wide logger prints `[D|I|W|E/tag] message` in debug builds and records to `dart:developer` (DevTools Logging). |
| LOG-2 | Tags: `auth`, `rbac`, `users`, `products`, `di`. Passwords/hashes are never logged. |
| LOG-3 | Logged events include session restore, login success/failure, registration success/failure, logout, blocked admin routes, user CRUD, product create/update/delete, stock updates, and seeded default accounts. |

## 5. Key User Flows

### 5.1 First Launch
1. `configureDependencies()` seeds `Admin` (`admin@gmail.com`) and `User` (`user@gmail.com`) if not already flagged.
2. App checks session → none → Login screen.
3. User signs in with either default account or registers a new account.

### 5.2 Register → Login → Dashboard
1. Login → "Create one" → Register.
2. Fill name, email, choose role (default User), password + confirm → Create account.
3. App returns to Login with email prefilled and snackbar "Account created! Please sign in."
4. Sign in → routed by guard to `/products` (or remembered path if allowed).

### 5.3 Admin Experience
- Login as `admin@gmail.com` → Products tab with Add product FAB and card action menus (Edit/Delete).
- Open a product → Adjust stock, Edit, Delete available.
- Switch to Users tab → add/edit/delete users, assign Admin/User roles. Own role selector and own delete are disabled; last admin is protected.
- Account menu → Log out.

### 5.4 User Experience
- Login as `user@gmail.com` → Products tab only, no FAB, no card action menu.
- Open product detail → read-only (no Adjust/Edit/Delete).
- Manually navigating to `/users`, `/products/new`, or `/products/:id/edit` redirects to `/products` and logs an `rbac` warning.
- Account menu → Log out.

### 5.5 Role Change & Lockout Prevention
- Admin edits another user → can switch role between User and Admin; change is saved and logged.
- Admin edits own account → role control disabled; password optional.
- Deleting or demoting the only Admin is rejected with "At least one admin is required".

## 6. Non-Functional Requirements

| Area | Requirement |
|---|---|
| Security | Salted SHA-256 password hashes; generic login error; no secrets in logs; role checks on routes and UI plus repository invariants. Note: local `shared_preferences` is not encrypted and SHA-256 is fast — acceptable for this local/demo scope, not for production auth. |
| Reliability | Corrupt storage tolerated; seed flags prevent resurrection of deleted accounts; last-admin guard; network errors mapped to user-facing messages. |
| Performance | Paginated loading (10/page), 400 ms debounced search, request-id guarding against stale search responses, cached network images, bounded ScreenUtil scaling (0.85–1.3). |
| Usability | Loading/empty/error states, confirmations for destructive actions, tooltips, visible text in light/dark themes, responsive navigation. |
| Maintainability | Feature-first structure, event-driven BLoC with Equatable states, DI via `get_it`, pure route guard function, analyzer clean aside from SDK `material.dart` deprecation infos. |
| Platforms | Android (verified on emulator), plus iOS/web/Windows project targets; Dart package `stockpilot`, application/bundle id `com.stockpilot.app`. |

## 7. Assumptions, Constraints & Out of Scope

- Authentication, users and sessions live entirely on the device; there is no server trust boundary. A user with device/file access could edit local data.
- Registration is open and allows choosing Admin; this is intentional for a local demo so both roles can be exercised. A production app should restrict Admin creation to existing Admins.
- Product writes are session-only because the public dummyjson API simulates mutations.
- Unit/widget tests exist from the original project; per current scope no new test cases are required for RBAC/logger. Manual verification uses the emulator and analyzer.

## 8. Acceptance Criteria (Summary)

1. Fresh install shows Login; seeded credentials work: `admin@gmail.com` / `password@123` (Admin) and `user@gmail.com` / `password@123` (User).
2. Registering with role User returns to Login with email prefilled and does not auto-login.
3. Admin sees Users tab, Add/Edit/Delete/Adjust actions; User does not, and direct admin URLs redirect to `/products`.
4. Admin can create/edit/delete users and change roles; own role is locked; deleting self is disabled; last admin cannot be deleted/demoted.
5. Product search/filter/paging/detail work for both roles; CRUD and stock updates work for Admin and stay visible during the session.
6. Login screen text/title/fields are visible; layouts do not overflow from 320 px to 1440 px.
7. Debug logs show `[I/auth]`, `[W/rbac]`, `[I/users]`, `[I/products]` entries; no passwords appear in logs.
8. `flutter analyze` reports only pre-existing `material.dart` deprecation info notices.

9. Cart is user‑only (shopper role); admin accounts cannot add to cart or checkout. Cart is reachable from a cart badge button in the app bar (user role only). Order history lives on its own **Orders** page at `/orders`, reachable from the bottom navigation bar (user role only). Admins see no cart or orders entry points.

10. Profile page hosts Theme mode switch, Terms & Conditions, Privacy Policy, About (v1.0.0), and Log out. No cart or theme toggle appears in the app bar; Cart appears as an app‑bar badge button for user accounts only.

11. A Notification page is available at `/notifications`, opened from the app‑bar badge for all roles; currently a placeholder showing “No notifications yet” but structured for future order‑confirmation/shipment‑update lists.

## 9. Future Roadmap

- Real backend with server-side auth/RBAC and persistent product/user storage.
- Strong password KDF (bcrypt/argon2) and encrypted local storage; session expiry.
- Restrict Admin creation (invite-only) and add password reset/change flows.
- Audit log screen backed by persisted events; structured log shipping.
- User profile page, avatars, pagination for users, localization, accessibility audit.
- Automated tests for RBAC route matrix, user role invariants, and logger calls.

## 10. Glossary

| Term | Meaning |
|---|---|
| RBAC | Role-Based Access Control — permissions derived from the account's role (`admin` / `user`). |
| BLoC | Business Logic Component — event-in/state-out state management used across the app. |
| Session overlay | In-memory record of product mutations layered over dummyjson responses for the current app session. |
| Seeded account | Default account created once on first launch for immediate use. |
