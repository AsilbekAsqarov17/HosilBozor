import 'amount.dart';

typedef Json = Map<String, dynamic>;

enum Region {
  andijan('ANDIJAN'),
  bukhara('BUKHARA'),
  fergana('FERGANA'),
  jizzakh('JIZZAKH'),
  karakalpakstan('KARAKALPAKSTAN'),
  kashkadarya('KASHKADARYA'),
  khorezm('KHOREZM'),
  namangan('NAMANGAN'),
  navoi('NAVOI'),
  samarkand('SAMARKAND'),
  sirdarya('SIRDARYA'),
  surkhandarya('SURKHANDARYA'),
  tashkentCity('TASHKENT_CITY'),
  tashkentRegion('TASHKENT_REGION');

  const Region(this.code);

  final String code;

  static Region of(String code) => values.firstWhere((region) => region.code == code);
}

/// Whether news about orders can arrive in Telegram, and whether it does.
class TelegramStatus {
  TelegramStatus.from(Json json)
      : available = json['available'],
        connected = json['connected'];

  final bool available;
  final bool connected;
}

class Category {
  Category.from(Json json)
      : id = json['id'],
        parentId = json['parentId'],
        nameUz = json['nameUz'],
        nameRu = json['nameRu'];

  final String id;
  final String? parentId;
  final String nameUz;
  final String nameRu;

  String name(String language) => language == 'ru' ? nameRu : nameUz;
}

/// Hidden means that staff took it off the market.
enum ListingStatus {
  active('ACTIVE'),
  paused('PAUSED'),
  hidden('HIDDEN');

  const ListingStatus(this.code);

  final String code;
}

class Listing {
  Listing.from(Json json)
      : id = json['id'],
        title = json['title'],
        description = json['description'],
        categoryId = json['categoryId'],
        pricePerKg = Amount.of(json['pricePerKg']),
        available = Amount.of(json['availableKg']),
        minimum = Amount.of(json['minimumKg']),
        step = Amount.of(json['stepKg']),
        harvestDate = DateTime.parse(json['harvestDate']),
        status = ListingStatus.values.firstWhere((status) => status.code == json['status']),
        hiddenReason = json['hiddenReason'],
        version = json['version'],
        photos = List<String>.from(json['photos']),
        farmName = json['farm']['name'],
        region = Region.of(json['farm']['region']),
        district = json['farm']['district'];

  final String id;
  final String title;
  final String? description;
  final String categoryId;
  final Amount pricePerKg;
  final Amount available;
  final Amount minimum;
  final Amount step;
  final DateTime harvestDate;
  final ListingStatus status;
  final String? hiddenReason;

  /// Rises with every change, so that an old screen cannot overwrite stock an order has reserved.
  final int version;

  /// The ids of its photos. The first one stands for the listing.
  final List<String> photos;
  final String farmName;
  final Region region;
  final String district;

  bool get canOrder => !(available < minimum);

  /// The backend accepts the minimum plus whole steps, up to what is available.
  Amount get maximum => canOrder ? _stepsAbove((available - minimum).hundredths ~/ step.hundredths) : minimum;

  Amount nearestTo(Amount wanted) {
    if (wanted < minimum) return minimum;
    if (wanted > maximum) return maximum;
    return _stepsAbove(((wanted - minimum).hundredths / step.hundredths).round());
  }

  Amount _stepsAbove(int steps) => Amount(minimum.hundredths + steps * step.hundredths);
}

/// What a farmer writes about produce.
class Produce {
  const Produce({
    required this.title,
    required this.description,
    required this.pricePerKg,
    required this.available,
    required this.minimum,
    required this.step,
    required this.harvestDate,
    this.paused = false,
  });

  Produce.of(Listing listing)
      : title = listing.title,
        description = listing.description ?? '',
        pricePerKg = listing.pricePerKg,
        available = listing.available,
        minimum = listing.minimum,
        step = listing.step,
        harvestDate = listing.harvestDate,
        paused = listing.status == ListingStatus.paused;

