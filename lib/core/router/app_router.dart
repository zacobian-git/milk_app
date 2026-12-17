import 'package:go_router/go_router.dart';
import 'package:milk_app/core/widgets/app_shell.dart';
import 'package:milk_app/features/calendar/presentation/calendar_screen.dart';
import 'package:milk_app/features/home/presentation/home_screen.dart';
import 'package:milk_app/features/payments/presentation/payments_screen.dart';
import 'package:milk_app/features/reports/presentation/reports_screen.dart';
import 'package:milk_app/features/settings/presentation/settings_screen.dart';
import 'package:milk_app/features/vendors/presentation/archived_vendors_screen.dart';
import 'package:milk_app/features/vendors/presentation/vendor_form_screen.dart';
import 'package:milk_app/features/vendors/presentation/vendor_list_screen.dart';
import 'package:milk_app/features/vendors/presentation/vendor_rate_history_screen.dart';

/// Tabs live in the shell. Detail screens are top-level routes so they open
/// full-screen above the tabs and Back returns to whichever tab opened them.
final GoRouter appRouter = GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/vendors',
              builder: (context, state) => const VendorListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/payments',
              builder: (context, state) => const PaymentsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reports',
              builder: (context, state) => const ReportsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    // Opened from a vendor, above the tabs, for that vendor's month.
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarScreen(),
    ),
    GoRoute(
      path: '/vendor/new',
      builder: (context, state) => const VendorFormScreen(),
    ),
    GoRoute(
      path: '/vendor/:vendorId/edit',
      builder: (context, state) => VendorFormScreen(
        vendorId: int.parse(state.pathParameters['vendorId']!),
      ),
    ),
    GoRoute(
      path: '/vendor/:vendorId/rates',
      builder: (context, state) => VendorRateHistoryScreen(
        vendorId: int.parse(state.pathParameters['vendorId']!),
      ),
    ),
    GoRoute(
      path: '/archived-vendors',
      builder: (context, state) => const ArchivedVendorsScreen(),
    ),
  ],
);
