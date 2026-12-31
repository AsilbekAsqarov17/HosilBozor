import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'store.dart';

/// An answer that was not a success. [message] is already in the person's language.
class ApiProblem implements Exception {
  const ApiProblem(this.code, {this.message, this.fields = const {}, this.status});

  static const noConnection = ApiProblem('no_connection');

  final String code;
  final String? message;
  final Map<String, String> fields;
  final int? status;

  /// False when the backend may have done the work even though no clear answer came back.
  bool get isFinal => status != null && status! < 500;

  @override
  String toString() => 'ApiProblem($code, $status)';
}

/// Talks to the backend and keeps the session alive.
class Api {
  Api({required this.address, required this._client, required this._store});

  static const _refreshKey = 'refresh_token';
  static const _wait = Duration(seconds: 15);

  /// A photo takes a while on a slow connection.
  static const _photoWait = Duration(seconds: 90);

  final Uri address;
  final http.Client _client;
  final Store _store;

  String language = 'uz';

  /// Called when the backend ends the session, for example after 30 days without use.
  void Function()? onSessionEnded;

  String? _refreshToken;
  String? _accessToken;
  DateTime _accessUntil = DateTime(0);
  Future<void>? _refreshing;

  /// Orders sent without a clear answer. Sending one again uses the same key, so it is created only once.
  final _unansweredOrders = <String, String>{};

  bool get signedIn => _refreshToken != null;

  Future<void> restore() async => _refreshToken = await _store.read(_refreshKey);

  Future<void> requestCode(String phone) => _send('POST', '/auth/otp/request', body: {'phone': phone}, open: true);

  Future<void> signIn(String phone, String code) async =>
      _keep(await _send('POST', '/auth/otp/verify', body: {'phone': phone, 'code': code}, open: true));

  Future<void> signOut() async {
    final token = _refreshToken;
    await _forget();
    if (token == null) return;
    try {
      await _send('POST', '/auth/logout', body: {'refreshToken': token}, open: true);
    } on ApiProblem {
      // The phone has already forgotten the session, and the backend ends it later by itself.
    }
  }

  Future<Profile> me() async => Profile.from(await _send('GET', '/me'));

  Future<Profile> changeMe({String? name, String? language}) async =>
      Profile.from(await _send('PATCH', '/me', body: {'name': ?name, 'language': ?language}));

  Future<TelegramStatus> telegram() async => TelegramStatus.from(await _send('GET', '/me/telegram'));

  /// A link to the Hosil bot that connects this person. It works once, for 15 minutes.
  Future<String> inviteTelegram() async => (await _send('POST', '/me/telegram/invite'))['url'];

  Future<TelegramStatus> disconnectTelegram() async =>
      TelegramStatus.from(await _send('DELETE', '/me/telegram'));

  Future<List<Category>> categories() async => _list(await _send('GET', '/categories'), Category.from);

  Future<PageOf<Listing>> listings(Search search, {int page = 0}) async =>
      _page(await _send('GET', '/listings', query: {...search.toQuery(), 'page': '$page'}), Listing.from);

  Future<Listing> listing(String id) async => Listing.from(await _send('GET', '/listings/$id'));

  Future<List<Business>> businesses() async => _list(await _send('GET', '/businesses'), Business.from);

  /// Adds a business, or changes the one with this [id].
  Future<Business> saveBusiness(
          {String? id,
          required String name,
          required BusinessType type,
          required Region region,
          required String address}) async =>
      Business.from(await _send(id == null ? 'POST' : 'PATCH', id == null ? '/businesses' : '/businesses/$id',
          body: {'name': name, 'type': type.code, 'region': region.code, 'address': address}));

  Future<List<Farm>> farms() async => _list(await _send('GET', '/me/farms'), Farm.from);

  /// Adds a farm, or changes the one with this [id].
  Future<Farm> saveFarm(
          {String? id,
          required String name,
          required Region region,
          required String district,
          required String pickupPoint}) async =>
      Farm.from(await _send(id == null ? 'POST' : 'PATCH', id == null ? '/farms' : '/farms/$id',
          body: {'name': name, 'region': region.code, 'district': district, 'pickupPoint': pickupPoint}));

  /// Everything the farm sells, also what buyers cannot see now.
  Future<List<Listing>> farmListings(String farmId) async =>
      _list(await _send('GET', '/farms/$farmId/listings'), Listing.from);

  Future<Listing> addListing(String farmId, String categoryId, Produce produce) async => Listing.from(await _send(
      'POST', '/listings', body: {'farmId': farmId, 'categoryId': categoryId, ...produce.toJson()}));

  Future<Listing> changeListing(Listing listing, Produce produce) async {
    final changes = produce.changesTo(listing);
    return changes.isEmpty ? listing : Listing.from(await _send('PATCH', '/listings/${listing.id}', body: changes));
  }

  /// Where to load a photo from. Anyone may, without a session.
  String photo(String id, {bool small = false}) =>
      '${address.resolve('/api/v1/photos/$id${small ? '/small' : ''}')}';

  /// Sending the same photo again needs the same [key].
  Future<Listing> addPhoto(String listingId, Uint8List photo, {required String key}) async => Listing.from(
      await _send('POST', '/listings/$listingId/photos', photo: photo, headers: {'Idempotency-Key': key}));

  Future<Listing> removePhoto(String listingId, String id) async =>
      Listing.from(await _send('DELETE', '/listings/$listingId/photos/$id'));

