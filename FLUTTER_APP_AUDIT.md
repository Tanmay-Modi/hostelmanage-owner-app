# Flutter App Audit — Hostel Manage Owner App

`C:\wamp64\www\hms\pg-owner-app` — audited 2026-12-14, ahead of a planned UI/UX reimplementation
to match an approved HTML design prototype.

> **Important context discovered during this audit:** this app is **already mid-way through a
> visual redesign** to match a design prototype called "Hostel Manage iOS Premium" (warm
> terracotta palette). `git log` shows an explicit sequence of redesign commits:
> `7e35ca4 Redesign phase 1: new design tokens, Nunito font, dark mode` →
> `cebc67c Redesign phase 2: rebuild shared components` →
> `f537dfb Redesign phase 3: 5-tab navigation` →
> `c019cea Redesign phase 4: restyle remaining screens, swap icon set app-wide` →
> `83be4d2 Rebuild Dashboard, Tenants, and Tenant detail to actually match prototype` →
> `4c081a8 Switch Dashboard body to eager Column rendering`.
> So: the design system (`AppTheme`/`AppColors`), navigation shell, and a handful of flagship
> screens (Dashboard, Phone Login/OTP/Register/Splash, Tenants, Tenant Detail) already match (or
> are very close to) the new look. Many other screens still use the **old pre-redesign style**
> (plain `AppBar`, `Colors.indigo`, no Lucide icons, no `AppColors`/`AppShadows`) — see §11.
> Treat this less as "before" and more as "redesign in progress, finish the rest consistently."

---

## 1. Architecture overview

**Folder structure (`lib/`)**

```
lib/
  app/              app.dart (MaterialApp root), routes.dart (named-route table)
  core/
    network/        api_client.dart, api_config.dart, api_exception.dart
    providers/      riverpod providers: auth_providers, data_providers,
                     property_providers, staff_providers, theme_providers
    repositories/    ~35 repository classes, one per API domain
    storage/        session_storage.dart (owner), staff_session_storage.dart
    theme/          app_theme.dart (AppColors/AppColorsDark/AppSpacing/AppRadius/
                     AppShadows/AppTheme)
  data/
    models/         ~30 plain Dart model classes (fromJson/toJson)
  features/         one folder per domain, each with screens/ (and
                     occasionally widgets/) — ~45 feature folders
  shared/
    utils/          error_message.dart, iterable_extensions.dart
    widgets/        ~16 reusable widgets (see §3)
  main.dart
```

**State management:** `flutter_riverpod` (^2.6.1) throughout — `Provider`, `FutureProvider`
(mostly `.autoDispose`), `StateNotifierProvider`. No `setState`-only screens for data; local
ephemeral UI state (form loading flags, tab index) still uses `StatefulWidget`/`setState`
alongside `ConsumerStatefulWidget` for the Riverpod-backed parts. No Bloc/GetX/Provider-package.

**Routing:** Flutter's classic **named routes** via `MaterialApp.routes` (`lib/app/routes.dart`),
not go_router / Navigator 2.0. `AppRoutes` holds a static `GlobalKey<NavigatorState> navigatorKey`
so `SessionController`/`StaffSessionController` can force-navigate to the login screen from
outside the widget tree (e.g. from a 401 interceptor). Only 8 routes are registered this way
(splash, login, otp-verify, register, shell, staff-login, staff-otp-verify, staff-home); every
other in-app screen is pushed ad hoc with `Navigator.of(context).push(MaterialPageRoute(...))`
from wherever it's launched (e.g. dashboard quick actions, list rows). There is no central route
map for feature screens — **a full UI rework can freely replace per-screen navigation without
having to touch a routes file**, except for the 8 named routes above.

---

## 2. Existing screens inventory

Path prefix `lib/features/` omitted below. One line each: what it shows / its main
provider-or-repository dependency.

