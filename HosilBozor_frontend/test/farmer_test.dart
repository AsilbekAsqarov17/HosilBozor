import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_bozor/data/models.dart';
import 'package:hosil_bozor/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_backend.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  /// The app of a signed-in person who chose to sell.
  Future<void> open(WidgetTester tester, FakeBackend backend, {String language = 'uz'}) async {
    backend.store.values['selling'] = 'yes';
    await tester.pumpWidget(await backend.app(signedIn: true, language: language));
    await tester.pumpAndSettle();
  }

  Future<void> pickToday(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const ValueKey('harvestDate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('harvestDate')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await tester.pumpAndSettle();
  }

  Future<void> fillProduce(WidgetTester tester) async {
    await choose(tester, 'categoryId', 'Kartoshka');
    await fill(tester, 'pricePerKg', '5 500');
    await fill(tester, 'availableKg', '12 000');
    await fill(tester, 'minimumKg', '500');
    await fill(tester, 'stepKg', '100');
    await pickToday(tester);
  }

  Json lastBody(FakeBackend backend, String method, String path) => jsonDecode(backend.sent(method, path).last.body);

  testWidgets('A new farmer chooses to sell, signs in, adds a farm and adds produce', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    await press(tester, 'Hisob');
    await press(tester, 'Sotaman');
    expect(find.text('Kelgan buyurtmalar'), findsOneWidget);
    expect(find.text('Bozor'), findsNothing);

    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Kirish');
    await fill(tester, 'phone', '901234567');
    await press(tester, 'Kod olish');
    await fill(tester, 'code', FakeBackend.code);

    await press(tester, 'Xo‘jalik qo‘shish');
    await press(tester, 'Saqlash');
    expect(find.text('To‘ldirilishi shart.'), findsNWidgets(4));
    await fill(tester, 'name', 'Oqtepa');
    await choose(tester, 'region', 'Buxoro');
    await fill(tester, 'district', 'G‘ijduvon');
    await fill(tester, 'pickupPoint', 'Bozor yonida');
    await press(tester, 'Saqlash');
    expect(lastBody(backend, 'POST', '/farms'),
        {'name': 'Oqtepa', 'region': 'BUKHARA', 'district': 'G‘ijduvon', 'pickupPoint': 'Bozor yonida'});
    expect(find.text('Tekshirilmoqda'), findsOneWidget);

    await press(tester, 'Mahsulot qo‘shish');
    await fillProduce(tester);
    await press(tester, 'Saqlash');
    expect(find.text('Mahsulot qo‘shildi.'), findsOneWidget);
    expect(find.text('Kartoshka'), findsOneWidget, reason: 'the product name became the title');
    expect(find.text('Hali bozorda emas'), findsOneWidget, reason: 'staff have not verified the farm');
    expect(lastBody(backend, 'POST', '/listings'), {
      'farmId': 'my-farm-0',
      'categoryId': 'potato',
      'title': 'Kartoshka',
      'description': '',
      'pricePerKg': 5500,
      'availableKg': 12000,
      'minimumKg': 500,
      'stepKg': 100,
      'harvestDate': DateTime.now().toIso8601String().substring(0, 10),
    });
  });

  testWidgets('A farmer accepts an order and marks it ready', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addOrder(sold: true);
    await open(tester, backend);
    expect(find.text('Registon oshxonasi'), findsOneWidget);
    expect(find.textContaining('Javob muddati'), findsOneWidget);
    await press(tester, 'Kartoshka, 500 kg');
    expect(find.text('Yangi buyurtma'), findsOneWidget);
    expect(find.text('Xaridor olib ketadi'), findsOneWidget);
    expect(find.text('Xaridorga qo‘ng‘iroq qilish'), findsOneWidget);
    expect(find.text('Buyurtmani bekor qilish'), findsNothing, reason: 'a new order is declined instead');
    await press(tester, 'Qabul qilish');
    await press(tester, 'Tayyor deb belgilash');
    expect(find.text('Olib ketishga tayyor'), findsNWidgets(2));
    expect(find.text('Mahsulotni oldim'), findsNothing, reason: 'only the buyer confirms');
    expect(find.text('Buyurtmani bekor qilish'), findsOneWidget);
    await back(tester);
    expect(find.text('Olib ketishga tayyor'), findsOneWidget);
  });

  testWidgets('A farmer who delivers marks the order on the way', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addOrder(sold: true, state: 'ACCEPTED', method: 'FARMER_DELIVERY');
    await open(tester, backend);
    await press(tester, 'Kartoshka, 500 kg');
    expect(find.text('O‘zingiz yetkazasiz'), findsOneWidget);
    await press(tester, 'Yo‘lga chiqdi deb belgilash');
    expect(find.text('Yo‘lda'), findsNWidgets(2));
  });

  testWidgets('A farmer declines an order without having to say why', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addOrder(sold: true);
    await open(tester, backend);
    await press(tester, 'Kartoshka, 500 kg');
    await press(tester, 'Rad etish');
    await press(tester, 'Orqaga');
    expect(backend.sent('POST', '/orders/order-0/decline'), isEmpty);
    await press(tester, 'Rad etish');
    await press(tester, 'Rad etish');
    expect(find.text('Rad etildi'), findsOneWidget);
    expect(find.text('Xaridorga qo‘ng‘iroq qilish'), findsNothing);
  });

  testWidgets('A farm that staff rejected shows why, and can be sent again', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm(status: 'REJECTED', reason: 'Manzil topilmadi');
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    expect(find.textContaining('Sabab: Manzil topilmadi'), findsOneWidget);
    await press(tester, 'Xo‘jalikni o‘zgartirish');
    await fill(tester, 'pickupPoint', 'Maktab yonida');
    await press(tester, 'Saqlash');
    expect(find.text('Tekshirilmoqda'), findsOneWidget);
  });

  testWidgets('Changing produce sends only what changed', (tester) async {
    phone(tester);
    final backend = FakeBackend()
      ..addFarm()
      ..addProduce();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    expect(find.text('Sotuvda'), findsOneWidget);
    await press(tester, 'Pushti pomidor');
    await fill(tester, 'pricePerKg', '9500');
    await press(tester, 'Yo‘q, vaqtincha to‘xtatish');
    await press(tester, 'Saqlash');
    expect(lastBody(backend, 'PATCH', '/listings/mine'), {'pricePerKg': 9500, 'paused': true});
    expect(find.text('To‘xtatilgan'), findsOneWidget);
  });

  testWidgets('Produce can run out, but its minimum cannot pass what is left', (tester) async {
    phone(tester);
    final backend = FakeBackend()
      ..addFarm()
      ..addProduce();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Pushti pomidor');
    await fill(tester, 'minimumKg', '3000');
    await fill(tester, 'stepKg', 'ellik');
    await press(tester, 'Saqlash');
    expect(find.text('Eng kam buyurtma mavjud miqdordan ko‘p bo‘lmasin.'), findsOneWidget);
    expect(find.text('Son bilan yozing, masalan 1 500.'), findsOneWidget);
    await fill(tester, 'minimumKg', '100');
    await fill(tester, 'stepKg', '50');
    await fill(tester, 'availableKg', '0');
    await press(tester, 'Saqlash');
    expect(lastBody(backend, 'PATCH', '/listings/mine'), {'availableKg': 0, 'version': 0});
    expect(find.text('Qolmagan'), findsOneWidget);
  });

  testWidgets('An order that comes while the farmer types does not lose stock', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    final produce = backend.addProduce();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Pushti pomidor');
    await fill(tester, 'pricePerKg', '9500');
    await fill(tester, 'availableKg', '2500');
    produce.addAll({'availableKg': 1200, 'version': 1});
    await press(tester, 'Saqlash');
    expect(find.textContaining('Hozir 1\u00A0200 kg bor'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '9500'), findsOneWidget, reason: 'the typed price stays');
    expect(produce['pricePerKg'], 9000);
    await fill(tester, 'availableKg', '1700');
    await press(tester, 'Saqlash');
    expect((produce['availableKg'], produce['pricePerKg']), (1700, 9500));
  });

  testWidgets('Half-written produce is there again after the app closes', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    expect(find.text('Boshidan boshlash'), findsNothing);
    await choose(tester, 'categoryId', 'Pomidor');
    await fill(tester, 'pricePerKg', '7000');
    await pickToday(tester);
    await tester.pumpWidget(const SizedBox());

    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    expect(find.text('Avval yozganlaringiz saqlab qolindi.'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '7000'), findsOneWidget);
    await fill(tester, 'availableKg', '900');
    await fill(tester, 'minimumKg', '100');
    await fill(tester, 'stepKg', '50');
    await press(tester, 'Saqlash');
    expect(lastBody(backend, 'POST', '/listings')['categoryId'], 'tomato');

    await press(tester, 'Mahsulot qo‘shish');
    expect(find.text('Boshidan boshlash'), findsNothing, reason: 'saved produce is no longer a draft');
  });

  testWidgets('A draft can be thrown away, and signing out forgets it', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    await choose(tester, 'categoryId', 'Pomidor');
    await back(tester);
    await press(tester, 'Mahsulot qo‘shish');
    await press(tester, 'Boshidan boshlash');
    expect(find.text('Pomidor'), findsNothing);
    expect(backend.store.values, isNot(contains('produce_draft')));

    await fill(tester, 'title', 'Olma');
    await back(tester);
    expect(backend.store.values, contains('produce_draft'));
    await press(tester, 'Hisob');
    await press(tester, 'Hisobdan chiqish');
    await press(tester, 'Hisobdan chiqish');
    expect(backend.store.values, isNot(contains('produce_draft')));
  });

  testWidgets('After a lost answer, saving again adds the produce once', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    await fillProduce(tester);
    backend.after = (request) {
      if (request.method == 'POST') throw FakeBackend.lostConnection;
    };
    await press(tester, 'Saqlash');
    expect(find.textContaining('ikkinchi marta qo‘shilmaydi'), findsOneWidget);
    backend.after = null;
    await press(tester, 'Saqlash');
    expect(find.text('Mahsulot qo‘shildi.'), findsOneWidget);
    expect(backend.sent('POST', '/listings'), hasLength(1));
  });

  testWidgets('A person with two farms says which one sells', (tester) async {
    phone(tester);
    final backend = FakeBackend()
      ..addFarm()
      ..addFarm();
    await open(tester, backend);
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    await fillProduce(tester);
    await press(tester, 'Saqlash');
    expect(find.text('To‘ldirilishi shart.'), findsOneWidget);
    await choose(tester, 'farmId', 'Oqtepa 1');
    await press(tester, 'Saqlash');
    expect(lastBody(backend, 'POST', '/listings')['farmId'], 'my-farm-1');
  });

  testWidgets('The app opens on the side the person chose last', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    await open(tester, backend);
    await press(tester, 'Hisob');
    expect(find.text('Oqtepa 0'), findsOneWidget);
    await press(tester, 'Sotib olaman');
    expect(find.text('To‘g‘ridan-to‘g‘ri fermerdan oling'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(await backend.app(signedIn: true));
    await tester.pumpAndSettle();
    expect(find.text('To‘g‘ridan-to‘g‘ri fermerdan oling'), findsOneWidget);
  });

  for (final language in ['uz', 'ru']) {
    testWidgets('Every selling screen fits a small phone with large text, in $language', (tester) async {
      phone(tester, size: const Size(320, 568), text: 2);
      final backend = FakeBackend()
        ..addFarm()
        ..addProduce()
        ..addFarm(status: 'REJECTED', reason: 'Manzil topilmadi')
        ..addOrder(sold: true)
        ..addOrder(sold: true, state: 'ACCEPTED', method: 'FARMER_DELIVERY')
        ..addOrder(sold: true, state: 'EXPIRED');
      backend.listings.last['photos'] = ['a', 'b', 'c', 'd'];
      await open(tester, backend, language: language);
      final text = tester.element(find.byType(NavigationBar)).text;

      // Any overflow fails the test by itself.
      await press(tester, 'Kartoshka, 500 ${language == 'uz' ? 'kg' : 'кг'}');
      await back(tester);
      final waiting = find.text(text.statusWaiting);
      await tester.scrollUntilVisible(waiting, 100, scrollable: find.byType(Scrollable).first);
      await tester.tap(waiting);
      await tester.pumpAndSettle();
      await press(tester, text.declineOrder);
      await press(tester, text.cancel);
      await press(tester, text.acceptOrder);
      await press(tester, text.markReady);
      await back(tester);

      await tester.tap(find.byIcon(Icons.eco_outlined));
      await tester.pumpAndSettle();
      await press(tester, 'Pushti pomidor');
      await press(tester, text.addPhoto);
      await tester.tapAt(const Offset(10, 30));
      await tester.pumpAndSettle();
      await press(tester, text.pauseNow);
      await press(tester, text.save);
      await press(tester, text.editFarm);
      await back(tester);
      await press(tester, text.addProduce);
      await press(tester, text.save);
      expect(find.text(text.fillIn), findsWidgets);
      await back(tester);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await press(tester, text.addFarm);
    });
  }

  testWidgets('Every selling button is big enough to press and has a name', (tester) async {
    phone(tester);
    final names = tester.ensureSemantics();
    final backend = FakeBackend()
      ..addFarm()
      ..addProduce()
      ..addOrder(sold: true);
    backend.listings.last['photos'] = ['a', 'b', 'c', 'd'];
    await open(tester, backend);
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await check();
    await press(tester, 'Kartoshka, 500 kg');
    await check();
    await back(tester);
    await press(tester, 'Mahsulotlarim');
    await check();
    await press(tester, 'Pushti pomidor');
    await check();
    names.dispose();
  });
}