  final String title;

  /// Empty when there is none.
  final String description;
  final Amount pricePerKg;
  final Amount available;
  final Amount minimum;
  final Amount step;
  final DateTime harvestDate;
  final bool paused;

  Json toJson() => {
        'title': title,
        'description': description,
        'pricePerKg': pricePerKg.toJson(),
        'availableKg': available.toJson(),
        'minimumKg': minimum.toJson(),
        'stepKg': step.toJson(),
        'harvestDate': harvestDate.toIso8601String().substring(0, 10),
      };

  /// Only what differs from [listing], so that other changes to it stay.
  Json changesTo(Listing listing) {
    final before = Produce.of(listing);
    final old = before.toJson();
    final changes = {
      for (final MapEntry(:key, :value) in toJson().entries)
        if (value != old[key]) key: value,
      if (paused != before.paused) 'paused': paused,
    };
    return {...changes, if (changes.containsKey('availableKg')) 'version': listing.version};
  }
}

enum FarmStatus {
  pending('PENDING'),
  verified('VERIFIED'),
  rejected('REJECTED');

  const FarmStatus(this.code);

  final String code;
}

/// A farm as its own members see it.
class Farm {
  Farm.from(Json json)
      : id = json['id'],
        name = json['name'],
        region = Region.of(json['region']),
        district = json['district'],
        pickupPoint = json['pickupPoint'],
        status = FarmStatus.values.firstWhere((status) => status.code == json['status']),
        rejectionReason = json['rejectionReason'];

  final String id;
  final String name;
  final Region region;
  final String district;
  final String pickupPoint;
  final FarmStatus status;
  final String? rejectionReason;
}

class PageOf<T> {
  PageOf(this.items, this.total);

  final List<T> items;
  final int total;
}

enum Sort { newest, cheapest, mostExpensive }

/// What the buyer is looking for in the market.
class Search {
  const Search({this.text = '', this.category, this.region, this.minPrice, this.maxPrice, this.sort = Sort.newest});

  final String text;
  final Category? category;
  final Region? region;
  final Amount? minPrice;
  final Amount? maxPrice;
  final Sort sort;

  bool get hasPrice => minPrice != null || maxPrice != null || sort != Sort.newest;
  bool get isEmpty => text.isEmpty && category == null && region == null && !hasPrice;

  Search withText(String text) => Search(
      text: text, category: category, region: region, minPrice: minPrice, maxPrice: maxPrice, sort: sort);
  Search withCategory(Category? category) => Search(
      text: text, category: category, region: region, minPrice: minPrice, maxPrice: maxPrice, sort: sort);
  Search withRegion(Region? region) => Search(
      text: text, category: category, region: region, minPrice: minPrice, maxPrice: maxPrice, sort: sort);
  Search withPrice(Amount? minPrice, Amount? maxPrice, Sort sort) => Search(
      text: text, category: category, region: region, minPrice: minPrice, maxPrice: maxPrice, sort: sort);

  Map<String, String> toQuery() => {
        if (text.isNotEmpty) 'q': text,
        if (category != null) 'category': category!.id,
        if (region != null) 'region': region!.code,
        if (minPrice != null) 'minPrice': '${minPrice!.toJson()}',
        if (maxPrice != null) 'maxPrice': '${maxPrice!.toJson()}',
        'sort': switch (sort) {
          Sort.newest => 'NEWEST',
          Sort.cheapest => 'CHEAPEST',
          Sort.mostExpensive => 'MOST_EXPENSIVE',
        },
      };
}

class Profile {
  Profile.from(Json json)
      : phone = json['phone'],
        name = json['name'],
        language = json['language'];

  final String phone;
  final String? name;
  final String language;
}

enum BusinessType {
  shop('SHOP'),
  restaurant('RESTAURANT'),
  wholesaler('WHOLESALER'),
  other('OTHER');

  const BusinessType(this.code);

  final String code;
}

