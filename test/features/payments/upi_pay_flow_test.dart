import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/data/database/database_providers.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/data/repositories/vendor_repository.dart';
import 'package:milk_app/domain/models/ledger_enums.dart';
import 'package:milk_app/features/payments/application/upi_payment.dart';
import 'package:milk_app/features/payments/presentation/payments_screen.dart';
import 'package:milk_app/l10n/app_localizations.dart';

/// Stands in for the phone's UPI app.
class _FakeUpiApp extends UpiLauncher {
  _FakeUpiApp(this.reply);

  final UpiPaymentResult reply;
  final opened = <Uri>[];

  @override
  bool get isSupported => true;

  @override
  Future<UpiPaymentResult> pay(
    Uri uri, {
    required String reference,
    required String chooserTitle,
  }) async {
    opened.add(uri);
    return reply;
  }
}

void main() {
  late MilkDatabase database;
  late int vendorId;

  setUp(() async {
    database = createInMemoryDatabase();
    vendorId = await VendorRepository(database.ledgerDao).addVendor(
      name: 'Mohan Dairy',
      milkType: 'cow',
      defaultQtyMl: 1000,
      upiId: 'mohan@okaxis',
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> openUpiSheet(WidgetTester tester, _FakeUpiApp upi) async {
    await initializeDateFormatting('en');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          milkDatabaseProvider.overrideWith((ref) => database),
          upiLauncherProvider.overrideWithValue(upi),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => Material(
                      child: PaymentEditorSheet(
                        vendorId: vendorId,
                        fullBalancePaise: 0,
                        initialMode: PaymentMode.upi,
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '250');
    await tester.pumpAndSettle();
  }

  /// The sheet shows a spinner while waiting, so it never fully settles.
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapPay(WidgetTester tester) async {
    final pay = find.text('Pay ₹250.00 with UPI app');
    await tester.ensureVisible(pay);
    await tester.pumpAndSettle();
    await tester.tap(pay);
    await frames(tester);
  }

  Future<void> cleanUp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('a successful UPI payment is saved on its own', (tester) async {
    final upi = _FakeUpiApp(
      const UpiPaymentResult(UpiOutcome.success, transactionId: 'AXI123'),
    );
    await openUpiSheet(tester, upi);
    await tapPay(tester);

    expect(upi.opened.single.queryParameters['pa'], 'mohan@okaxis');
    expect(upi.opened.single.queryParameters['am'], '250.00');
    final payment = (await database.ledgerDao.getAllPayments(vendorId)).single;
    expect(payment.amountPaise, 25000);
    expect(payment.mode, PaymentMode.upi);
    expect(payment.note, 'UPI ref AXI123');
    await cleanUp(tester);
  });

  testWidgets('with no reply from the UPI app, the person is asked', (
    tester,
  ) async {
    final upi = _FakeUpiApp(const UpiPaymentResult(UpiOutcome.unknown));
    await openUpiSheet(tester, upi);
    await tapPay(tester);

    expect(find.text('Did the payment go through?'), findsOneWidget);
    await tester.tap(find.text('Yes, save it'));
    await frames(tester);

    final payment = (await database.ledgerDao.getAllPayments(vendorId)).single;
    expect(payment.amountPaise, 25000);
    expect(payment.note, isNull);
    await cleanUp(tester);
  });

  testWidgets('a failed UPI payment saves nothing', (tester) async {
    final upi = _FakeUpiApp(const UpiPaymentResult(UpiOutcome.failure));
    await openUpiSheet(tester, upi);
    await tapPay(tester);

    expect(
      find.text('The UPI app says the payment failed. Nothing was saved.'),
      findsOneWidget,
    );
    expect(await database.ledgerDao.getAllPayments(vendorId), isEmpty);
    await cleanUp(tester);
  });
}
