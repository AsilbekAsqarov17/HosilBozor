import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_bozor/widgets/photo_field.dart';
import 'package:hosil_bozor/widgets/photo_gallery.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_backend.dart';
import 'helpers.dart';

/// Hands over photos without a camera or gallery.
class FakePicker extends ImagePickerPlatform {
  /// The smallest real PNG.
  static final picture = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

  int inGallery = 1;
  bool noCamera = false;
  bool lost = false;
  int? askedFor;

  XFile get _photo => XFile.fromData(Uint8List.fromList(picture));

  @override
  Future<XFile?> getImageFromSource(
      {required ImageSource source, ImagePickerOptions options = const ImagePickerOptions()}) async {
    if (source == ImageSource.gallery) {
      askedFor = 1;
    } else if (noCamera) {
      throw PlatformException(code: 'camera_access_denied');
    }
    return _photo;
  }

  @override
  Future<List<XFile>> getMultiImageWithOptions({MultiImagePickerOptions options = const MultiImagePickerOptions()}) async {
    askedFor = options.limit;
    return [for (var i = 0; i < inGallery; i++) _photo];
  }

  @override
  Future<LostDataResponse> getLostData() async =>
      lost ? LostDataResponse(files: [_photo], type: RetrieveType.image) : LostDataResponse.empty();
}

