import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_bozor/data/amount.dart';
import 'package:hosil_bozor/data/api.dart';
import 'package:hosil_bozor/data/models.dart';

import 'fake_backend.dart';

void main() {
  const order = NewOrder(
      businessId: 'business-0',
      listingId: 'listing-potato',
      quantity: Amount(50000),
      pricePerKg: Amount(550000),
      method: DeliveryMethod.pickup);

  group('Amount', () {
    test('is written with spaces and a comma', () {
      expect(Amount.of(5500).text, '5\u00A0500');
      expect(Amount.of(2750000).text, '2\u00A0750\u00A0000');
      expect(Amount.of(0.5).text, '0,5');
      expect(Amount.of(999.05).text, '999,05');
    });

    test('multiplies without rounding mistakes', () {
      expect(Amount.of(0.1).times(Amount.of(3)), Amount.of(0.3));
      expect(Amount.of(18000).times(Amount.of(150)), Amount.of(2700000));
    });

    test('is read from what people type', () {
      expect(Amount.parse('1 500'), Amount.of(1500));
      expect(Amount.parse('1\u00A0500,5'), Amount.of(1500.5));
      for (final wrong in ['', 'abc', '-5', '0', '1e400', 'NaN', '99999999999']) {
        expect(Amount.parse(wrong), isNull, reason: wrong);
      }
      expect(Amount.parse('0', zero: true), Amount.of(0));
      expect(Amount.parse('-1', zero: true), isNull);
    });
  });

  group('Quantity', () {
    Listing listing(num available, num minimum, num step) => Listing.from(
        FakeBackend.listing('potato', 'Kartoshka', price: 1, available: available, minimum: minimum, step: step));

    test('stops at the last whole step', () {
      expect(listing(1000, 300, 250).maximum, Amount.of(800));
      expect(listing(300, 300, 250).maximum, Amount.of(300));
    });

    test('moves to the nearest amount the farmer sells', () {
      final potatoes = listing(1000, 300, 250);
      expect(potatoes.nearestTo(Amount.of(1)), Amount.of(300));
      expect(potatoes.nearestTo(Amount.of(600)), Amount.of(550));
      expect(potatoes.nearestTo(Amount.of(5000)), Amount.of(800));
    });

    test('cannot be ordered when less than the minimum is left', () {
      expect(listing(200, 300, 250).canOrder, isFalse);
      expect(listing(200, 300, 250).nearestTo(Amount.of(200)), Amount.of(300));
    });
  });

  group('A change to produce', () {
    final listing =
        Listing.from(FakeBackend.listing('potato', 'Kartoshka', price: 5500, available: 900, minimum: 100, step: 50));
    Produce typed({num price = 5500, num available = 900, String description = 'Toza va saralangan.'}) => Produce(
        title: 'Kartoshka',
        description: description,
        pricePerKg: Amount.of(price),
        available: Amount.of(available),
        minimum: Amount.of(100),
        step: Amount.of(50),
        harvestDate: DateTime(2026, 9, 15));

    test('holds nothing when nothing is different', () => expect(typed().changesTo(listing), isEmpty));

    test('holds the version only when the stock is different', () {
      expect(typed(price: 6000).changesTo(listing), {'pricePerKg': 6000});
      expect(typed(available: 0).changesTo(listing), {'availableKg': 0, 'version': 0});
    });

    test('removes a description with an empty one',
        () => expect(typed(description: '').changesTo(listing), {'description': ''}));
  });

  group('Session', () {
    test('is refreshed once for calls made at the same time', () async {
      final backend = FakeBackend();
      final state = await backend.open(signedIn: true);
      await Future.wait([state.api.me(), state.api.businesses(), state.api.orders()]);
      expect(backend.refreshes, 1);
      expect(backend.store.values['refresh_token'], 'refresh-1');
    });

    test('is refreshed when the backend stops accepting the token early', () async {
      final backend = FakeBackend();
      final state = await backend.open(signedIn: true);
      await state.api.me();
      backend.access = 'changed';
      await state.api.me();
      expect(backend.refreshes, 2);
    });

    test('that has ended signs the person out, and the market still opens', () async {
      final backend = FakeBackend();
      final state = await backend.open(signedIn: true);
      backend.refresh = 'someone-else';
      expect((await state.api.listings(const Search())).items, hasLength(2));
      expect(state.signedIn, isFalse);
      expect(backend.store.values, isNot(contains('refresh_token')));
    });

    test('survives a lost connection', () async {
      final backend = FakeBackend();
      final state = await backend.open(signedIn: true);
      backend.before = (_) => throw FakeBackend.lostConnection;
      await expectLater(state.api.me(), throwsA(same(ApiProblem.noConnection)));
      expect(state.signedIn, isTrue);
      backend.before = null;
      expect((await state.api.me()).phone, '+998901234567');
    });

    test('is forgotten on the phone even if signing out cannot reach the backend', () async {
      final backend = FakeBackend();
      final state = await backend.open(signedIn: true);
      backend.before = (_) => throw FakeBackend.lostConnection;
      await state.signOut();
      expect(state.signedIn, isFalse);
      expect(backend.store.values, isNot(contains('refresh_token')));
    });
  });

  group('Placing an order', () {
    test('again after a lost answer creates one order', () async {
      final backend = FakeBackend()
        ..after = (request) {
          if (request.url.path.endsWith('/orders')) throw FakeBackend.lostConnection;
        };
      final state = await backend.open(signedIn: true);
      await expectLater(state.api.placeOrder(order), throwsA(isA<ApiProblem>()));
      backend.after = null;
      await state.api.placeOrder(order);
      expect(backend.sent('POST', '/orders'), hasLength(2));
      expect(backend.orders, hasLength(1));
    });

    test('again after a clear answer creates another order', () async {
      final backend = FakeBackend();
      final state = await backend.open(signedIn: true);
      await state.api.placeOrder(order);
      await state.api.placeOrder(order);
      expect(backend.orders, hasLength(2));
    });

    test('sends a proper UUID as its key', () async {
      final backend = FakeBackend();
      await (await backend.open(signedIn: true)).api.placeOrder(order);
      expect(backend.orders.keys.single,
          matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    });
  });

  test('The chosen language is kept and sent to the backend', () async {
    final backend = FakeBackend();
    final state = await backend.open(signedIn: true);
    await state.speak('ru');
    expect(backend.language, 'ru');
    await state.api.categories();
    expect(backend.requests.last.headers['Accept-Language'], 'ru');
    expect((await backend.open(signedIn: true)).language, 'ru');
  });
}