class Business {
  Business.from(Json json)
      : id = json['id'],
        name = json['name'],
        type = BusinessType.values.firstWhere((type) => type.code == json['type']),
        region = Region.of(json['region']),
        address = json['address'];

  final String id;
  final String name;
  final BusinessType type;
  final Region region;
  final String address;
}

enum DeliveryMethod {
  pickup('PICKUP'),
  farmerDelivery('FARMER_DELIVERY');

  const DeliveryMethod(this.code);

  final String code;
}

/// One status for the order and its delivery together, in the words people see.
enum OrderStatus { waiting, accepted, readyForPickup, onTheWay, received, declined, cancelled, expired }

class Order {
  Order.from(Json json)
      : id = json['id'],
        sold = json['side'] == 'FARM',
        productName = json['productName'],
        quantity = Amount.of(json['quantityKg']),
        pricePerKg = Amount.of(json['pricePerKg']),
        total = Amount.of(json['total']),
        createdAt = DateTime.parse(json['createdAt']).toLocal(),
        answerBy = DateTime.parse(json['answerBy']).toLocal(),
        businessName = json['business']['name'],
        farmName = json['farm']['name'],
        method = DeliveryMethod.values.firstWhere((method) => method.code == json['delivery']['method']),
        pickupPlace = json['delivery']['pickupPlace'],
        destination = json['delivery']['destination'],
        contactName = json['contact']?['name'],
        contactPhone = json['contact']?['phone'],
        endReason = _endReason(json['history']),
        status = _status(json['state'], json['delivery']['state']);

  final String id;

  /// True for the farm that sells, false for the business that buys.
  final bool sold;
  final String productName;
  final Amount quantity;
  final Amount pricePerKg;
  final Amount total;
  final DateTime createdAt;
  final DateTime answerBy;
  final String businessName;
  final String farmName;
  final DeliveryMethod method;
  final String? pickupPlace;
  final String? destination;
  final String? contactName;
  final String? contactPhone;

  /// Why the order was declined or cancelled, if somebody said.
  final String? endReason;
  final OrderStatus status;

  bool get ended => status.index > OrderStatus.received.index;
  bool get canAnswer => sold && status == OrderStatus.waiting;
  bool get canHandOver => sold && status == OrderStatus.accepted;

  /// The farm declines a new order instead of cancelling it.
  bool get canCancel => !ended && status != OrderStatus.received && !canAnswer;
  bool get canReceive => !sold && canCancel && status != OrderStatus.waiting;

  static OrderStatus _status(String state, String delivery) => switch (state) {
        'PLACED' => OrderStatus.waiting,
        'ACCEPTED' => switch (delivery) {
            'READY_FOR_PICKUP' => OrderStatus.readyForPickup,
            'ON_THE_WAY' => OrderStatus.onTheWay,
            _ => OrderStatus.accepted,
          },
        'COMPLETED' => OrderStatus.received,
        'DECLINED' => OrderStatus.declined,
        'CANCELLED' => OrderStatus.cancelled,
        'EXPIRED' => OrderStatus.expired,
        _ => throw FormatException('Unknown order state', state),
      };

  static String? _endReason(List<dynamic>? history) => history
      ?.where((event) => event['change'] == 'DECLINED' || event['change'] == 'CANCELLED')
      .map((event) => event['reason'] as String?)
      .firstOrNull;
}

class NewOrder {
  const NewOrder({
    required this.businessId,
    required this.listingId,
    required this.quantity,
    required this.pricePerKg,
    required this.method,
    this.destination,
  });

  final String businessId;
  final String listingId;
  final Amount quantity;
  final Amount pricePerKg;
  final DeliveryMethod method;
  final String? destination;

  Json toJson() => {
        'businessId': businessId,
        'listingId': listingId,
        'quantityKg': quantity.toJson(),
        'pricePerKg': pricePerKg.toJson(),
        'deliveryMethod': method.code,
        'destination': destination,
      };
}