| Screen | Path | Purpose / depends on |
|---|---|---|
| SplashScreen | `splash/screens/splash_screen.dart` | Boot screen; reads `sessionControllerProvider` + `staffTokenPresentProvider` to route to shell/login/staff-home |
| PhoneLoginScreen | `auth/screens/phone_login_screen.dart` | Owner phone+OTP request, WhatsApp/SMS channel picker → `otpAuthRepositoryProvider` |
| OtpVerifyScreen | `auth/screens/otp_verify_screen.dart` | 6-digit OTP entry/resend → `otpAuthRepositoryProvider.verifyOtp`, sets `sessionControllerProvider` |
| RegisterScreen | `auth/screens/register_screen.dart` | New-owner self-registration (hostel + category) → `otpAuthRepositoryProvider.register/fetchCategories` |
| OwnerShell | `shell/screens/owner_shell.dart` | Bottom-nav shell hosting the 5 main tabs (IndexedStack) |
| DashboardScreen | `dashboard/screens/dashboard_screen.dart` | Home tab: property switcher, month revenue hero, occupancy/free-bed stats, quick actions, "needs attention", trend chart — aggregates ~8 providers |
| TenantsScreen | `tenants/screens/tenants_screen.dart` | Tenant list/search/filter → `tenantsProvider` |
| AddEditTenantScreen | `tenants/screens/add_edit_tenant_screen.dart` | Create/edit tenant form → `tenantRepositoryProvider` |
| TenantDetailScreen | `tenants/screens/tenant_detail_screen.dart` | Single tenant profile, KYC/payments/room info |
| PaymentsScreen | `payments/screens/payments_screen.dart` | Payment list w/ status filters → `paymentsProvider` |
| PaymentDetailScreen | `payments/screens/payment_detail_screen.dart` | Single payment/receipt view |
| RecordPaymentScreen | `payments/screens/record_payment_screen.dart` | Manual payment entry form → `paymentRepositoryProvider` |
| OperationsHubScreen | `operations/screens/operations_hub_screen.dart` | Grid hub linking to Rooms/Beds/Floors/Complaints/Gate Pass/etc. |
| MoreHubScreen | `more/screens/more_hub_screen.dart` | Grid hub linking to Settings/Staff/Reports/Subscription/Profile/etc. |
| RoomsScreen / RoomDetailScreen / RoomFormDialog | `rooms/screens/*.dart` | Room CRUD + detail → `roomRepositoryProvider` |
| BedsScreen / BedDetailScreen / BedCreateFormScreen / BedEditFormScreen / BedBulkCreateFormScreen | `beds/screens/*.dart` | Bed inventory CRUD, bulk-create → `bedRepositoryProvider` |
| FloorsScreen / FloorFormScreen | `floors/screens/*.dart` | Floor CRUD → `floorRepositoryProvider`/`floorAmenityRepositoryProvider` |
| ComplaintsScreen / ComplaintDetailScreen | `complaints/screens/*.dart` | Tenant complaint list/detail → `complaintRepositoryProvider` |
| GatePassesScreen / GatePassDetailScreen | `gate_pass/screens/*.dart` | Owner-side gate pass list/detail → `gatePassRepositoryProvider` |
| KycScreen / KycDetailScreen | `kyc/screens/*.dart` | Tenant KYC document review → `kycRepositoryProvider` |
| MoveOutsScreen | `move_out/screens/move_outs_screen.dart` | Pending move-out requests → `moveOutRepositoryProvider` |
| RoomTransferRequestsScreen | `room_transfer/screens/room_transfer_requests_screen.dart` | Room transfer approvals → `roomTransferRepositoryProvider` |
| VisitorRequestsScreen / VisitorRequestDetailScreen | `visitor_requests/screens/*.dart` | Visitor request approvals → `visitorRequestRepositoryProvider` |
| BookVisitsScreen / BookVisitFormScreen | `book_visit/screens/*.dart` | Prospective-tenant visit bookings → `visitBookingRepositoryProvider` |
| BookingRequestsScreen | `bookings/screens/booking_requests_screen.dart` | Room booking requests → `bookingRepositoryProvider` |
| DepositsScreen / RecordDepositScreen | `deposits/screens/*.dart` | Security deposit tracking → `depositRepositoryProvider` |
| InvoicesScreen / CreateInvoiceScreen | `invoices/screens/*.dart` | Invoice list/create → `invoiceRepositoryProvider` |
| PaymentVerificationsScreen | `payment_verification/screens/payment_verifications_screen.dart` | Owner verifies tenant-submitted payment proofs → `paymentVerificationRepositoryProvider` |
| NoticesScreen / NoticeFormScreen | `notices/screens/*.dart` | Hostel notices/announcements → `noticeRepositoryProvider` |
| NotificationsScreen | `notifications/screens/notifications_screen.dart` | Push/in-app notification feed → `notificationRepositoryProvider` |
| HostelRulesScreen / HostelRuleFormScreen | `hostel_rules/screens/*.dart` | House rules CRUD → `hostelRuleRepositoryProvider` |
| FoodMenuScreen / FoodMenuFormScreen | `food_menu/screens/*.dart` | Mess/food menu CRUD → `foodMenuRepositoryProvider` |
| GalleryScreen | `gallery/screens/gallery_screen.dart` | Property photo gallery → `galleryRepositoryProvider` |
| ReviewsScreen | `reviews/screens/reviews_screen.dart` | Tenant reviews list → `reviewRepositoryProvider` |
| ReportsScreen | `reports/screens/reports_screen.dart` | Revenue/occupancy report charts → `reportRepositoryProvider` |
| CalendarScreen | `calendar/screens/calendar_screen.dart` | Combined events calendar → `calendarRepositoryProvider` |
| AcMetersScreen / AcMeterFormScreen | `ac_meters/screens/*.dart` | AC electricity meter readings/billing → `acMeterRepositoryProvider` |
| AttendanceScreen / AttendanceFormScreen | `attendance/screens/*.dart` | Staff attendance log → `attendanceRepositoryProvider` |
| LeaveRequestsScreen | `leave/screens/leave_requests_screen.dart` | Staff/tenant leave requests → `leaveRepositoryProvider` |
| LeaveBalancesScreen | `leave_balances/screens/leave_balances_screen.dart` | Staff leave balance view → `leaveBalanceRepositoryProvider` |
| StaffScreen / StaffFormScreen | `staff/screens/staff_screen.dart`, `staff_form_screen.dart` | Owner-side staff member CRUD → `staffRepositoryProvider` |
| StaffLoginScreen / StaffOtpVerifyScreen / StaffHomeScreen | `staff/screens/staff_login_screen.dart`, `staff_otp_verify_screen.dart`, `staff_home_screen.dart` | Separate Staff-mode auth + home (gate-pass scanning) → `staffAuthRepositoryProvider`/`staffSessionControllerProvider` |
| QrScannerScreen / GatePassScanResultScreen | `staff/screens/qr_scanner_screen.dart`, `gate_pass_scan_result_screen.dart` | Staff scans tenant/visitor QR gate pass → `gatePassScanRepositoryProvider` (staff token) |
| SupportTicketsScreen / SupportTicketDetailScreen / SupportTicketFormScreen | `support_tickets/screens/*.dart` | Owner support tickets to platform → `supportTicketRepositoryProvider` |
| SubscriptionScreen | `subscription/screens/subscription_screen.dart` | Owner's plan/billing status → `subscriptionRepositoryProvider` |
| SettingsScreen + 7 sub-settings screens | `settings/screens/*.dart` | Bank/email/GST/localization/payment-methods/razorpay/SMS/WhatsApp settings → `settingsRepositoryProvider` |
| ProfileScreen / EditProfileScreen | `profile/screens/*.dart` | Owner profile view/edit → `profileRepositoryProvider` |
| HostelsScreen | `properties/screens/hostels_screen.dart` | Multi-property switcher/list → `myPropertiesProvider`/`activePropertyControllerProvider` |
| SearchScreen | `search/screens/search_screen.dart` | Global search across tenants/rooms/etc. → `searchRepositoryProvider` |

