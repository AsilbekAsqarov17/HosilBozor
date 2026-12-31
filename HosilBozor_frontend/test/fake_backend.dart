import 'dart:convert';

import 'package:hosil_bozor/app.dart';
import 'package:hosil_bozor/data/api.dart';
import 'package:hosil_bozor/data/app_state.dart';
import 'package:hosil_bozor/data/models.dart';
import 'package:hosil_bozor/data/store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemoryStore implements Store {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

/// Answers like the real backend, for the calls the app makes.
class FakeBackend {
  FakeBackend() {
    client = MockClient(_answer);
  }

  static const code = '123456';

  late final MockClient client;
  final store = MemoryStore();
  final requests = <http.Request>[];
  final listings = [
    listing('potato', 'Kartoshka', price: 5500, available: 12000, minimum: 500, step: 100),
    listing('tomato', 'Issiqxona pomidori', price: 18000, available: 3000, minimum: 100, step: 50),
  ];
  final businesses = <Json>[];
  final farms = <Json>[];

  /// Uploaded photos by the key the app sent.
  final photos = <String, List<int>>{};

  /// Orders by the key the app sent.
  final orders = <String, Json>{};
  /// The bot, and whether the person connected it.
  bool telegramAvailable = false;
  bool telegramConnected = false;
  String? name;
  String language = 'uz';

  /// The only tokens that work now. Each refresh makes new ones.
  String access = 'access-0';
  String refresh = 'refresh-0';
  int refreshes = 0;

  /// Runs before the real answer. An answer here is sent instead.
  http.Response? Function(http.Request request)? before;

  /// Runs after the work is done, so that throwing loses the answer but keeps the work.
  void Function(http.Request request)? after;

  static Json listing(String category, String title,
          {required num price,
          required num available,
          required num minimum,
          required num step,
          String farm = 'farm'}) =>
      {
        'id': 'listing-$category',
        'title': title,
        'description': 'Toza va saralangan.',
        'categoryId': category,
        'categoryNameUz': title,
        'categoryNameRu': title,
        'pricePerKg': price,
        'availableKg': available,
        'minimumKg': minimum,
        'stepKg': step,
        'harvestDate': '2026-09-15',
        'status': 'ACTIVE',
        'hiddenReason': null,
        'createdAt': '2026-12-30T08:00:00Z',
        'version': 0,
        'photos': <String>[],
        'farm': {'id': farm, 'name': 'Zarafshon', 'region': 'SAMARKAND', 'district': 'Urgut'},
      };

  static http.Response json(Object? body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

  static http.Response problem(int status, String code, [String message = 'xabar']) =>
      json({'code': code, 'message': message, 'fields': <String, String>{}}, status);

  static http.ClientException get lostConnection => http.ClientException('lost');

  Iterable<http.Request> sent(String method, String path) =>
      requests.where((request) => request.method == method && request.url.path == '/api/v1$path');

  /// The app as it opens on a phone. A signed-in person has a session saved from before.
  Future<AppState> open({bool signedIn = false, String language = 'uz'}) async {
    if (signedIn) store.values['refresh_token'] = refresh;
    final state = AppState(Api(address: Uri.parse('http://test'), client: client, store: store), store);
    await state.restore(language);
    return state;
  }

  Future<HosilApp> app({bool signedIn = false, String language = 'uz'}) async =>
      HosilApp(await open(signedIn: signedIn, language: language));

  void addBusiness() => businesses.add(
      {'id': 'business-0', 'name': 'Registon oshxonasi', 'type': 'RESTAURANT', 'region': 'SAMARKAND', 'address': 'Registon 1'});

  /// The farm of the person who uses the app.
  Json addFarm({String status = 'VERIFIED', String? reason}) {
    farms.add({
      'id': 'my-farm-${farms.length}',
      'name': 'Oqtepa ${farms.length}',
      'region': 'SAMARKAND',
      'district': 'Urgut',
      'pickupPoint': 'Bog‘ ko‘chasi 5',
      'status': status,
      'rejectionReason': reason,
    });
    return farms.last;
  }

  Json addProduce() {
    listings.add(listing('tomato', 'Pushti pomidor',
        price: 9000, available: 2000, minimum: 100, step: 50, farm: farms.last['id']));
    return listings.last..['id'] = 'mine';
  }

  Json addOrder({bool sold = false, String state = 'PLACED', String delivery = 'PENDING', String method = 'PICKUP', String? reason}) =>
      orders['key-${orders.length}'] = _order('order-${orders.length}', 500, method, null)
        ..['side'] = sold ? 'FARM' : 'BUYER'
        ..['state'] = state
        ..['delivery']['state'] = delivery
        ..['history'] = [
          if (reason != null) {'change': state, 'side': 'FARM', 'reason': reason, 'at': '2026-12-30T10:00:00Z'},
        ];

  Json _order(String id, num quantity, String method, String? destination) => {
        'id': id,
        'side': 'BUYER',
        'state': 'PLACED',
        'listingId': 'listing-potato',
        'productName': 'Kartoshka',
        'quantityKg': quantity,
        'pricePerKg': 5500,
        'total': quantity * 5500,
        'createdAt': '2026-12-30T09:00:00Z',
        'answerBy': '2026-12-31T09:00:00Z',
        'business': {'id': 'business-0', 'name': 'Registon oshxonasi', 'type': 'RESTAURANT'},
        'farm': {'id': 'farm', 'name': 'Zarafshon'},
        'delivery': {
          'method': method,
          'state': 'PENDING',
          'pickupPlace': 'Urgut, Bog‘ ko‘chasi 5',
          'destination': destination,
        },
        'contact': {'name': 'Karim', 'phone': '+998901112233'},
        'history': <Json>[],
      };

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final instead = before?.call(request);
    if (instead != null) return instead;
    final response = _work(request);
    after?.call(request);
    return response;
  }

