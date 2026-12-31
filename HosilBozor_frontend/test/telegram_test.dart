import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  /// Links the app opened. Pressing Start in the bot is done by the test.
  final opened = <String>[];
  var opens = true;

  setUp(() {
    opened.clear();
    opens = true;
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      opened.add(call.arguments['url'] as String);
      return opens;
    });
  });

  Future<void> open(WidgetTester tester, FakeBackend backend, {bool selling = false, String language = 'uz'}) async {
    phone(tester);
    if (selling) backend.store.values['selling'] = 'yes';
    await tester.pumpWidget(await backend.app(signedIn: true, language: language));
    await tester.pumpAndSettle();
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('A farmer connects Telegram from the orders, and the reminder goes away', (tester) async {
    final backend = FakeBackend()..telegramAvailable = true;
    await open(tester, backend, selling: true);
    await press(tester, 'Telegramni ulash');
    expect(opened, ['https://t.me/hosil_test_bot?start=code']);
    expect(find.text('Telegram ulandi.'), findsNothing);

    backend.telegramConnected = true;
    await comeBack(tester);
    expect(find.text('Telegram ulandi.'), findsOneWidget);
    expect(find.text('Telegramni ulash'), findsNothing);
    await comeBack(tester);

    await press(tester, 'Hisob');
    await press(tester, 'Xabarlarni o‘chirish');
    expect(backend.telegramConnected, isFalse);
    expect(find.text('Telegramni ulash'), findsOneWidget);
  });

  testWidgets('Someone who comes back without pressing Start is not told it worked', (tester) async {
    final backend = FakeBackend()..telegramAvailable = true;
    await open(tester, backend, language: 'ru');
    await press(tester, 'Профиль');
    await press(tester, 'Подключить Telegram');
    await comeBack(tester);
    expect(find.text('Telegram подключён.'), findsNothing);
    expect(find.text('Подключить Telegram'), findsOneWidget);
  });

  testWidgets('A phone that cannot open Telegram says so', (tester) async {
    opens = false;
    await open(tester, FakeBackend()..telegramAvailable = true);
    await press(tester, 'Hisob');
    await press(tester, 'Telegramni ulash');
    expect(find.text('Telegram ochilmadi. U telefoningizga o‘rnatilganini tekshiring.'), findsOneWidget);
  });

  testWidgets('Nothing is offered without a bot, or when it cannot be asked', (tester) async {
    final backend = FakeBackend();
    await open(tester, backend, selling: true);
    expect(find.text('Telegramdagi xabarlar'), findsNothing);
    backend.before = (request) =>
        request.url.path.endsWith('/telegram') ? FakeBackend.problem(500, 'server_error') : null;
    await press(tester, 'Hisob');
    expect(find.text('Telegramdagi xabarlar'), findsNothing);
    expect(find.text('Hisobdan chiqish'), findsOneWidget);
  });
}