Total distinct screen widgets: **~60** (counting every `*Screen`/dialog file under
`lib/features/**/screens`). `grep -c "class.*Screen"` across `lib/features` counts **137**
matches, but that figure double-counts private helper/state classes named `*Screen` inside the
same files (e.g. `_PhoneLoginScreenState`) — the screen inventory above is the de-duplicated,
file-based count and is the more reliable number for planning new-design replacement work.

---

## 3. Reusable widgets inventory

`lib/shared/widgets/`:

| Widget | File | Purpose |
|---|---|---|
| `AppListCard`, `AppListIcon` | `app_list_card.dart` | Card-style list row (replaces bare `ListTile`) + tinted circular icon leading |
| `AppFormScaffold` | `app_form_scaffold.dart` | Common scaffold wrapper for form screens |
| `AuthHeroHeader` | `auth_hero_header.dart` | Colored hero header used on login/register/splash |
| `AvatarCircle` | `avatar_circle.dart` | Circular initials/photo avatar |
| `BedOccupancyGrid` | `bed_occupancy_grid.dart` | Visual grid of bed occupancy states |
| `ConfirmDelete` (helper) | `confirm_delete.dart` | Confirmation dialog before destructive actions |
| `EmptyState` | `empty_state.dart` | "Nothing here" placeholder |
| `FadeInItem` | `fade_in_item.dart` | Staggered fade/slide-in entrance animation wrapper for list items |
| `FilterChips` | `filter_chips.dart` | Chip-based filter row |
| `IconTile`, `TileColor` enum | `icon_tile.dart` | Tinted rounded icon tile (quick actions, needs-attention) |
| `ReceiptCard` | `receipt_card.dart` | Payment/receipt summary card |
| `SegmentedControl`, `SegmentedOption` | `segmented_control.dart` | iOS-style segmented toggle (used in dashboard trend chart) |
| `StatTile` | `stat_tile.dart` | Generic stat/metric tile |
| `StatusChip` | `status_chip.dart` | Colored status pill (uses semantic AppColors) |
| `SwipeableRow` | `swipeable_row.dart` | Swipe-to-reveal-actions row (likely wraps `flutter_slidable`) |
| `TrendChart`, `ChartBucket`, `RevenueExpenseBarChart`, `TrendLineChart` | `trend_chart.dart` | Custom-painted bar/line charts for dashboard/reports |