  Json get _tokens => {'accessToken': access, 'expiresInSeconds': 900, 'refreshToken': refresh};

  http.Response _work(http.Request request) {
    final path = request.url.path.replaceFirst('/api/v1', '');
    final body = request.headers['content-type']?.startsWith('application/json') ?? false
        ? jsonDecode(request.body) as Json
        : const <String, dynamic>{};
    final token = request.headers['Authorization'];
    if (token != null && token != 'Bearer $access') return problem(401, 'unauthorized');
    final open = path.startsWith('/auth/') ||
        path == '/categories' ||
        (request.method == 'GET' && path.startsWith('/listings'));
    if (!open && token == null) return problem(401, 'unauthorized');

    final parts = path.split('/').skip(1).toList();
    switch ((request.method, parts)) {
      case ('POST', ['auth', 'otp', 'request']):
        return http.Response('', 202);
      case ('POST', ['auth', 'otp', 'verify']):
        return body['code'] == code ? json(_tokens) : problem(422, 'invalid_code', 'Kod noto‘g‘ri');
      case ('POST', ['auth', 'token', 'refresh']):
        if (body['refreshToken'] != refresh) return problem(401, 'session_expired');
        refreshes++;
        access = 'access-$refreshes';
        refresh = 'refresh-$refreshes';
        return json(_tokens);
      case ('POST', ['auth', 'logout']):
        return http.Response('', 204);
      case ('GET', ['categories']):
        return json([
          {'id': 'vegetables', 'parentId': null, 'nameUz': 'Sabzavotlar', 'nameRu': 'Овощи'},
          {'id': 'tomato', 'parentId': 'vegetables', 'nameUz': 'Pomidor', 'nameRu': 'Помидоры'},
          {'id': 'potato', 'parentId': 'vegetables', 'nameUz': 'Kartoshka', 'nameRu': 'Картофель'},
        ]);
      case ('GET', ['listings']):
        final query = request.url.queryParameters;
        final found = [
          for (final listing in listings)
            if ((query['category'] == null || query['category'] == listing['categoryId']) &&
                (listing['title'] as String).toLowerCase().contains((query['q'] ?? '').toLowerCase()))
              listing,
        ];
        return json(_page(found, query));
      case ('GET', ['listings', final id]):
        final found = listings.where((listing) => listing['id'] == id);
        return found.isEmpty ? problem(404, 'not_found') : json(found.first);
      case ('GET', ['me']):
        return json(_me);
      case ('GET', ['me', 'telegram']):
        return json(_telegram);
      case ('POST', ['me', 'telegram', 'invite']):
        return json({'url': 'https://t.me/hosil_test_bot?start=code'});
      case ('DELETE', ['me', 'telegram']):
        telegramConnected = false;
        return json(_telegram);
      case ('PATCH', ['me']):
        name = body['name'] ?? name;
        language = body['language'] ?? language;
        return json(_me);
      case ('GET', ['businesses']):
        return json(businesses);
      case ('POST', ['businesses']):
        businesses.add({...body, 'id': 'business-${businesses.length}'});
        return json(businesses.last, 201);
      case ('PATCH', ['businesses', final id]):
        return json(businesses.firstWhere((business) => business['id'] == id)..addAll(body));
      case ('GET', ['me', 'farms']):
        return json(farms);
      case ('POST', ['farms']):
        return json(addFarm(status: 'PENDING')..addAll(body), 201);
      case ('PATCH', ['farms', final id]):
        final farm = farms.firstWhere((farm) => farm['id'] == id)..addAll(body);
        if (farm['status'] == 'REJECTED') farm.addAll({'status': 'PENDING', 'rejectionReason': null});
        return json(farm);
      case ('GET', ['farms', final id, 'listings']):
        return json([
          for (final listing in listings)
            if (listing['farm']['id'] == id) listing,
        ]);
      case ('POST', ['listings']):
        listings.add(listing(body['categoryId'], body['title'],
            price: body['pricePerKg'],
            available: body['availableKg'],
            minimum: body['minimumKg'],
            step: body['stepKg'],
            farm: body['farmId'])
          ..addAll({
            'id': 'listing-${listings.length}',
            'description': body['description'] == '' ? null : body['description'],
            'harvestDate': body['harvestDate'],
          }));
        return json(listings.last, 201);
      case ('PATCH', ['listings', final id]):
        final listing = listings.firstWhere((listing) => listing['id'] == id);
        if (body['availableKg'] != null && body['version'] != listing['version']) return problem(409, 'conflict');
        if (body['paused'] != null) listing['status'] = body['paused'] ? 'PAUSED' : 'ACTIVE';
        return json(listing
          ..addAll({...body}..remove('paused'))
          ..['version'] = (listing['version'] as int) + 1);
      case ('POST', ['listings', final id, 'photos']):
        final listing = listings.firstWhere((listing) => listing['id'] == id);
        final key = request.headers['Idempotency-Key']!;
        if (!photos.containsKey(key)) {
          photos[key] = request.bodyBytes;
          (listing['photos'] as List).add('photo-${photos.length}');
        }
        return json(listing, 201);
      case ('DELETE', ['listings', final id, 'photos', final photo]):
        final listing = listings.firstWhere((listing) => listing['id'] == id);
        (listing['photos'] as List).remove(photo);
        return json(listing);
      case ('POST', ['orders']):
        final key = request.headers['Idempotency-Key']!;
        return json(
            orders.putIfAbsent(key,
                () => _order('order-${orders.length}', body['quantityKg'], body['deliveryMethod'], body['destination'])),
            201);
      case ('GET', ['orders']):
        return json(_page([
          for (final order in orders.values)
            if (order['side'] == request.url.queryParameters['as']) {...order, 'contact': null, 'history': null},
        ], request.url.queryParameters));
      case ('GET', ['orders', final id]):
        return json(_find(id));
      case ('POST', ['orders', final id, 'accept']):
        return json(_find(id)..['state'] = 'ACCEPTED');
      case ('POST', ['orders', final id, 'ready']):
        return json(_find(id)..['delivery']['state'] = 'READY_FOR_PICKUP');
      case ('POST', ['orders', final id, 'dispatch']):
        return json(_find(id)..['delivery']['state'] = 'ON_THE_WAY');
      case ('POST', ['orders', final id, 'decline']):
        return json(_find(id)
          ..['state'] = 'DECLINED'
          ..['contact'] = null
          ..['history'] = [
            {'change': 'DECLINED', 'side': 'FARM', 'reason': body['reason'], 'at': '2026-12-30T10:00:00Z'},
          ]);
      case ('POST', ['orders', final id, 'cancel']):
        return json(_find(id)
          ..['state'] = 'CANCELLED'
          ..['contact'] = null
          ..['history'] = [
            {'change': 'CANCELLED', 'side': 'BUYER', 'reason': body['reason'], 'at': '2026-12-30T10:00:00Z'},
          ]);
      case ('POST', ['orders', final id, 'receive']):
        return json(_find(id)..['state'] = 'COMPLETED');
      default:
        throw StateError('${request.method} ${request.url}');
    }
  }

  Json get _me => {'id': 'me', 'phone': '+998901234567', 'name': name, 'language': language, 'role': 'USER'};

  Json get _telegram => {'available': telegramAvailable, 'connected': telegramConnected};

  Json _find(String id) => orders.values.firstWhere((order) => order['id'] == id);

  static Json _page(List<Json> all, Map<String, String> query) {
    final page = int.parse(query['page'] ?? '0');
    return {'items': all.skip(page * 20).take(20).toList(), 'page': page, 'size': 20, 'total': all.length};
  }
}
