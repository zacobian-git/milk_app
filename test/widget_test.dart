import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/core/providers/ledger_providers.dart';
import 'package:milk_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _finishStartup(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 900));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows branded loading screen during app startup', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVendorsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const DoodhHisaabApp(),
      ),
    );
    await tester.pump();

    expect(find.text('दूध हिसाब'), findsOneWidget);
    expect(find.textContaining('घर के दूध का ऑफ़लाइन हिसाब'), findsOneWidget);

    await _finishStartup(tester);
    expect(
      find.textContaining('शुरू करने के लिए अपना दूधवाला जोड़ें'),
      findsOneWidget,
    );
  });

  testWidgets('starts in Hindi with the Doodh Hisaab welcome shell', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVendorsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const DoodhHisaabApp(),
      ),
    );
    await _finishStartup(tester);

    expect(find.text('दूध हिसाब'), findsOneWidget);
    expect(find.textContaining('दूध का साफ़ और आसान हिसाब'), findsOneWidget);
    expect(
      find.textContaining('शुरू करने के लिए अपना दूधवाला जोड़ें'),
      findsOneWidget,
    );
  });

  testWidgets('back on another tab returns to Today instead of closing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVendorsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const DoodhHisaabApp(),
      ),
    );
    await _finishStartup(tester);

    // Open the Settings tab.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.settings), findsOneWidget);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsNothing);
  });

  testWidgets('back on Today asks for a second press before exiting', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVendorsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const DoodhHisaabApp(),
      ),
    );
    await _finishStartup(tester);

    final handled = await tester.binding.handlePopRoute();
    await tester.pump();

    expect(handled, isTrue);
    expect(find.text('बाहर निकलने के लिए फिर से वापस दबाएँ'), findsOneWidget);
  });
}