Other shared, non-widget code: `shared/utils/error_message.dart` (`friendlyErrorMessage()` —
central API-error-to-user-message mapper, used everywhere) and
`shared/utils/iterable_extensions.dart`.

Also `features/dashboard/widgets/quick_action_card.dart` — a feature-local widget, not in
`shared/`.

These are the primary candidates to be swapped for new design-system components; all already
consume `AppColors`/`AppSpacing`/`AppRadius`/`AppShadows` tokens rather than hardcoded values, so
redesigning them centrally should propagate automatically to every screen that uses them.

---

## 4. Theming

Single source of truth: **`lib/core/theme/app_theme.dart`**.

- `AppColors` (light) / `AppColorsDark` (dark) — full semantic palette: primary/primaryDark/
  primarySoft/primaryBtn, neutral scale (background/surface/surface2/sunken/border/hairline/
  textPrimary/textSecondary/textTertiary), status colors (success/warning/danger/info + "Soft"
  tints), and a set of named tint colors (peach, butter, mint, sky, blush, lilac, violet, teal,
  blue) used for icon tiles/categories/avatars.
- `AppSpacing` (xs/sm/md/lg/xl, 8px scale), `AppRadius` (xs→xxl + `pill`), `AppShadows` (card/
  raised/modal — soft colored shadows, no hard borders) — all referenced by name throughout
  screens/widgets rather than literal values (though plenty of screens still also use inline
  `TextStyle(...)` literals for one-off text — see §11).
- `kTabularNums` — shared `TextStyle` for tabular-figure numbers (amounts/counts).
- `AppTheme.lightTheme` / `AppTheme.darkTheme` build a full Material 3 `ThemeData`: custom
  `pageTransitionsTheme` (`_FadeSlidePageTransitionsBuilder`, fade+slide-up), `textTheme` built on
  **Google Fonts "Nunito"** (`google_fonts` package, loaded at runtime, not bundled as an asset),
  `appBarTheme` (flat, no elevation, background-colored), `cardTheme`, `inputDecorationTheme`
  (filled, pill/rounded borders), `elevatedButtonTheme`/`outlinedButtonTheme`/`textButtonTheme`
  (all pill-shaped, 54px min height), `chipTheme`, `dividerTheme`, `switchTheme`.
- A `ThemeExtension` (`_ThemeColors`, private) registers a brightness-aware color bundle on
  `ThemeData.extensions`, though most call sites use static `AppColors.*` directly rather than
  `Theme.of(context).extension<...>()`.
- **Dark mode: supported** — `themeModeProvider` (`lib/core/providers/theme_providers.dart`,
  Riverpod `StateNotifier`/similar) drives `MaterialApp.themeMode`, read in `HostelManageOwnerApp`
  (`lib/app/app.dart`).
- Icon set: **`flutter_lucide`** (Lucide icons) is the icon family used by redesigned screens
  (`LucideIcons.*`); older, not-yet-redesigned screens still use plain Material `Icons.*`.
