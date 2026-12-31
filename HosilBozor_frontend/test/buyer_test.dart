import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_bozor/data/models.dart';
import 'package:hosil_bozor/theme.dart';
import 'package:hosil_bozor/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_backend.dart';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
    await inter.load();
  });

  void phone(WidgetTester tester, {Size size = const Size(390, 844), double text = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  Future<void> press(WidgetTester tester, String label) async {
    if (find.text(label).evaluate().isEmpty) {
      await tester.scrollUntilVisible(find.text(label), 100, scrollable: find.byType(Scrollable).first);
    }
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> openPotatoes(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await press(tester, 'Kartoshka');
  }

  testWidgets('A new buyer finds produce, signs in, adds a business and places an order', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    await tester.pumpWidget(await backend.app());
    await openPotatoes(tester);

    expect(find.text('500 kg'), findsNWidgets(2), reason: 'the minimum, and the quantity to start with');
    await tester.ensureVisible(find.byTooltip('Ko‘paytirish'));
    await tester.tap(find.byTooltip('Ko‘paytirish'));
    await tester.pumpAndSettle();
    expect(find.text('3\u00A0300\u00A0000 so‘m'), findsOneWidget);
    await press(tester, 'Fermer yetkazadi');
    await press(tester, 'Davom etish');

    await tester.enterText(find.byKey(const ValueKey('phone')), '901234567');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('phone'))).controller!.text, '90 123 45 67');
    await press(tester, 'Kod olish');
    expect(backend.sent('POST', '/auth/otp/request').single.body, '{"phone":"+998901234567"}');
    await tester.enterText(find.byKey(const ValueKey('code')), '000000');
    await tester.pumpAndSettle();
    expect(find.text('Kod noto‘g‘ri'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('code')), FakeBackend.code);
    await tester.pumpAndSettle();

    await press(tester, 'Biznes qo‘shish');
    await press(tester, 'Saqlash');
    expect(find.text('To‘ldirilishi shart.'), findsNWidgets(4));
    await tester.enterText(find.byKey(const ValueKey('name')), 'Registon oshxonasi');
    await tester.tap(find.byKey(const ValueKey('type')));
    await tester.pumpAndSettle();
    await press(tester, 'Restoran yoki oshxona');
    await tester.tap(find.byKey(const ValueKey('region')));
    await tester.pumpAndSettle();
    await press(tester, 'Buxoro');
    await tester.enterText(find.byKey(const ValueKey('address')), 'Registon 1');
    await press(tester, 'Saqlash');

    expect(find.widgetWithText(TextField, 'Registon 1'), findsOneWidget, reason: 'delivery goes to the business');
    await press(tester, 'Buyurtma berish');

    expect(find.text('Fermer javobi kutilmoqda'), findsNWidgets(2));
    expect(find.text('Fermerga qo‘ng‘iroq qilish'), findsOneWidget);
    final sent = backend.orders.values.single;
    expect((sent['quantityKg'], sent['delivery']['method'], sent['delivery']['destination']),
        (600, 'FARMER_DELIVERY', 'Registon 1'));

    await back(tester);
    expect(find.text('Buyurtmalarim'), findsOneWidget);
    expect(find.text('Kartoshka, 600 kg'), findsOneWidget);
  });

  testWidgets('A typed quantity moves to an amount the farmer sells', (tester) async {
    phone(tester);
    await tester.pumpWidget(await FakeBackend().app());
    await openPotatoes(tester);
    await press(tester, '500 kg');
    await tester.enterText(find.byType(TextField).last, '1 240');
    await press(tester, 'Tayyor');
    expect(find.text('1\u00A0200 kg'), findsOneWidget);
  });

  testWidgets('A changed price brings the buyer back to the new price', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addBusiness();
    await tester.pumpWidget(await backend.app(signedIn: true));
    await openPotatoes(tester);
    await press(tester, 'Davom etish');
    backend.listings.first['pricePerKg'] = 6000;
    backend.before = (request) => request.method == 'POST' && request.url.path.endsWith('/orders')
        ? FakeBackend.problem(409, 'price_changed', 'Narx o‘zgardi.')
        : null;
    await press(tester, 'Buyurtma berish');
    expect(find.text('Narx o‘zgardi.'), findsOneWidget);
    expect(find.text('3\u00A0000\u00A0000 so‘m'), findsOneWidget);
    expect(backend.orders, isEmpty);
  });

  testWidgets('After a lost answer, pressing again creates one order', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addBusiness();
    await tester.pumpWidget(await backend.app(signedIn: true));
    await openPotatoes(tester);
    await press(tester, 'Davom etish');
    backend.after = (request) {
      if (request.method == 'POST' && request.url.path.endsWith('/orders')) throw FakeBackend.lostConnection;
    };
    await press(tester, 'Buyurtma berish');
    expect(find.textContaining('ikkinchi buyurtma yaratilmaydi'), findsOneWidget);
    backend.after = null;
    await press(tester, 'Buyurtma berish');
    expect(find.text('Fermer javobi kutilmoqda'), findsWidgets);
    expect(backend.orders, hasLength(1));
  });

  testWidgets('Produce that sold out cannot be ordered', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    backend.listings.removeAt(0);
    await press(tester, 'Kartoshka');
    expect(find.text('Bu mahsulot hozir sotuvda yo‘q.'), findsOneWidget);
    expect(find.text('Davom etish'), findsNothing);
  });

  testWidgets('The market filters by product and words, and can be cleared', (tester) async {
    phone(tester);
    await tester.pumpWidget(await FakeBackend().app());
    await tester.pumpAndSettle();
    await press(tester, 'Mahsulot');
    await press(tester, 'Pomidor');
    expect(find.text('Issiqxona pomidori'), findsOneWidget);
    expect(find.text('Kartoshka'), findsNothing);
    await tester.enterText(find.byType(TextField), 'uzum');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await press(tester, 'Filtrlarni tozalash');
    expect(find.text('Kartoshka'), findsOneWidget);
    expect(find.text('Issiqxona pomidori'), findsOneWidget);
  });

  testWidgets('The market ignores a slow answer to an older search', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pomidor');
    await tester.pump(const Duration(milliseconds: 401));
    await tester.enterText(find.byType(TextField), 'kartoshka');
    await tester.pump(const Duration(milliseconds: 401));
    await tester.pumpAndSettle();
    expect(find.text('Kartoshka'), findsOneWidget);
    expect(find.text('Issiqxona pomidori'), findsNothing);
  });

  testWidgets('The market loads more while scrolling, and says when there is no connection', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    for (var i = 0; i < 40; i++) {
      backend.listings.add(FakeBackend.listing('onion', 'Piyoz $i', price: 1, available: 9, minimum: 1, step: 1)
        ..['id'] = 'onion-$i');
    }
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Piyoz 39'), 400, scrollable: find.byType(Scrollable).first);
    expect(backend.sent('GET', '/listings'), hasLength(3));

    backend.before = (_) => throw FakeBackend.lostConnection;
    await tester.tap(find.text('Hisob'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    expect(find.textContaining('Internetga ulanib bo‘lmadi'), findsOneWidget);
    backend.before = null;
    await press(tester, 'Qayta urinish');
    expect(find.text('Kartoshka'), findsOneWidget);
  });

  testWidgets('A buyer cancels an order and has to say why', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addOrder();
    await tester.pumpWidget(await backend.app(signedIn: true));
    await press(tester, 'Buyurtmalar');
    await press(tester, 'Kartoshka, 500 kg');
    expect(find.text('Mahsulotni oldim'), findsNothing, reason: 'the farmer has not accepted it');
    await press(tester, 'Buyurtmani bekor qilish');
    await press(tester, 'Buyurtmani bekor qilish');
    expect(find.text('To‘ldirilishi shart.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Reja o‘zgardi');
    await press(tester, 'Buyurtmani bekor qilish');
    expect(find.text('Bekor qilindi'), findsOneWidget);
    expect(find.text('Sabab: Reja o‘zgardi'), findsOneWidget);
    expect(find.text('Fermerga qo‘ng‘iroq qilish'), findsNothing);
  });

  testWidgets('A buyer confirms that the produce arrived', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addOrder(state: 'ACCEPTED', delivery: 'READY_FOR_PICKUP');
    await tester.pumpWidget(await backend.app(signedIn: true));
    await press(tester, 'Buyurtmalar');
    await press(tester, 'Kartoshka, 500 kg');
    expect(find.text('Olib ketishga tayyor'), findsNWidgets(2));
    await press(tester, 'Mahsulotni oldim');
    await press(tester, 'Hali yo‘q');
    expect(backend.sent('POST', '/orders/order-0/receive'), isEmpty);
    await press(tester, 'Mahsulotni oldim');
    await press(tester, 'Mahsulotni oldim');
    expect(find.text('Topshirildi'), findsNWidgets(2));
    expect(find.text('Buyurtmani bekor qilish'), findsNothing);
  });

  testWidgets('An order the farmer answered first shows where it stands now', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    final order = backend.addOrder();
    await tester.pumpWidget(await backend.app(signedIn: true));
    await press(tester, 'Buyurtmalar');
    await press(tester, 'Kartoshka, 500 kg');
    backend.before = (request) {
      if (!request.url.path.endsWith('/cancel')) return null;
      order['state'] = 'DECLINED';
      return FakeBackend.problem(409, 'order_step_not_allowed', 'Buni qilib bo‘lmaydi.');
    };
    await press(tester, 'Buyurtmani bekor qilish');
    await tester.enterText(find.byType(TextField).last, 'Reja o‘zgardi');
    await press(tester, 'Buyurtmani bekor qilish');
    expect(find.text('Buni qilib bo‘lmaydi.'), findsOneWidget);
    expect(find.text('Rad etildi'), findsOneWidget);
  });

  testWidgets('A person changes their name and language, then signs out', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addBusiness();
    await tester.pumpWidget(await backend.app(signedIn: true));
    await press(tester, 'Hisob');
    expect(find.text('+998\u00A090\u00A0123\u00A045\u00A067'), findsOneWidget);
    await press(tester, 'Ism qo‘shish');
    await tester.enterText(find.byType(TextField).last, 'Asilbek');
    await press(tester, 'Saqlash');
    expect(find.text('Asilbek'), findsOneWidget);
    await press(tester, 'Русский');
    expect(find.text('Ваш профиль Hosil'), findsOneWidget);
    expect(backend.language, 'ru');
    await press(tester, 'Выйти');
    await press(tester, 'Выйти');
    expect(find.text('Registon oshxonasi'), findsNothing);
    expect(find.text('Войти'), findsOneWidget);
  });

  for (final language in ['uz', 'ru']) {
    testWidgets('Every screen fits a small phone with large text, in $language', (tester) async {
      phone(tester, size: const Size(320, 568), text: 2);
      final backend = FakeBackend()..addBusiness();
      for (final status in ['DECLINED', 'EXPIRED', 'COMPLETED']) {
        backend.addOrder(state: status, reason: status == 'DECLINED' ? 'Hosil kam bo‘ldi' : null);
      }
      backend.addOrder(state: 'ACCEPTED', delivery: 'ON_THE_WAY', method: 'FARMER_DELIVERY');
      final app = await backend.app(signedIn: true, language: language);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      final text = tester.element(find.byType(TextField)).text;

      // Any overflow fails the test by itself.
      await press(tester, text.filterPrice);
      await press(tester, text.showResults);
      await press(tester, text.filterRegion);
      await press(tester, text.allRegions);
      await press(tester, 'Kartoshka');
      await press(tester, text.farmerDelivers);
      await press(tester, text.continueOrder);
      await press(tester, text.addBusiness);
      await back(tester);
      await press(tester, text.placeOrder);
      expect(find.text(text.statusWaiting), findsWidgets);
      await press(tester, text.cancelOrder);
      await press(tester, text.keepOrder);
      await back(tester);
      expect(find.text(text.statusDeclined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await press(tester, text.signOut);
      await press(tester, text.signOut);
      await press(tester, text.signIn);
      await tester.enterText(find.byKey(const ValueKey('phone')), '901234567');
      await press(tester, text.sendCode);
      expect(find.byKey(const ValueKey('code')), findsOneWidget);
    });
  }

  testWidgets('Every button is big enough to press and has a name', (tester) async {
    phone(tester);
    final names = tester.ensureSemantics();
    final backend = FakeBackend()..addBusiness();
    await tester.pumpWidget(await backend.app(signedIn: true));
    await tester.pumpAndSettle();
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await check();
    await press(tester, 'Kartoshka');
    await check();
    await press(tester, 'Davom etish');
    await check();
    await press(tester, 'Buyurtma berish');
    await check();
    names.dispose();
  });

  test('Text stands out from what is behind it', () {
    double contrast(Color a, Color b) {
      final light = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (light[1] + .05) / (light[0] + .05);
    }

    for (final (text, behind) in [
      (Colors.white, Hosil.green),
      (Hosil.ink, Hosil.selectedWash),
      (Hosil.quiet, Colors.white),
      (Hosil.quiet, Hosil.leafWash),
      (Hosil.quiet, Hosil.selectedWash),
      (Hosil.red, Colors.white),
    ]) {
      expect(contrast(text, behind), greaterThanOrEqualTo(4.5), reason: '$text on $behind');
    }
  });

  test('Search sends only what was chosen', () {
    expect(const Search(text: 'olma', region: Region.fergana, sort: Sort.cheapest).toQuery(),
        {'q': 'olma', 'region': 'FERGANA', 'sort': 'CHEAPEST'});
  });
}