  Future<Order> placeOrder(NewOrder order) async {
    final body = order.toJson();
    final text = jsonEncode(body);
    final key = _unansweredOrders.putIfAbsent(text, newKey);
    try {
      final placed = Order.from(await _send('POST', '/orders', body: body, headers: {'Idempotency-Key': key}));
      _unansweredOrders.remove(text);
      return placed;
    } on ApiProblem catch (problem) {
      if (problem.isFinal) _unansweredOrders.remove(text);
      rethrow;
    }
  }

  /// Orders the person placed, or with [sold] the ones their farms got.
  Future<PageOf<Order>> orders({bool sold = false, int page = 0}) async =>
      _page(await _send('GET', '/orders', query: {'as': sold ? 'FARM' : 'BUYER', 'page': '$page'}), Order.from);

  Future<Order> order(String id) async => Order.from(await _send('GET', '/orders/$id'));

  Future<Order> cancelOrder(String id, String reason) => _step(id, 'cancel', {'reason': reason});
  Future<Order> receiveOrder(String id) => _step(id, 'receive');
  Future<Order> acceptOrder(String id) => _step(id, 'accept');
  Future<Order> declineOrder(String id, String reason) => _step(id, 'decline', {'reason': reason});
  Future<Order> readyOrder(String id) => _step(id, 'ready');
  Future<Order> dispatchOrder(String id) => _step(id, 'dispatch');

  Future<Order> _step(String id, String step, [Json? body]) async =>
      Order.from(await _send('POST', '/orders/$id/$step', body: body));

  /// [open] calls never carry a session.
  Future<dynamic> _send(String method, String path,
      {Map<String, String>? query,
      Json? body,
      Uint8List? photo,
      Map<String, String> headers = const {},
      bool open = false}) async {
    Future<http.Response> attempt(String? token) async {
      final url = address.resolve('/api/v1$path').replace(queryParameters: query);
      final http.BaseRequest request;
      if (photo != null) {
        request = http.MultipartRequest(method, url)
          ..files.add(http.MultipartFile.fromBytes('photo', photo, filename: 'photo.jpg'));
      } else {
        final plain = request = http.Request(method, url);
        if (body != null) {
          plain.headers['Content-Type'] = 'application/json';
          plain.body = jsonEncode(body);
        }
      }
      request.headers
          .addAll({'Accept-Language': language, ...headers, if (token != null) 'Authorization': 'Bearer $token'});
      try {
        return await _client
            .send(request)
            .then(http.Response.fromStream)
            .timeout(photo == null ? _wait : _photoWait);
      } on http.ClientException {
        throw ApiProblem.noConnection;
      } on TimeoutException {
        throw ApiProblem.noConnection;
      }
    }

    final token = open ? null : await _token();
    var response = await attempt(token);
    if (response.statusCode == 401 && token != null) {
      if (_accessToken == token) _accessToken = null;
      response = await attempt(await _token());
    }
    return _read(response);
  }

  static dynamic _read(http.Response response) {
    dynamic json;
    try {
      json = response.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiProblem('bad_answer', status: response.statusCode < 400 ? null : response.statusCode);
    }
    if (response.statusCode < 400) return json;
    if (json is! Json) throw ApiProblem('bad_answer', status: response.statusCode);
    throw ApiProblem(json['code'] ?? 'bad_answer',
        message: json['message'],
        fields: Map<String, String>.from(json['fields'] ?? const {}),
        status: response.statusCode);
  }

  /// A token that still works, or null for someone who is not signed in.
  Future<String?> _token() async {
    if (_refreshToken == null) return null;
    if (_accessToken == null || DateTime.now().isAfter(_accessUntil)) {
      // Calls made at the same time share one refresh.
      await (_refreshing ??= _refresh().whenComplete(() => _refreshing = null));
    }
    return _accessToken;
  }

  Future<void> _refresh() async {
    final used = _refreshToken;
    try {
      final tokens = await _send('POST', '/auth/token/refresh', body: {'refreshToken': used}, open: true);
      if (_refreshToken == used) await _keep(tokens);
    } on ApiProblem catch (problem) {
      if (problem.status != 401) rethrow;
      if (_refreshToken == used) {
        await _forget();
        onSessionEnded?.call();
      }
    }
  }

  Future<void> _keep(dynamic tokens) async {
    _accessToken = tokens['accessToken'];
    _accessUntil = DateTime.now().add(Duration(seconds: tokens['expiresInSeconds'] - 30));
    _refreshToken = tokens['refreshToken'];
    await _store.write(_refreshKey, _refreshToken);
  }

  Future<void> _forget() async {
    _refreshToken = null;
    _accessToken = null;
    _unansweredOrders.clear();
    await _store.write(_refreshKey, null);
  }

  static List<T> _list<T>(dynamic json, T Function(Json) read) => [for (final item in json) read(item)];

  static PageOf<T> _page<T>(dynamic json, T Function(Json) read) => PageOf(_list(json['items'], read), json['total']);
}

/// A random UUID, version 4.
String newKey() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = bytes[6] & 0x0f | 0x40;
  bytes[8] = bytes[8] & 0x3f | 0x80;
  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  return [hex.substring(0, 8), hex.substring(8, 12), hex.substring(12, 16), hex.substring(16, 20), hex.substring(20)]
      .join('-');
}