- A custom `_NoStretchScrollBehavior` in `lib/app/app.dart` disables Android's stretch-overscroll
  glow — documented as a workaround for an Impeller/Vulkan layout bug on at least one test device;
  **do not remove this during the redesign** without re-verifying on that device class.

---

## 5. Navigation structure

- **Bottom nav / tab bar:** custom-built (not Flutter's `BottomNavigationBar`/`NavigationBar`) in
  `lib/features/shell/screens/owner_shell.dart` (`OwnerShell`, a `StatefulWidget`). Body is an
  `IndexedStack` of 5 const screens (Dashboard/Tenants/Payments/OperationsHub/MoreHub) so each
  tab's scroll position/state persists across switches. The nav bar itself is a manually built
  floating pill `Container` (rounded `AppRadius.xxl`, `AppShadows.raised`) with 5 `InkWell` tap
  targets, `AnimatedDefaultTextStyle` for the label color transition, Lucide icons — already
  matches the new design's "floating pill tab bar" look.
- **Screen transitions:** `MaterialApp.routes` handles only the 8 top-level named routes (see
  §1); the custom `_FadeSlidePageTransitionsBuilder` in `app_theme.dart` makes those (and any
  `MaterialPageRoute` push, since it's wired into `PageTransitionsTheme`) fade+slide-up instead of
  the default platform transition.
- Within a tab, screens are pushed with ad hoc `Navigator.push(MaterialPageRoute(...))` calls
  directly in the calling screen (dashboard quick actions/needs-attention tiles, hub screens,
  list-row taps) — there is no declarative route table for these, so a visual overhaul does not
  need to touch any central navigation config for 95% of screens, only `owner_shell.dart` itself
  if the tab bar's look changes.
- Property switching (`HostelsScreen`) is a push, not a route/tab; `activePropertyControllerProvider`
  (in `core/providers/property_providers.dart`) holds the selected property id app-wide.

---

## 6. Auth & OTP flow

**Owner flow:**
1. `PhoneLoginScreen` (`features/auth/screens/phone_login_screen.dart`) — phone input, WhatsApp/
   SMS channel toggle → `OtpAuthRepository.requestOtp(phone, channel)` (`POST /pg/auth/otp/request`,
   form-urlencoded body).
2. `OtpVerifyScreen` (`otp_verify_screen.dart`) — 6-digit code entry → `OtpAuthRepository.verifyOtp`
   (`POST /pg/auth/otp/verify`) returns `(token, OwnerSession)`; calls
   `sessionControllerProvider.setAuthenticated(token, session)`, which persists via
   `SessionStorage` (`flutter_secure_storage`-backed, `core/storage/session_storage.dart`) and
   flips `AuthStatus` to `authenticated`.
3. `RegisterScreen` (`register_screen.dart`) — new-owner self-registration (name/email/phone +
   hostel name/category/address) → `OtpAuthRepository.register(...)` + `fetchCategories()`
   (`GET /pg/auth/register/categories`); registration does **not** log the user in — it hands
   back to the OTP flow to actually verify the phone and sign in.
4. `SplashScreen` reads `sessionControllerProvider` (which, on boot, re-validates the stored
   token by calling `listMyProperties()` as a proxy "am I still valid" check — see
   `SessionController._bootstrap()` in `core/providers/auth_providers.dart`) and routes to
   `OwnerShell`, `PhoneLoginScreen`, or an offline/retry state (`AuthStatus.offline`) accordingly.
5. 401s from any authenticated API call globally trigger `SessionController.logout()` via
   `ApiClient.onUnauthorized`, force-navigating to login through `AppRoutes.navigatorKey` (no
   `BuildContext` needed, so this fires even from a background provider).

**Staff flow (separate, parallel system — gate-pass scanning only):**
- `StaffLoginScreen` → `StaffAuthRepository.requestOtp` → `StaffOtpVerifyScreen` →
  `StaffAuthRepository.verifyOtp` → `StaffSessionController.setAuthenticated`, persisted via
  `StaffSessionStorage` (`core/storage/staff_session_storage.dart`).
- Staff mode uses its **own** `ApiClient` instance (`staffApiClientProvider`) with its own token
  and its own `onUnauthorized` handler, kept fully independent from the owner's `apiClientProvider`
  so a 401 in one mode never signs the other mode out (explicitly commented in
  `core/providers/staff_providers.dart`).
- No bootstrap re-validation call for staff (no `/api/staff/me`); a stored token is trusted until
  a real 401 occurs on a scan/check-in call.
- `StaffHomeScreen` → `QrScannerScreen` (uses `mobile_scanner`) → `GatePassScanResultScreen`, via
  `GatePassScanRepository` (staff-scoped) vs. `OwnerGatePassScanRepository` (owner-scoped, used
  from the owner-side Gate Pass screens).

Files: `lib/features/auth/screens/*`, `lib/features/staff/screens/staff_login_screen.dart`,
`staff_otp_verify_screen.dart`, `staff_home_screen.dart`; repositories
`core/repositories/otp_auth_repository.dart`, `staff_auth_repository.dart`; providers
`core/providers/auth_providers.dart`, `staff_providers.dart`; storage
`core/storage/session_storage.dart`, `staff_session_storage.dart`.

---

## 7. API/service layer

- **HTTP client:** `dio` (^5.10.0), wrapped by a single `ApiClient`
  (`lib/core/network/api_client.dart`). Knows the backend's response envelope
  (`{success, message?, data, pagination?}`), auto-attaches `Authorization: Bearer <token>` via
  an interceptor (token supplied by a `tokenProvider` closure — different one per owner vs. staff
  client), logs requests/responses/errors in debug mode, and maps `DioException` → a typed
  `ApiException` (`api_exception.dart`) with `message`, `statusCode`, `code`, and field-level
  validation `errors` map. A global `onUnauthorized` callback fires on any 401 (see §6).
- **Base URL:** `lib/core/network/api_config.dart` — defaults to the **live backend**
  `https://hostelmanage.in/api`, overridable via `--dart-define=API_BASE_URL=...` for local dev
  against the Symfony backend in `HMS-admin` (paired with `adb reverse tcp:8000 tcp:8000` for a
  physical Android device per the code comment).
- **Repository pattern:** one class per domain in `lib/core/repositories/` (~35 files, listed
  below), each constructed with the shared `ApiClient` and exposing typed methods
  (`list()`, `create(...)`, `update(...)`, etc.) that return/accept the `data/models/*` classes.
  Wired to Riverpod via `Provider<XRepository>` + `FutureProvider` combos in
  `core/providers/data_providers.dart` (the big aggregator — 260 lines, one `Provider`/
  `FutureProvider` pair per domain) plus `property_providers.dart`, `auth_providers.dart`,
  `staff_providers.dart`.

| Repository file | Domain |
|---|---|
| `tenant_repository.dart` | Tenants CRUD |
| `room_repository.dart` | Rooms CRUD |
| `bed_repository.dart` | Beds CRUD/bulk-create, availability |
| `floor_repository.dart`, `floor_amenity_repository.dart` | Floors + floor amenities |
| `payment_repository.dart` | Rent payments list/record |
| `payment_verification_repository.dart` | Owner verification of tenant-submitted payment proofs |
| `invoice_repository.dart` | Invoices |
| `deposit_repository.dart` | Security deposits |
| `gate_pass_repository.dart` | Owner-side gate pass list/detail |
| `gate_pass_scan_repository.dart`, `gate_pass_scan_source.dart`, `owner_gate_pass_scan_repository.dart` | Staff QR scan verification + owner-side scan records |
| `kyc_repository.dart` | Tenant KYC document review |
| `complaint_repository.dart` | Complaints |
| `move_out_repository.dart` | Move-out requests |
| `room_transfer_repository.dart` | Room transfer requests |
| `visitor_request_repository.dart` | Visitor approval requests |
| `visit_booking_repository.dart` | Prospective-tenant visit bookings |
| `booking_repository.dart` | Room booking requests |
| `notice_repository.dart` | Notices/announcements |
| `notification_repository.dart` | In-app/push notifications + unread count |
| `hostel_rule_repository.dart` | House rules |
| `food_menu_repository.dart` | Mess/food menu |
| `gallery_repository.dart` | Property photo gallery |
| `review_repository.dart` | Tenant reviews |
| `report_repository.dart` | Revenue/occupancy report summaries + chart data |
| `calendar_repository.dart` | Combined calendar events |
| `ac_meter_repository.dart` | AC electricity meters/billing |
| `attendance_repository.dart` | Staff attendance |
| `leave_repository.dart`, `leave_balance_repository.dart` | Leave requests/balances |
| `staff_repository.dart` | Owner-managed staff members CRUD |
| `staff_auth_repository.dart` | Staff OTP login |
| `otp_auth_repository.dart` | Owner OTP login + self-registration |
| `property_repository.dart` | Owner's properties (list/switch) |
| `profile_repository.dart` | Owner profile |
| `settings_repository.dart` | Hostel settings (bank/email/GST/localization/payment methods/Razorpay/SMS/WhatsApp) |
| `subscription_repository.dart` | Owner subscription/plan status |
| `support_ticket_repository.dart` | Support tickets to platform |
| `search_repository.dart` | Global search |

**Backend:** PHP Symfony app at `HMS-admin` (sibling project), JWT-secured, mounted under
`/api/pg/*` for this app specifically (admin panel uses a separate `/api/admin/*` auth).

---

## 8. Data models

All under `lib/data/models/`, one file per model, plain Dart classes with `fromJson`/`toJson`
(no code-gen/freezed/json_serializable dependency in pubspec — all hand-written):

`ac_meter.dart`, `app_notification.dart`, `attendance_summary.dart`, `bed.dart`, `booking.dart`,
`calendar_event.dart`, `complaint.dart`, `deposit.dart`, `floor.dart`, `floor_amenity.dart`,
`food_menu_item.dart`, `gallery_image.dart`, `gate_pass.dart`, `gate_pass_scan_result.dart`,
`hostel_rule.dart`, `hostel_settings.dart`, `invoice.dart`, `kyc_document.dart`,
`leave_balance.dart`, `leave_request.dart`, `move_out_request.dart`, `notice.dart`,
`owner_profile.dart`, `owner_session.dart`, `payment.dart`, `payment_verification.dart`,
`property.dart`, `property_report.dart`, `review.dart`, `room.dart`,
`room_transfer_request.dart`, `search_result.dart`, `staff.dart`, `staff_session.dart`,
`subscription_status.dart`, `support_ticket.dart`, `tenant.dart`, `visit_booking.dart`,
`visitor_request.dart`.

Because these are plain data classes with no UI coupling, **model files are expected to be
untouched by a visual-only overhaul** — screens read fields off them, so field names/types are
the stable contract the new UI should bind to.

---

## 9. Dependencies (`pubspec.yaml`)

```
environment: sdk ^3.14.0

dependencies:
  flutter (sdk)
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^2.6.1      # state management
  dio: ^5.10.0                  # HTTP client
  flutter_secure_storage: ^10.3.1  # token/session persistence
  firebase_core: ^4.12.1        # push notifications (not yet wired — see §10)
  firebase_messaging: ^16.4.3
  firebase_core_platform_interface: ^8.0.0
  google_fonts: ^6.2.1          # Nunito font, loaded at runtime
  image_picker: ^1.2.4          # KYC docs / gallery / avatar uploads
  mobile_scanner: ^7.1.2        # staff QR gate-pass scanning
  flutter_slidable: ^5.2.0      # swipe-to-reveal row actions (SwipeableRow)
  flutter_lucide: ^1.91.0       # icon set used by redesigned screens
  url_launcher: ^6.3.3

dev_dependencies:
  flutter_test (sdk)
  flutter_launcher_icons: ^0.14.4   # app icon generation (assets/icon/icon.png)
  flutter_lints: ^6.0.0
  flutter_native_splash: ^2.4.8     # native splash screen (flutter_native_splash.yaml at repo root)
```

Animation/UI-relevant flags:
- **No dedicated animation package** (no `flutter_animate`/`lottie`/`rive`) — entrance animations
  (`FadeInItem`) and page transitions (`_FadeSlidePageTransitionsBuilder`) are hand-rolled with
  core Flutter `AnimatedContainer`/`AnimationController`/`Tween`/`CurvedAnimation`. A redesign
  that wants richer motion will either keep hand-rolling it or need to add a package.
  **No SVG package** (no `flutter_svg`) — icons are purely `flutter_lucide` (font/IconData-based,
  not vector assets), so any new design asset delivered as `.svg` will need either a package add
  or conversion to PNG/icon-font.
- `google_fonts` fetches the Nunito font at runtime (not bundled in `assets/fonts/`) — fine for
  normal connectivity but means first-run offline users briefly see the fallback system font; if
  the redesign specifies a different display font, swap the `GoogleFonts.nunito*` calls in
  `app_theme.dart`.
- `image_picker` and `mobile_scanner` are capability dependencies (camera/gallery/QR), not
  styling-related — keep as-is.

---

## 10. Known constraints (README / code comments / build quirks)

From `README.md`:
- Standalone app, separate from the tenant-facing `pg-management-app`.
- Consumes the existing `/api/pg/*` JWT-secured API in the `HMS-admin` Symfony backend — **do not
  change API contracts from this app**; it's a pure consumer.
- Package ID: `in.hostelmanage.owner`. Auth is phone+OTP only — **no password login exists for PG
  owners** (don't introduce a password field during the redesign).
- **Firebase push notifications are intentionally not yet wired up** — `google-services.json` /
  `GoogleService-Info.plist` are missing because the Android/iOS apps aren't registered under the
  `hostelmanage-16923` Firebase project yet (noted both in README and a comment in `main.dart`).
  `firebase_core`/`firebase_messaging` are dependencies but unused at runtime currently — don't
  assume push works end-to-end when redesigning notification-related UI.

From code comments (load-bearing, don't regress these during the overhaul):
- `lib/app/app.dart`: `_NoStretchScrollBehavior` disables Android's stretch-overscroll glow to
  work around an Impeller/Vulkan layout bug that otherwise leaves scrollables permanently blank —
  **keep this** unless re-verified fixed.
- `lib/core/network/api_client.dart` / `otp_auth_repository.dart`: the PG OTP endpoints require
  **form-urlencoded**, not JSON, POST bodies (`Options(contentType: Headers.formUrlEncodedContentType)`)
  — `ApiClient`'s default content-type is JSON, so any new/replacement auth UI must keep using
  this explicit override or the backend silently receives empty fields with no client-visible
  error.
- `lib/core/providers/auth_providers.dart`: there's no dedicated `/api/pg/me` endpoint — session
  validity on cold start is (ab)checked by calling `listMyProperties()`; a request-level failure
  (network/timeout/5xx) is deliberately treated differently (`AuthStatus.offline`, token kept)
  from a genuine 401 (token cleared) — don't collapse this distinction when touching the splash
  screen's state handling.
- `lib/core/providers/staff_providers.dart`: owner and staff sessions/API clients are
  deliberately fully separate so a 401 in one mode never logs the other mode out — preserve this
  separation if screens are merged/restyled.
- `lib/features/dashboard/screens/dashboard_screen.dart` currently contains leftover debug
  instrumentation (`debugDumpRenderTree()` + `debugPrint('DASH_DUMP2: ...')` in
  `build()`, added by the `4c081a8` commit while chasing a layout issue) — **should be removed**
  as part of any dashboard rework; it's debug-only noise, not a feature.

From `analysis_options.yaml`: standard `flutter_lints` set, nothing project-specific
tightened/loosened — no custom lint constraints to worry about.

No `.env`/`app.env` file exists in this Flutter project (that pattern belongs to the PHP backend);
Flutter-side environment config is just the `--dart-define=API_BASE_URL=...` override described in
§7, plus the unrelated auto-generated `ios/Flutter/ephemeral/flutter_native_integration.env` /
`macos/.../flutter_native_integration.env` (Flutter tooling artifacts, not app config).

---

## 11. Redesign-in-progress inconsistency (new, not in the original 10-point ask, but critical for planning)

Of the ~137 screen-adjacent classes, a `grep` for `flutter_lucide`/`LucideIcons` usage shows the
redesign has **not yet reached every screen**. Example already found: `StaffLoginScreen`
(`features/staff/screens/staff_login_screen.dart`) still uses a plain `AppBar`, a raw
`Icon(LucideIcons.scan_line, size: 56, color: Colors.indigo)` (hardcoded `Colors.indigo`, not an
`AppColors` token), and no card/shadow treatment — contrast this with `PhoneLoginScreen` in the
same `auth`-equivalent flow, which fully uses `AuthHeroHeader`, `AppColors`, pill buttons, and
Lucide icons throughout. **Recommendation:** before starting new design-prototype work, do a
quick per-screen pass (grep each `features/**/screens/*.dart` for `Colors\.` literals and absence
of `flutter_lucide` import) to build a definitive "already redesigned vs. still legacy-styled"
list, since the two can't be visually distinguished from the folder structure alone.