void main() {
  late FakePicker picker;

  setUpAll(loadFonts);
  setUp(() => ImagePickerPlatform.instance = picker = FakePicker());

  Future<FakeBackend> openProduce(WidgetTester tester, {List<String> photos = const []}) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    backend.addProduce()['photos'] = [...photos];
    backend.store.values['selling'] = 'yes';
    await tester.pumpWidget(await backend.app(signedIn: true));
    await tester.pumpAndSettle();
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Pushti pomidor');
    return backend;
  }

  Future<void> addFrom(WidgetTester tester, String place) async {
    await press(tester, 'Rasm qo‘shish');
    await press(tester, place);
  }

  Finder tiles() => find.descendant(of: find.byType(PhotoField), matching: find.byType(Image));

  testWidgets('A farmer takes a photo, and it is sent when saving', (tester) async {
    final backend = await openProduce(tester);
    await addFrom(tester, 'Suratga olish');
    expect(tiles(), findsOneWidget);
    expect(backend.photos, isEmpty, reason: 'nothing is sent before saving');
    await press(tester, 'Saqlash');
    final sent = backend.sent('POST', '/listings/mine/photos').single;
    expect(sent.headers['content-type'], startsWith('multipart/form-data'));
    expect(latin1.decode(sent.bodyBytes), contains(latin1.decode(FakePicker.picture)));
    expect(backend.listings.last['photos'], ['photo-1']);
    expect(backend.sent('PATCH', '/listings/mine'), isEmpty, reason: 'nothing else changed');
  });

  testWidgets('Five photos are the most, and one can be taken away again', (tester) async {
    final backend = await openProduce(tester, photos: ['old-1', 'old-2', 'old-3']);
    picker.inGallery = 9;
    await addFrom(tester, 'Galereyadan tanlash');
    expect(picker.askedFor, 2);
    expect(tiles(), findsNWidgets(5), reason: 'some phones ignore the limit');
    expect(find.text('Rasm qo‘shish'), findsNothing);
    final remove = find.byTooltip('Rasmni olib tashlash: 2-rasm, jami 5 ta');
    await tester.ensureVisible(remove);
    await tester.pumpAndSettle();
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await addFrom(tester, 'Galereyadan tanlash');
    expect(picker.askedFor, 1);
    await press(tester, 'Saqlash');
    expect(backend.listings.last['photos'], ['old-1', 'old-3', 'photo-1', 'photo-2', 'photo-3']);
  });

  testWidgets('After a lost answer, saving again adds each photo once', (tester) async {
    final backend = await openProduce(tester);
    picker.inGallery = 2;
    await addFrom(tester, 'Galereyadan tanlash');
    var uploads = 0;
    backend.after = (request) {
      if (request.url.path.endsWith('/photos') && ++uploads == 2) throw FakeBackend.lostConnection;
    };
    await press(tester, 'Saqlash');
    expect(find.textContaining('rasmlar to‘liq yuborilmadi'), findsOneWidget);
    expect(tiles(), findsNWidgets(2), reason: 'the photos stay in the form');
    backend.after = null;
    await press(tester, 'Saqlash');
    expect(backend.listings.last['photos'], hasLength(2));
    expect(find.text('Mahsulotni o‘zgartirish'), findsNothing, reason: 'the form has closed');
  });

  testWidgets('New produce whose photo fails is added once, and shows even after going back', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    backend.store.values['selling'] = 'yes';
    await tester.pumpWidget(await backend.app(signedIn: true));
    await tester.pumpAndSettle();
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    await addFrom(tester, 'Suratga olish');
    await choose(tester, 'categoryId', 'Kartoshka');
    for (final (name, words) in [('pricePerKg', '5500'), ('availableKg', '900'), ('minimumKg', '100'), ('stepKg', '50')]) {
      await fill(tester, name, words);
    }
    await tester.ensureVisible(find.byKey(const ValueKey('harvestDate')));
    await tester.tap(find.byKey(const ValueKey('harvestDate')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await tester.pumpAndSettle();
    backend.before = (request) => request.url.path.endsWith('/photos') ? throw FakeBackend.lostConnection : null;
    await press(tester, 'Saqlash');
    await press(tester, 'Saqlash');
    expect(find.textContaining('Mahsulot saqlandi'), findsOneWidget);
    expect(backend.sent('POST', '/listings'), hasLength(1));
    await back(tester);
    expect(find.text('Kartoshka'), findsOneWidget);
  });

  testWidgets('A refused photo says why, and a phone without a camera does not break the form', (tester) async {
    final backend = await openProduce(tester);
    picker.noCamera = true;
    await addFrom(tester, 'Suratga olish');
    expect(find.text('Rasmni ochib bo‘lmadi. Boshqa rasmni sinab ko‘ring.'), findsOneWidget);
    await addFrom(tester, 'Galereyadan tanlash');
    backend.before = (request) => request.url.path.endsWith('/photos')
        ? FakeBackend.problem(422, 'photo_not_readable', 'Bu rasmni ochib bo‘lmadi.')
        : null;
    await press(tester, 'Saqlash');
    expect(find.textContaining('Bu rasmni ochib bo‘lmadi.'), findsOneWidget);
  });

  testWidgets('A photo is not lost when the phone closes the app behind the camera', (tester) async {
    phone(tester);
    final backend = FakeBackend()..addFarm();
    backend.store.values.addAll({'selling': 'yes', 'produce_draft': '{"title":"Kartoshka"}'});
    picker.lost = true;
    await tester.pumpWidget(await backend.app(signedIn: true));
    await tester.pumpAndSettle();
    await press(tester, 'Mahsulotlarim');
    await press(tester, 'Mahsulot qo‘shish');
    expect(tiles(), findsOneWidget);
  });

  testWidgets('A buyer swipes through the photos and opens one', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    backend.listings.first['photos'] = ['a', 'b'];
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    await press(tester, 'Kartoshka');
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.drag(find.byType(PhotoGallery), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byType(PhotoGallery));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    final shown = tester.widget<Image>(find.byType(Image)).image as NetworkImage;
    expect(shown.url, 'http://test/api/v1/photos/b');
  });

  testWidgets('A round picture shows one product, and pressing it again shows all', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    await tester.pumpWidget(await backend.app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pomidor'));
    await tester.pumpAndSettle();
    expect(listed('Kartoshka'), findsNothing);
    expect(backend.sent('GET', '/listings').last.url.queryParameters['category'], 'tomato');
    // The filter button now has the same name, and comes after the round picture.
    await tester.tap(find.text('Pomidor').first);
    await tester.pumpAndSettle();
    expect(listed('Kartoshka'), findsOneWidget);
  });
}
