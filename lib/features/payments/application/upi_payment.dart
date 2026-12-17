import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the UPI app reported after the person came back to Doodh Hisaab.
enum UpiOutcome {
  /// The UPI app said the money was sent.
  success,

  /// The UPI app said the payment failed.
  failure,

  /// The UPI app did not say, or said it is still pending. Many apps return
  /// nothing at all, so the person is asked whether the money went.
  unknown,

  /// There is no UPI app on the phone.
  noApp,
}

@immutable
class UpiPaymentResult {
  const UpiPaymentResult(this.outcome, {this.transactionId});

  final UpiOutcome outcome;

  /// The UPI transaction or reference number, when the app sent one.
  final String? transactionId;
}

final _upiIdPattern = RegExp(
  r'^[a-zA-Z0-9][a-zA-Z0-9.\-_]{1,255}@[a-zA-Z]{2,64}$',
);

/// Cleans up what was typed into the UPI ID field: no spaces, lower case.
String normalizeUpiId(String value) =>
    value.replaceAll(RegExp(r'\s'), '').toLowerCase();

/// Whether [value] looks like a UPI ID (VPA), for example `mohan@okaxis` or
/// `9876543210@ybl`.
bool isValidUpiId(String value) =>
    _upiIdPattern.hasMatch(normalizeUpiId(value));

/// Builds a standard `upi://pay` link that every UPI app understands.
///
/// Values are percent-encoded (spaces as `%20`, not `+`, which some UPI apps
/// show literally). The `@` of the UPI ID is left as is.
Uri buildUpiPaymentUri({
  required String upiId,
  required String payeeName,
  required int amountPaise,
  required String note,
  required String reference,
}) {
  if (amountPaise <= 0) {
    throw ArgumentError.value(amountPaise, 'amountPaise');
  }
  final amount =
      '${amountPaise ~/ 100}.${(amountPaise % 100).toString().padLeft(2, '0')}';
  final params = <String, String>{
    'pa': normalizeUpiId(upiId),
    'pn': payeeName.trim(),
    'am': amount,
    'cu': 'INR',
    'tn': note,
    'tr': reference,
  };
  final query = params.entries
      .map(
        (entry) =>
            '${entry.key}=${Uri.encodeComponent(entry.value).replaceAll('%40', '@')}',
      )
      .join('&');
  return Uri.parse('upi://pay?$query');
}

/// Reads the reply a UPI app gives back, such as
/// `txnId=AXI123&responseCode=00&Status=SUCCESS&txnRef=DH17`.
///
/// Key names and status words differ between apps, so both are matched
/// without regard to case. A reply for a different [reference] is ignored.
UpiPaymentResult parseUpiResponse(String? response, {String? reference}) {
  if (response == null || response.trim().isEmpty) {
    return const UpiPaymentResult(UpiOutcome.unknown);
  }
  final values = <String, String>{};
  for (final part in response.split('&')) {
    final separator = part.indexOf('=');
    if (separator <= 0) {
      continue;
    }
    final key = part.substring(0, separator).trim().toLowerCase();
    var value = part.substring(separator + 1).trim();
    try {
      value = Uri.decodeComponent(value);
    } on ArgumentError {
      // Keep the raw value if the app sent something that is not encoded.
    }
    values[key] = value;
  }

  final replyReference = values['txnref'];
  if (reference != null &&
      replyReference != null &&
      replyReference.isNotEmpty &&
      replyReference != reference) {
    return const UpiPaymentResult(UpiOutcome.unknown);
  }

  String? present(String key) {
    final value = values[key];
    return value == null || value.isEmpty || value.toLowerCase() == 'null'
        ? null
        : value;
  }

  final transactionId =
      present('approvalrefno') ?? present('txnid') ?? present('txnref');
  final outcome = switch (values['status']?.toLowerCase()) {
    'success' => UpiOutcome.success,
    'failure' || 'failed' => UpiOutcome.failure,
    _ => UpiOutcome.unknown,
  };
  return UpiPaymentResult(outcome, transactionId: transactionId);
}

/// Opens a UPI app through the Android side of the app (see MainActivity) and
/// waits for the person to come back.
class UpiLauncher {
  const UpiLauncher();

  static const _channel = MethodChannel('doodh_hisaab/upi');

  /// UPI apps can only report a result back on Android.
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<UpiPaymentResult> pay(
    Uri uri, {
    required String reference,
    required String chooserTitle,
  }) async {
    final reply = await _channel.invokeMapMethod<String, Object?>('pay', {
      'uri': uri.toString(),
      'title': chooserTitle,
    });
    if (reply == null || reply['noApp'] == true) {
      return const UpiPaymentResult(UpiOutcome.noApp);
    }
    return parseUpiResponse(reply['response'] as String?, reference: reference);
  }
}

final upiLauncherProvider = Provider<UpiLauncher>((ref) => const UpiLauncher());
