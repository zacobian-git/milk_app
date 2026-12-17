import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/core/providers/ledger_providers.dart';
import 'package:milk_app/core/theme/app_theme.dart';
import 'package:milk_app/core/utils/formatters.dart';
import 'package:milk_app/core/widgets/common_widgets.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/domain/models/ledger_enums.dart';
import 'package:milk_app/domain/utils/ledger_dates.dart';
import 'package:milk_app/features/reports/data/report_providers.dart';
import 'package:milk_app/l10n/app_localizations.dart';

MonthSelection _currentMonth(int vendorId) {
  final today = DateTime.now();
  return (vendorId: vendorId, year: today.year, month: today.month);
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final vendors = ref.watch(activeVendorsProvider);

    // The dashboard has its own greeting header; the first-run screen keeps
    // the app name at the top.
    final hasVendors = vendors.value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: hasVendors ? null : AppBar(title: Text(strings.appTitle)),
      body: vendors.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            ErrorState(onRetry: () => ref.invalidate(activeVendorsProvider)),
        data: (items) => items.isEmpty
            ? EmptyState(
                icon: Icons.water_drop_outlined,
                title: strings.onboardingTitle,
                message: strings.onboardingBody,
                actionLabel: strings.addFirstVendor,
                actionIcon: Icons.person_add_alt_1,
                onAction: () => context.push('/vendor/new'),
              )
            : _Dashboard(vendors: items),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.vendors});

  final List<Vendor> vendors;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const _Greeting(),
          const SizedBox(height: 16),
          _BalanceCard(vendors: vendors),
          const SizedBox(height: 12),
          _DailyMilkCard(vendors: vendors),
          SectionHeader(strings.currentMonth),
          for (final vendor in vendors) ...[
            _VendorMonthCard(key: ValueKey(vendor.id), vendor: vendor),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Greeting
// ---------------------------------------------------------------------------

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? strings.greetingMorning
        : now.hour < 17
        ? strings.greetingAfternoon
        : strings.greetingEvening;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat.MMMMEEEEd(strings.localeName).format(now),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                greeting,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Icon(
            Icons.water_drop_rounded,
            color: colors.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Balance
// ---------------------------------------------------------------------------

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.vendors});

  final List<Vendor> vendors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = strings.localeName;

    var monthAmount = 0;
    var monthQuantity = 0;
    var monthPaid = 0;
    var balance = 0;
    for (final vendor in vendors) {
      final summary = ref
          .watch(monthlyReportProvider(_currentMonth(vendor.id)))
          .value
          ?.summary;
      monthAmount += summary?.totalAmountPaise ?? 0;
      monthQuantity += summary?.totalQuantityMl ?? 0;
      monthPaid += summary?.paidPaise ?? 0;
      balance += ref.watch(vendorBalanceProvider(vendor.id)).value ?? 0;
    }

    // In dark mode the primary colour is a pale teal, so the card uses the
    // deeper container colour there instead.
    final dark = theme.brightness == Brightness.dark;
    final base = dark ? colors.primaryContainer : colors.primary;
    final foreground = dark ? colors.onPrimaryContainer : colors.onPrimary;
    final muted = foreground.withValues(alpha: 0.78);
    final monthName = DateFormat.MMMM(locale).format(DateTime.now());

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base, Color.lerp(base, Colors.black, 0.28)!],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MilkWavePainter(foreground.withValues(alpha: 0.07)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          balance < 0
                              ? strings.totalAdvance
                              : balance == 0
                              ? strings.allSettled
                              : strings.totalDue,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: muted,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: foreground.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          monthName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      formatMoney(balance.abs(), locale),
                      maxLines: 1,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _HeroStat(
                        label: strings.totalAmount,
                        value: formatMoney(monthAmount, locale),
                        color: foreground,
                      ),
                      _HeroStat(
                        label: strings.totalLitres,
                        value:
                            '${formatLitres(monthQuantity)} ${strings.litreUnit}',
                        color: foreground,
                      ),
                      _HeroStat(
                        label: strings.paymentsThisMonth,
                        value: formatMoney(monthPaid, locale),
                        color: foreground,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two soft waves along the bottom of the balance card, like milk in a jug.
class _MilkWavePainter extends CustomPainter {
  const _MilkWavePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final (level, phase) in [(0.62, 0.0), (0.74, 1.4)]) {
      final path = Path()..moveTo(0, size.height);
      final baseline = size.height * level;
      for (var x = 0.0; x <= size.width; x += 4) {
        path.lineTo(
          x,
          baseline + 9 * math.sin(x / size.width * math.pi * 2.2 + phase),
        );
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
    // A large drop in the top corner.
    final drop = Path();
    final cx = size.width - 34;
    const top = -6.0;
    const r = 30.0;
    drop
      ..moveTo(cx, top)
      ..quadraticBezierTo(cx + r, top + r * 1.3, cx + r * 0.75, top + r * 1.9)
      ..arcToPoint(
        Offset(cx - r * 0.75, top + r * 1.9),
        radius: const Radius.circular(r * 0.9),
      )
      ..quadraticBezierTo(cx - r, top + r * 1.3, cx, top)
      ..close();
    canvas.drawPath(drop, paint);
  }

  @override
  bool shouldRepaint(_MilkWavePainter oldDelegate) =>
      oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Milk each day: one bar per day of this month, all vendors together
// ---------------------------------------------------------------------------

class _DailyMilkCard extends ConsumerWidget {
  const _DailyMilkCard({required this.vendors});

  final List<Vendor> vendors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final dayCount = daysInMonth(today.year, today.month);

    final litres = List<int>.filled(dayCount, 0);
    final skipped = List<bool>.filled(dayCount, false);
    for (final vendor in vendors) {
      final entries =
          ref
              .watch(monthlyReportProvider(_currentMonth(vendor.id)))
              .value
              ?.entries ??
          const <DailyEntry>[];
      for (final entry in entries) {
        if (!isSameMonth(entry.date, today)) {
          continue;
        }
        final index = entry.date.day - 1;
        if (entry.status == DailyEntryStatus.skipped) {
          skipped[index] = true;
        } else {
          litres[index] += entry.quantityMl;
        }
      }
    }
    final total = litres.fold<int>(0, (sum, value) => sum + value);
    final daysWithMilk = litres.where((value) => value > 0).length;
    final peak = litres.fold<int>(0, math.max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.milkEachDay,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (daysWithMilk > 0)
                  Text(
                    strings.averageDaily(
                      '${formatLitres(total ~/ daysWithMilk)} '
                      '${strings.litreUnit}',
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (total == 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  strings.noMilkThisMonth,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              _DayBars(
                litres: litres,
                skipped: skipped,
                peak: peak,
                today: today.day,
              ),
          ],
        ),
      ),
    );
  }
}

class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.litres,
    required this.skipped,
    required this.peak,
    required this.today,
  });

  final List<int> litres;
  final List<bool> skipped;
  final int peak;
  final int today;

  static const _height = 64.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final skipColor = entryStatusColor(context, DailyEntryStatus.skipped);
    final animate = !MediaQuery.disableAnimationsOf(context);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
      fontSize: 10,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, grow, _) => Column(
        children: [
          SizedBox(
            height: _height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var day = 1; day <= litres.length; day++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.2),
                      child: _bar(day, grow, colors, skipColor),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var day = 1; day <= litres.length; day++)
                Expanded(
                  child: day == 1 || day % 5 == 0 || day == today
                      ? Text(
                          '$day',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: day == today
                              ? labelStyle?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                )
                              : labelStyle,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(int day, double grow, ColorScheme colors, Color skipColor) {
    final value = litres[day - 1];
    final isToday = day == today;
    final isFuture = day > today;
    if (value == 0) {
      // Empty days show a short stub, red when it was a no-milk day.
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            color: skipped[day - 1]
                ? skipColor.withValues(alpha: 0.8)
                : colors.outlineVariant.withValues(
                    alpha: isFuture ? 0.35 : 0.8,
                  ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
    }
    final fraction = peak == 0 ? 0.0 : value / peak;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: math.max(4, _height * fraction * grow),
        decoration: BoxDecoration(
          color: isToday
              ? colors.primary
              : colors.primary.withValues(alpha: 0.45),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// This month, per vendor
// ---------------------------------------------------------------------------

class _VendorMonthCard extends ConsumerWidget {
  const _VendorMonthCard({super.key, required this.vendor});

  final Vendor vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = strings.localeName;
    final report = ref.watch(monthlyReportProvider(_currentMonth(vendor.id)));
    final balance = ref.watch(vendorBalanceProvider(vendor.id)).value;
    final summary = report.value?.summary;
    final daysSoFar = DateTime.now().day;

    final details = summary == null
        ? (report.hasError ? strings.errorOccurred : '')
        : [
            '${formatLitres(summary.totalQuantityMl)} ${strings.litreUnit}',
            strings.monthProgress(summary.deliveredDays, daysSoFar),
          ].join(' · ');

    return Card(
      child: InkWell(
        onTap: () {
          ref.read(selectedVendorIdProvider.notifier).select(vendor.id);
          context.push('/calendar');
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              VendorAvatar(name: vendor.name, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            vendor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          summary == null
                              ? '—'
                              : formatMoney(summary.totalAmountPaise, locale),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: summary == null
                            ? 0
                            : (summary.deliveredDays / daysSoFar).clamp(0, 1),
                        minHeight: 5,
                        backgroundColor: colors.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (balance != null && balance != 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${balance > 0 ? strings.balance : strings.advance} '
                        '${formatMoney(balance.abs(), locale)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.balanceColor(context, balance),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
