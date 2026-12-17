import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/core/providers/ledger_providers.dart';
import 'package:milk_app/data/daos/ledger_dao.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/domain/models/ledger_enums.dart';
import 'package:milk_app/features/calendar/presentation/calendar_screen.dart';
import 'package:milk_app/features/reports/data/report_providers.dart';
import 'package:milk_app/l10n/app_localizations.dart';

void main() {
  final today = DateTime.now();
  final vendor = Vendor(
    id: 1,
    name: 'Mohan Dairy',
    milkType: 'cow',
    defaultQtyMl: 1000,
    openingBalancePaise: 0,
    isActive: true,
    createdAt: DateTime(2025),
  );
  final rates = [
    RateHistory(
      id: 1,
      vendorId: 1,
      ratePerLitrePaise: 6000,
      effectiveFrom: DateTime(2025),
    ),
  ];
  VendorLedgerSnapshot ledger(List<DailyEntry> entries) => VendorLedgerSnapshot(
    vendor: vendor,
    rates: rates,
    entries: entries,
    payments: const [],
  );

  Finder bottle() => find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter.runtimeType.toString() == '_MilkBottlePainter',
  );

  Future<StreamController<VendorLedgerSnapshot>> pumpCalendar(
    WidgetTester tester, {
    bool motion = true,
  }) async {
    final ledgers = StreamController<VendorLedgerSnapshot>.broadcast();
    addTearDown(ledgers.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVendorsProvider.overrideWith((ref) => Stream.value([vendor])),
          vendorLedgerProvider.overrideWith((ref, vendorId) => ledgers.stream),
        ],
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: !motion),
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CalendarScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    ledgers.add(ledger(const []));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return ledgers;
  }

  /// Lets the stream value travel through the report providers.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  final delivered = DailyEntry(
    id: 1,
    vendorId: 1,
    date: DateTime(today.year, today.month, today.day),
    quantityMl: 1000,
    rateUsedPaise: 6000,
    status: DailyEntryStatus.delivered,
  );

  testWidgets('adding milk drops a bottle into the date', (tester) async {
    final ledgers = await pumpCalendar(tester);
    expect(bottle(), findsNothing);

    ledgers.add(ledger([delivered]));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(bottle(), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    expect(bottle(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no bottle when animations are turned off', (tester) async {
    final ledgers = await pumpCalendar(tester, motion: false);
    ledgers.add(ledger([delivered]));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(bottle(), findsNothing);
  });
}
