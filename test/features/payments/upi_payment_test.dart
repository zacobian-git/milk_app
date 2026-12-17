import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/data/repositories/vendor_repository.dart';
import 'package:milk_app/features/payments/application/upi_payment.dart';

void main() {
  group('UPI ID check', () {
    test('accepts common UPI IDs', () {
      for (final id in [
        'mohan@okaxis',
        '9876543210@ybl',
        'ram.lal-1@oksbi',
        ' Mohan@OKAXIS ',
      ]) {
        expect(isValidUpiId(id), isTrue, reason: id);
      }
    });

    test('rejects things that are not UPI IDs', () {
      for (final id in ['', 'mohan', '@okaxis', 'mohan@', 'mo han@x1', 'a@b']) {
        expect(isValidUpiId(id), isFalse, reason: id);
      }
    });
  });

  test('payment link carries the payee, amount and reference', () {
    final uri = buildUpiPaymentUri(
      upiId: ' Mohan@OkAxis ',
      payeeName: 'Mohan Dairy',
      amountPaise: 123405,
      note: 'Milk payment',
      reference: 'DH42',
    );
    expect(
      uri.toString(),
      'upi://pay?pa=mohan@okaxis&pn=Mohan%20Dairy&am=1234.05&cu=INR'
      '&tn=Milk%20payment&tr=DH42',
    );
    expect(uri.queryParameters['pn'], 'Mohan Dairy');
    expect(
      () => buildUpiPaymentUri(
        upiId: 'a@b',
        payeeName: 'x',
        amountPaise: 0,
        note: '',
        reference: 'r',
      ),
      throwsArgumentError,
    );
  });

  group('UPI app reply', () {
    test('success with a transaction id', () {
      final result = parseUpiResponse(
        'txnId=AXI123&responseCode=00&Status=SUCCESS&txnRef=DH42',
        reference: 'DH42',
      );
      expect(result.outcome, UpiOutcome.success);
      expect(result.transactionId, 'AXI123');
    });

    test('bank reference number is preferred when sent', () {
      final result = parseUpiResponse(
        'Status=success&ApprovalRefNo=401234567890&txnId=AXI123',
      );
      expect(result.outcome, UpiOutcome.success);
      expect(result.transactionId, '401234567890');
    });

    test('failure', () {
      expect(
        parseUpiResponse('Status=FAILURE&responseCode=ZD').outcome,
        UpiOutcome.failure,
      );
      expect(parseUpiResponse('status=Failed').outcome, UpiOutcome.failure);
    });

    test('no reply, pending, or a reply for another payment is unknown', () {
      expect(parseUpiResponse(null).outcome, UpiOutcome.unknown);
      expect(parseUpiResponse('').outcome, UpiOutcome.unknown);
      expect(parseUpiResponse('Status=SUBMITTED').outcome, UpiOutcome.unknown);
      expect(
        parseUpiResponse(
          'Status=SUCCESS&txnRef=OTHER',
          reference: 'DH42',
        ).outcome,
        UpiOutcome.unknown,
      );
    });
  });

  group('vendor UPI ID storage', () {
    test('an old (version 1) database gains the UPI ID column', () async {
      final database = MilkDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('''
              CREATE TABLE vendors (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                phone TEXT NULL,
                milk_type TEXT NOT NULL,
                default_qty_ml INTEGER NOT NULL,
                delivery_time TEXT NULL,
                notes TEXT NULL,
                opening_balance_paise INTEGER NOT NULL DEFAULT 0,
                is_active INTEGER NOT NULL DEFAULT 1
                  CHECK (is_active IN (0, 1)),
                created_at INTEGER NOT NULL
              );
            ''');
            raw.execute(
              "INSERT INTO vendors (name, milk_type, default_qty_ml, "
              "created_at) VALUES ('Old Dairy', 'cow', 1000, 0);",
            );
            raw.execute('PRAGMA user_version = 1;');
          },
        ),
      );
      addTearDown(database.close);
      final vendors = VendorRepository(database.ledgerDao);

      final old = (await vendors.getActiveVendors()).single;
      expect(old.name, 'Old Dairy');
      expect(old.upiId, isNull);
      await vendors.updateVendor(old.copyWith(upiId: const Value('old@ybl')));
      expect((await vendors.getVendor(old.id))!.upiId, 'old@ybl');
    });

    test('backups keep the UPI ID, and old backups still restore', () async {
      final database = createInMemoryDatabase();
      addTearDown(database.close);
      final vendors = VendorRepository(database.ledgerDao);
      await vendors.addVendor(
        name: 'Mohan Dairy',
        milkType: 'cow',
        defaultQtyMl: 1000,
        upiId: 'mohan@okaxis',
      );

      final backup = await database.exportJson();
      await database.restoreJson(backup);
      expect((await vendors.getActiveVendors()).single.upiId, 'mohan@okaxis');

      final old = jsonDecode(backup) as Map<String, dynamic>;
      old['schemaVersion'] = 1;
      for (final vendor in old['vendors'] as List) {
        (vendor as Map<String, dynamic>).remove('upiId');
      }
      await database.restoreJson(jsonEncode(old));
      expect((await vendors.getActiveVendors()).single.upiId, isNull);
    });
  });
}
