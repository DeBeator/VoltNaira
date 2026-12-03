# VoltNaira Fusion — Phase 0 Audit, Inventory & Redesign Plan

**Date:** 2026-12-03
**Baseline:** 29/29 unit tests passing (`flutter test`), `app-debug.apk` building cleanly (`Gradle 9.5.0`, `AGP 9.3.1`, `Kotlin 2.4.20`).

---

## 1. Existing Screen & View Inventory

| Existing File | Role | Current Implementation Status | Fusion Target Destination |
| :--- | :--- | :--- | :--- |
| `lib/main.dart` (`VoltNairaApp`) | App entrypoint, routes, `MultiProvider` | Working; boots straight to `/onboarding` or `/dashboard` | Add `/splash`, `/welcome`, `/reports`, `/savings`, `/maintenance`, `/settings`, `/devices`, `/device-detail`, `/telemetry-server` |
| `lib/home_screen.dart` | 5-tab shell (`Dashboard`, `Analytics`, `Installers`, `Profile`, `Health`) | Working; basic `NavigationBar` + `PageView` | Redesigned `FusionShellScreen`: **Home (0), Energy (1), Intelligence (2), Devices (3), Profile (4)** |
| `lib/features/auth/onboarding_screen.dart` | 3-slide welcome carousel | Working UI; skips welcome benefits/demo CTA | Redesigned **Splash** + **Welcome** + **12-step Onboarding & Configuration** |
| `lib/features/auth/login_screen.dart` | Email/password & Google login | **Mocked** auth (`is_logged_in=true`); empty "Forgot Password?" | Redesigned **Authentication** (Login, Registration, Password Reset, Verification UI) clearly labeled when backend auth is local/not configured |
| `lib/features/onboarding/theme_selection_screen.dart` | Light/Dark/System theme picker | Working | Integrated into Onboarding flow + Settings Appearance |
| `lib/features/auth/hardware_setup_screen.dart` | 3-step inverter/battery/tariff setup | Working; minimal validation | Redesigned **12-step Guided Energy Configuration** (skippable steps + estimate disclaimers + demo mode option) |
| `lib/views/dashboard_view.dart` | Main dashboard (1407 lines) | Working P0 math & Demo banner; monolithic file | Redesigned **Home Dashboard** (modular components + interactive animated `EnergyFlowDiagram`) |
| `lib/views/analytics_view.dart` | TTE gauge, Solar/Load chart, Year/All-Time charts (775 lines) | Working P0 chart filters & TTE; monolithic | Split into dedicated **Energy Screen** + **Analytics Screen** + **Savings Screen** |
| `lib/views/diagnostics_view.dart` | Health grid, dust alert, maintenance logbook (630 lines) | **Partially simulated** (`Thermal Risk: Normal` hardcoded, `SoC` shown as `Battery Health`, `"Book Cleaning"` is a SnackBar) | Redesigned **Diagnostics** (honest `Healthy`/`Attention`/`Critical`/`Unknown`/`Offline` states) + **Maintenance** workspace |
| `lib/views/installers_view.dart` | Search/filter mock installers + booking sheet (690 lines) | **Simulated** (`_mockInstallers`, mock Flutterwave escrow) | Redesigned **Installer Discovery** (explicit demo/placeholder notice where real directory isn't connected) |
| `lib/features/installers/installer_profile_screen.dart` | Installer details, reviews, WhatsApp/call/book | **Simulated** | Redesigned under Fusion system |
| `lib/features/installers/become_vendor_screen.dart` | 3-step vendor signup | **Simulated** (discards form, mocks payment) | Redesigned with honest preview/status |
| `lib/views/profile_view.dart` | Profile card, hardware edit, rates, theme, settings (960 lines) | Working profile/theme/logout; dead `"View your listing"` button | Split cleanly into **Profile**, **Settings**, **Reports**, **Maintenance**, **Help & Support** |
| `lib/features/connection/inverter_connection_screen.dart` | WiFi/BLE/Manual connection wizard | **Simulated** WiFi/BLE (`Future.delayed`), working Manual option | Integrated into **Devices & Monitoring Connection** + **Local PC Telemetry Server** connection |
| `lib/features/notifications/notifications_screen.dart` | Grouped notification list & milestone modal | Working | Redesigned **Alerts & Notifications** (list, detail view, severity badges, actionable routes) |
| `lib/features/dev/simulator_panel_screen.dart` | Demo simulator controls & presets | Working P0 isolated Demo Mode | Redesigned + linked from Onboarding/Devices/Settings as **Demo & PC Telemetry Server** |
| `lib/features/help/help_center_screen.dart` | Searchable FAQs & WhatsApp/email links | Working | Redesigned **Help & Support** (topics, FAQs, troubleshooting, contact, issue report, app info) |
| `lib/features/community/leaderboard_screen.dart` | Mock savers leaderboard | **Simulated** (`_getRawMockEntries`) | Preserved/linked cleanly from Profile/Ecosystem with Fusion theme |
| `lib/features/referral/referral_screen.dart` | Referral code & share | **Simulated** (seeds 3 referrals) | Preserved/linked cleanly with Fusion theme |
| `lib/features/sharing/savings_share_card.dart` | 9:16 PNG savings card exporter | **Partially simulated** (`2.5x` hardcoded gen cost, static QR icon) | Replaced with honest **Reports** & share experience |

---

## 2. Existing Reusable Widgets, Services, Providers & Models Inventory

- **Widgets (`lib/core/widgets/`)**: `DemoModeBanner`, `FeatureTooltip`, `ManualReadingSheet`, `NotificationSystemStatusTray`, `NotificationBell`.
- **Services (`lib/services/` & `lib/core/services/`)**: `SimulatorService`, `AlertEngine`, `IrradianceService`, `LocalNotificationService` (`NotificationSender`), `OnboardingChecklistService`, `WalkthroughService`.
- **Providers (`lib/providers/`)**: `SystemProvider`, `SavingsProvider`, `UserProvider`, `NotificationProvider`, `ThemeNotifier` (in `main.dart`).
- **Domain & Data (`lib/domain/`, `lib/data/`)**: `EnergyCalculator` (`EnergySummary`, `BatteryRuntimeEstimate`, `SolarVsGeneratorComparison`), `TelemetryStorage` / `SqfliteTelemetryStorage` / `InMemoryTelemetryStorage`.
- **Models (`lib/models/`)**: `EnergyReading` (`DataOrigin`), `SystemProfile`, `UserProfile`, `SavingsGoal`, `AppNotification`, `Installer`, `LeaderboardEntry`, `ReferralData`.
- **Unused Legacy Code**: `lib/core/routes.dart` (`AppRoutes`, `PlaceholderScreen`).

---

## 3. VoltNaira Fusion Architecture & Phased Plan

### Design System Foundation (`lib/core/design_system/`)
- **Theme (`theme/`)**: `color_tokens.dart` (`#123C32` Forest Green, `#20A477` Emerald, `#DDF2E9` Soft Emerald, `#E7B84B` Solar Gold, `#F4F3ED` Warm Ivory, `#FFFFFF` Pure White, `#171B19` Charcoal, `#68736D` Slate; Semantic & consistent Source colours), `typography.dart` (`Plus Jakarta Sans` headings + `Inter` body + tabular numerals), `spacing.dart` (4pt scale: `4..48`), `radius.dart` (`8, 12, 16, 20, 24, full`), `elevation.dart`, `motion.dart` (`120-180ms`, `180-240ms`, `250-350ms`, `350-500ms` + reduced-motion helper), `light_theme.dart`, `dark_theme.dart`, `app_theme.dart`.
- **Component Library (`components/`)**: Navigation (`FusionBottomNavigation`, `FusionAppBar`, `FusionSectionHeader`, `FusionTabBar`, `FusionBreadcrumb`), Energy (`EnergyOverviewCard`, `EnergyFlowDiagram`, `EnergyFlowNode`, `EnergyFlowConnector`, `SolarGenerationCard`, `BatteryStatusCard`, `ConsumptionCard`, `GridStatusCard`, `GeneratorStatusCard`, `EnergySourceDistribution`, `EnergyMetricTile`, `EnergyComparisonCard`), Intelligence (`IntelligenceHeader`, `AIInsightCard`, `AIRecommendationCard`, `ForecastCard`, `AnomalyCard`, `AssistantMessageBubble`, `AssistantInput`, `SuggestedQuestionChip`, `ForecastChart`), Devices (`DeviceCard`, `DeviceStatusIndicator`, `DeviceDetailHeader`, `DeviceMetricGrid`, `DeviceConnectionCard`, `DeviceActionSheet`), Analytics (`AnalyticsChartCard`, `ChartTimeSelector`, `ChartLegend`, `ChartTooltip`, `PeriodComparisonCard`, `EnergyBreakdownCard`), Status (`StatusBadge`, `ConnectionIndicator`, `SeverityIndicator`, `DataOriginBadge`, `FusionDemoModeBanner`, `OfflineBanner`, `LastUpdatedLabel`, `EmptyState`, `ErrorState`, `LoadingState`), Forms (`FusionTextField`, `FusionDropdown`, `FusionDatePicker`, `FusionTimePicker`, `FusionSlider`, `FusionSwitch`, `FusionCheckbox`, `FusionRadioGroup`, `FusionPrimaryButton`, `FusionSecondaryButton`), Feedback (`FusionDialog`, `FusionBottomSheet`, `FusionSnackbar`, `FusionToast`, `ConfirmationDialog`, `PermissionRequestDialog`).

### Execution Phases
- **Phase 1**: Design System (`lib/core/design_system/theme/*` & `components/*`).
- **Phase 2**: Global Fusion App Shell (`FusionBottomNavigation`, `FusionAppBar`, theme persistence, route table, notification entry).
- **Phase 3**: Splash, Welcome, Auth (Login/Register/Reset), Theme Selection, 12-Step Guided Onboarding & Energy Config.
- **Phase 4**: Home Dashboard (with animated `EnergyFlowDiagram`), Energy Screen, Analytics Screen, Savings Screen, Manual Readings Screen/Sheet.
- **Phase 5**: Devices & Device Detail, Diagnostics (honest unknown/unavailable states), Alerts & Notification Detail, Maintenance Workspace.
- **Phase 6**: Intelligence Centre (interface + deterministic insights/forecasts clearly marked as estimated/simulated; honest AI service boundary until LLM backend is active).
- **Phase 7**: Installers, Profile, Settings, Reports, Help & Support (plus themed Community/Referrals).
- **Phase 8**: Local PC FastAPI Telemetry Server (`telemetry_server/`) with `GET /health`, `GET /api/v1/telemetry/current`, `GET /api/v1/telemetry/history`, `GET /api/v1/devices`, `GET /api/v1/energy/summary`, `WS /api/v1/telemetry/stream`, plus configurable Flutter client (`TelemetryClientService` / `TelemetryServerProvider`) supporting `10.0.2.2` and LAN IP!
- **Phase 9 & 10**: Motion polish, reduced-motion, accessibility/overflow review, `flutter analyze`, `flutter test`, `flutter build apk --debug`, and device verification (`R92X314CZ9T`).
