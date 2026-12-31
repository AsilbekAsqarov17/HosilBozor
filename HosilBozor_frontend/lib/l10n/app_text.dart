import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_text_ru.dart';
import 'app_text_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppText
/// returned by `AppText.of(context)`.
///
/// Applications need to include `AppText.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_text.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppText.localizationsDelegates,
///   supportedLocales: AppText.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppText.supportedLocales
/// property.
abstract class AppText {
  AppText(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppText of(BuildContext context) {
    return Localizations.of<AppText>(context, AppText)!;
  }

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @tabMarket.
  ///
  /// In uz, this message translates to:
  /// **'Bozor'**
  String get tabMarket;

  /// No description provided for @tabOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get tabOrders;

  /// No description provided for @tabAccount.
  ///
  /// In uz, this message translates to:
  /// **'Hisob'**
  String get tabAccount;

  /// No description provided for @marketSlogan.
  ///
  /// In uz, this message translates to:
  /// **'Ulgurji xarid'**
  String get marketSlogan;

  /// No description provided for @marketTitle.
  ///
  /// In uz, this message translates to:
  /// **'To‘g‘ridan-to‘g‘ri fermerdan oling'**
  String get marketTitle;

  /// No description provided for @searchHint.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot, xo‘jalik yoki tuman'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruvni tozalash'**
  String get clearSearch;

  /// No description provided for @filterProduct.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot'**
  String get filterProduct;

  /// No description provided for @filterRegion.
  ///
  /// In uz, this message translates to:
  /// **'Hudud'**
  String get filterRegion;

  /// No description provided for @filterPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx va tartib'**
  String get filterPrice;

  /// No description provided for @allProducts.
  ///
  /// In uz, this message translates to:
  /// **'Barcha mahsulotlar'**
  String get allProducts;

  /// No description provided for @allRegions.
  ///
  /// In uz, this message translates to:
  /// **'Barcha hududlar'**
  String get allRegions;

  /// No description provided for @priceFrom.
  ///
  /// In uz, this message translates to:
  /// **'Eng past narx, so‘m'**
  String get priceFrom;

  /// No description provided for @priceTo.
  ///
  /// In uz, this message translates to:
  /// **'Eng yuqori narx, so‘m'**
  String get priceTo;

  /// No description provided for @sortNewest.
  ///
  /// In uz, this message translates to:
  /// **'Avval yangilari'**
  String get sortNewest;

  /// No description provided for @sortCheapest.
  ///
  /// In uz, this message translates to:
  /// **'Avval arzonlari'**
  String get sortCheapest;

  /// No description provided for @sortExpensive.
  ///
  /// In uz, this message translates to:
  /// **'Avval qimmatlari'**
  String get sortExpensive;

  /// No description provided for @showResults.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rsatish'**
  String get showResults;

  /// No description provided for @clearFilters.
  ///
  /// In uz, this message translates to:
  /// **'Filtrlarni tozalash'**
  String get clearFilters;

  /// No description provided for @nothingFound.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi. Boshqa mahsulot yoki hududni tanlang.'**
  String get nothingFound;

  /// No description provided for @marketEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha bozorda mahsulot yo‘q. Keyinroq qayta kiring.'**
  String get marketEmpty;

  /// No description provided for @perKg.
  ///
  /// In uz, this message translates to:
  /// **'so‘m / kg'**
  String get perKg;

  /// No description provided for @sum.
  ///
  /// In uz, this message translates to:
  /// **'{amount} so‘m'**
  String sum(String amount);

  /// No description provided for @kg.
  ///
  /// In uz, this message translates to:
  /// **'{amount} kg'**
  String kg(String amount);

  /// No description provided for @fromKg.
  ///
  /// In uz, this message translates to:
  /// **'{amount} kg dan'**
  String fromKg(String amount);

  /// No description provided for @back.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get back;

  /// No description provided for @available.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud'**
  String get available;

  /// No description provided for @minimumOrder.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam buyurtma'**
  String get minimumOrder;

  /// No description provided for @harvest.
  ///
  /// In uz, this message translates to:
  /// **'Hosil yig‘ilgan sana'**
  String get harvest;

  /// No description provided for @farm.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jalik'**
  String get farm;

  /// No description provided for @howMuch.
  ///
  /// In uz, this message translates to:
  /// **'Qancha kerak?'**
  String get howMuch;

  /// No description provided for @less.
  ///
  /// In uz, this message translates to:
  /// **'Kamaytirish'**
  String get less;

  /// No description provided for @more.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘paytirish'**
  String get more;

  /// No description provided for @typeQuantity.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni yozish'**
  String get typeQuantity;

  /// No description provided for @quantityStep.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam {minimum} kg, keyin {step} kg dan qo‘shiladi.'**
  String quantityStep(String minimum, String step);

  /// No description provided for @quantityWrong.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni son bilan yozing.'**
  String get quantityWrong;

  /// No description provided for @done.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get done;

  /// No description provided for @howGet.
  ///
  /// In uz, this message translates to:
  /// **'Qanday olasiz?'**
  String get howGet;

  /// No description provided for @pickup.
  ///
  /// In uz, this message translates to:
  /// **'O‘zim olib ketaman'**
  String get pickup;

  /// No description provided for @farmerDelivers.
  ///
  /// In uz, this message translates to:
  /// **'Fermer yetkazadi'**
  String get farmerDelivers;

  /// No description provided for @payOnHandover.
  ///
  /// In uz, this message translates to:
  /// **'To‘lovni mahsulotni olganda fermerga berasiz'**
  String get payOnHandover;

  /// No description provided for @total.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get total;

  /// No description provided for @continueOrder.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get continueOrder;

  /// No description provided for @soldOut.
  ///
  /// In uz, this message translates to:
  /// **'Bu mahsulot hozir sotuvda yo‘q.'**
  String get soldOut;

  /// No description provided for @backToMarket.
  ///
  /// In uz, this message translates to:
  /// **'Bozorga qaytish'**
  String get backToMarket;

  /// No description provided for @checkTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani tekshiring'**
  String get checkTitle;

  /// No description provided for @whoBuys.
  ///
  /// In uz, this message translates to:
  /// **'Kim sotib oladi?'**
  String get whoBuys;

  /// No description provided for @needBusiness.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berish uchun do‘kon, restoran yoki boshqa biznesingizni qo‘shing.'**
  String get needBusiness;

  /// No description provided for @addBusiness.
  ///
  /// In uz, this message translates to:
  /// **'Biznes qo‘shish'**
  String get addBusiness;

  /// No description provided for @editBusiness.
  ///
  /// In uz, this message translates to:
  /// **'Biznesni o‘zgartirish'**
  String get editBusiness;

  /// No description provided for @businessName.
  ///
  /// In uz, this message translates to:
  /// **'Biznes nomi'**
  String get businessName;

  /// No description provided for @businessType.
  ///
  /// In uz, this message translates to:
  /// **'Turi'**
  String get businessType;

  /// No description provided for @typeShop.
  ///
  /// In uz, this message translates to:
  /// **'Do‘kon'**
  String get typeShop;

  /// No description provided for @typeRestaurant.
  ///
  /// In uz, this message translates to:
  /// **'Restoran yoki oshxona'**
  String get typeRestaurant;

  /// No description provided for @typeWholesaler.
  ///
  /// In uz, this message translates to:
  /// **'Ulgurji savdogar'**
  String get typeWholesaler;

  /// No description provided for @typeOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get typeOther;

  /// No description provided for @region.
  ///
  /// In uz, this message translates to:
  /// **'Hudud'**
  String get region;

  /// No description provided for @address.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get address;

  /// No description provided for @addressHint.
  ///
  /// In uz, this message translates to:
  /// **'Tuman, ko‘cha va uy'**
  String get addressHint;

  /// No description provided for @deliverTo.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga yetkazilsin?'**
  String get deliverTo;

  /// No description provided for @save.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get save;

  /// No description provided for @fillIn.
  ///
  /// In uz, this message translates to:
  /// **'To‘ldirilishi shart.'**
  String get fillIn;

  /// No description provided for @placeOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berish'**
  String get placeOrder;

  /// No description provided for @unsureOrder.
  ///
  /// In uz, this message translates to:
  /// **'Internet uzildi, buyurtma yetib borganini bilmaymiz. Qayta bosing: ikkinchi buyurtma yaratilmaydi.'**
  String get unsureOrder;

  /// No description provided for @signInTitle.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingiz'**
  String get signInTitle;

  /// No description provided for @signInText.
  ///
  /// In uz, this message translates to:
  /// **'Kirish kodi shu raqamning Telegramiga keladi.'**
  String get signInText;

  /// No description provided for @phone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami'**
  String get phone;

  /// No description provided for @phoneWrong.
  ///
  /// In uz, this message translates to:
  /// **'Raqamning 9 ta raqamini to‘liq kiriting.'**
  String get phoneWrong;

  /// No description provided for @sendCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod olish'**
  String get sendCode;

  /// No description provided for @codeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kodni kiriting'**
  String get codeTitle;

  /// No description provided for @codeText.
  ///
  /// In uz, this message translates to:
  /// **'{phone} raqamining Telegramiga 6 xonali kod yubordik.'**
  String codeText(String phone);

  /// No description provided for @code.
  ///
  /// In uz, this message translates to:
  /// **'Kod'**
  String get code;

  /// No description provided for @codeWrong.
  ///
  /// In uz, this message translates to:
  /// **'6 ta raqamni kiriting.'**
  String get codeWrong;

  /// No description provided for @resendIn.
  ///
  /// In uz, this message translates to:
  /// **'Yangi kodni {seconds} soniyadan keyin olish mumkin'**
  String resendIn(String seconds);

  /// No description provided for @resend.
  ///
  /// In uz, this message translates to:
  /// **'Yangi kod olish'**
  String get resend;

  /// No description provided for @changePhone.
  ///
  /// In uz, this message translates to:
  /// **'Raqamni o‘zgartirish'**
  String get changePhone;

  /// No description provided for @signIn.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get signIn;

  /// No description provided for @ordersTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalarim'**
  String get ordersTitle;

  /// No description provided for @ordersSignIn.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalaringizni ko‘rish uchun kiring.'**
  String get ordersSignIn;

  /// No description provided for @ordersEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Siz hali hech narsa buyurtma qilmagansiz.'**
  String get ordersEmpty;

  /// No description provided for @browseMarket.
  ///
  /// In uz, this message translates to:
  /// **'Bozorni ko‘rish'**
  String get browseMarket;

  /// No description provided for @statusWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Fermer javobi kutilmoqda'**
  String get statusWaiting;

  /// No description provided for @statusAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get statusAccepted;

  /// No description provided for @statusReady.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketishga tayyor'**
  String get statusReady;

  /// No description provided for @statusOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘lda'**
  String get statusOnTheWay;

  /// No description provided for @statusReceived.
  ///
  /// In uz, this message translates to:
  /// **'Topshirildi'**
  String get statusReceived;

  /// No description provided for @statusDeclined.
  ///
  /// In uz, this message translates to:
  /// **'Rad etildi'**
  String get statusDeclined;

  /// No description provided for @statusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get statusCancelled;

  /// No description provided for @statusExpired.
  ///
  /// In uz, this message translates to:
  /// **'Muddati tugadi'**
  String get statusExpired;

  /// No description provided for @helpWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Fermer buyurtmani qabul qiladi yoki rad etadi. Javob muddati: {time}.'**
  String helpWaiting(String time);

  /// No description provided for @helpAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Fermer mahsulotni tayyorlamoqda.'**
  String get helpAccepted;

  /// No description provided for @helpReady.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni xo‘jalikdan olib ketishingiz mumkin.'**
  String get helpReady;

  /// No description provided for @helpOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Fermer mahsulotni sizga olib kelmoqda.'**
  String get helpOnTheWay;

  /// No description provided for @helpReceived.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni oldingiz.'**
  String get helpReceived;

  /// No description provided for @helpDeclined.
  ///
  /// In uz, this message translates to:
  /// **'Fermer buyurtmani qabul qilmadi. Siz hech narsa to‘lamadingiz.'**
  String get helpDeclined;

  /// No description provided for @helpCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma bekor qilingan. Mahsulot bozorga qaytdi.'**
  String get helpCancelled;

  /// No description provided for @helpExpired.
  ///
  /// In uz, this message translates to:
  /// **'Fermer vaqtida javob bermadi. Siz hech narsa to‘lamadingiz.'**
  String get helpExpired;

  /// No description provided for @reasonGiven.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {reason}'**
  String reasonGiven(String reason);

  /// No description provided for @price.
  ///
  /// In uz, this message translates to:
  /// **'Narxi'**
  String get price;

  /// No description provided for @farmerName.
  ///
  /// In uz, this message translates to:
  /// **'Fermer'**
  String get farmerName;

  /// No description provided for @buyer.
  ///
  /// In uz, this message translates to:
  /// **'Xaridor'**
  String get buyer;

  /// No description provided for @handover.
  ///
  /// In uz, this message translates to:
  /// **'Topshirish'**
  String get handover;

  /// No description provided for @place.
  ///
  /// In uz, this message translates to:
  /// **'Joyi'**
  String get place;

  /// No description provided for @callFarmer.
  ///
  /// In uz, this message translates to:
  /// **'Fermerga qo‘ng‘iroq qilish'**
  String get callFarmer;

  /// No description provided for @callFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘ng‘iroq ochilmadi. Raqam: {phone}'**
  String callFailed(String phone);

  /// No description provided for @received.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni oldim'**
  String get received;

  /// No description provided for @receivedAsk.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni oldingizmi?'**
  String get receivedAsk;

  /// No description provided for @receivedText.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlaganingizdan keyin buyurtma yopiladi.'**
  String get receivedText;

  /// No description provided for @notYet.
  ///
  /// In uz, this message translates to:
  /// **'Hali yo‘q'**
  String get notYet;

  /// No description provided for @cancelOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilish'**
  String get cancelOrder;

  /// No description provided for @cancelReason.
  ///
  /// In uz, this message translates to:
  /// **'Nega bekor qilyapsiz? Fermer buni ko‘radi.'**
  String get cancelReason;

  /// No description provided for @keepOrder.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilmaslik'**
  String get keepOrder;

  /// No description provided for @accountTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hosil hisobingiz'**
  String get accountTitle;

  /// No description provided for @accountSignIn.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berish va biznesingizni qo‘shish uchun kiring.'**
  String get accountSignIn;

  /// No description provided for @yourName.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz'**
  String get yourName;

  /// No description provided for @nameHint.
  ///
  /// In uz, this message translates to:
  /// **'Boshqalar sizni shu ism bilan ko‘radi'**
  String get nameHint;

  /// No description provided for @nameMissing.
  ///
  /// In uz, this message translates to:
  /// **'Ism qo‘shish'**
  String get nameMissing;

  /// No description provided for @language.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get language;

  /// No description provided for @businesses.
  ///
  /// In uz, this message translates to:
  /// **'Bizneslarim'**
  String get businesses;

  /// No description provided for @signOut.
  ///
  /// In uz, this message translates to:
  /// **'Hisobdan chiqish'**
  String get signOut;

  /// No description provided for @signOutAsk.
  ///
  /// In uz, this message translates to:
  /// **'Hisobdan chiqasizmi?'**
  String get signOutAsk;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get cancel;

  /// No description provided for @tryAgain.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get tryAgain;

  /// No description provided for @noConnection.
  ///
  /// In uz, this message translates to:
  /// **'Internetga ulanib bo‘lmadi. Aloqani tekshirib, qayta urinib ko‘ring.'**
  String get noConnection;

  /// No description provided for @unknownProblem.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi. Keyinroq qayta urinib ko‘ring.'**
  String get unknownProblem;

  /// No description provided for @tabProduce.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlarim'**
  String get tabProduce;

  /// No description provided for @salesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kelgan buyurtmalar'**
  String get salesTitle;

  /// No description provided for @salesSignIn.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jaligingizga kelgan buyurtmalarni ko‘rish uchun kiring.'**
  String get salesSignIn;

  /// No description provided for @salesEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali buyurtma yo‘q. Xaridorlar sizni mahsulotlaringiz orqali topadi.'**
  String get salesEmpty;

  /// No description provided for @seeProduce.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlarimni ko‘rish'**
  String get seeProduce;

  /// No description provided for @answerBy.
  ///
  /// In uz, this message translates to:
  /// **'Javob muddati: {time}'**
  String answerBy(String time);

  /// No description provided for @newOrder.
  ///
  /// In uz, this message translates to:
  /// **'Yangi buyurtma'**
  String get newOrder;

  /// No description provided for @sellerWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Shu miqdorni bera olsangiz, qabul qiling. Javob muddati: {time}.'**
  String sellerWaiting(String time);

  /// No description provided for @sellerAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni topshirishga tayyorlang.'**
  String get sellerAccepted;

  /// No description provided for @sellerReady.
  ///
  /// In uz, this message translates to:
  /// **'Xaridor kelib olib ketishi mumkin. U olganini tasdiqlagach, buyurtma yopiladi.'**
  String get sellerReady;

  /// No description provided for @sellerOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot xaridorga yo‘lda. U olganini tasdiqlagach, buyurtma yopiladi.'**
  String get sellerOnTheWay;

  /// No description provided for @sellerReceived.
  ///
  /// In uz, this message translates to:
  /// **'Xaridor mahsulotni oldi.'**
  String get sellerReceived;

  /// No description provided for @sellerDeclined.
  ///
  /// In uz, this message translates to:
  /// **'Siz buyurtmani rad etdingiz. Mahsulot bozorga qaytdi.'**
  String get sellerDeclined;

  /// No description provided for @sellerExpired.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmaga vaqtida javob berilmadi. Mahsulot bozorga qaytdi.'**
  String get sellerExpired;

  /// No description provided for @buyerCollects.
  ///
  /// In uz, this message translates to:
  /// **'Xaridor olib ketadi'**
  String get buyerCollects;

  /// No description provided for @youDeliver.
  ///
  /// In uz, this message translates to:
  /// **'O‘zingiz yetkazasiz'**
  String get youDeliver;

  /// No description provided for @buyerContact.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uchun'**
  String get buyerContact;

  /// No description provided for @acceptOrder.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilish'**
  String get acceptOrder;

  /// No description provided for @declineOrder.
  ///
  /// In uz, this message translates to:
  /// **'Rad etish'**
  String get declineOrder;

  /// No description provided for @declineReason.
  ///
  /// In uz, this message translates to:
  /// **'Nega rad etyapsiz? Xaridor buni ko‘radi.'**
  String get declineReason;

  /// No description provided for @optional.
  ///
  /// In uz, this message translates to:
  /// **'Yozish shart emas.'**
  String get optional;

  /// No description provided for @markReady.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor deb belgilash'**
  String get markReady;

  /// No description provided for @markOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘lga chiqdi deb belgilash'**
  String get markOnTheWay;

  /// No description provided for @callBuyer.
  ///
  /// In uz, this message translates to:
  /// **'Xaridorga qo‘ng‘iroq qilish'**
  String get callBuyer;

  /// No description provided for @cancelReasonSeller.
  ///
  /// In uz, this message translates to:
  /// **'Nega bekor qilyapsiz? Xaridor buni ko‘radi.'**
  String get cancelReasonSeller;

  /// No description provided for @produceSignIn.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot sotish uchun kiring.'**
  String get produceSignIn;

  /// No description provided for @needFarm.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot sotish uchun avval xo‘jaligingizni qo‘shing.'**
  String get needFarm;

  /// No description provided for @addFarm.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jalik qo‘shish'**
  String get addFarm;

  /// No description provided for @editFarm.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jalikni o‘zgartirish'**
  String get editFarm;

  /// No description provided for @farms.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jaliklarim'**
  String get farms;

  /// No description provided for @farmName.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jalik nomi'**
  String get farmName;

  /// No description provided for @district.
  ///
  /// In uz, this message translates to:
  /// **'Tuman'**
  String get district;

  /// No description provided for @pickupPoint.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish joyi'**
  String get pickupPoint;

  /// No description provided for @pickupPointHint.
  ///
  /// In uz, this message translates to:
  /// **'Qishloq, ko‘cha yoki mo‘ljal'**
  String get pickupPointHint;

  /// No description provided for @farmPending.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirilmoqda'**
  String get farmPending;

  /// No description provided for @farmVerified.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan'**
  String get farmVerified;

  /// No description provided for @farmRejected.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlanmadi'**
  String get farmRejected;

  /// No description provided for @farmPendingHelp.
  ///
  /// In uz, this message translates to:
  /// **'Xodimlarimiz xo‘jalikni tekshirmoqda. Tasdiqlangach, mahsulotlaringiz bozorda ko‘rinadi.'**
  String get farmPendingHelp;

  /// No description provided for @farmRejectedHelp.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jalik tasdiqlanmadi. Ma’lumotlarni tuzatib saqlang, biz qayta tekshiramiz.'**
  String get farmRejectedHelp;

  /// No description provided for @noProduce.
  ///
  /// In uz, this message translates to:
  /// **'Bu xo‘jalikda hali mahsulot yo‘q.'**
  String get noProduce;

  /// No description provided for @addProduce.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qo‘shish'**
  String get addProduce;

  /// No description provided for @editProduce.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotni o‘zgartirish'**
  String get editProduce;

  /// No description provided for @listingOnSale.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvda'**
  String get listingOnSale;

  /// No description provided for @listingPaused.
  ///
  /// In uz, this message translates to:
  /// **'To‘xtatilgan'**
  String get listingPaused;

  /// No description provided for @listingHidden.
  ///
  /// In uz, this message translates to:
  /// **'Xodimlar yashirgan'**
  String get listingHidden;

  /// No description provided for @listingSoldOut.
  ///
  /// In uz, this message translates to:
  /// **'Qolmagan'**
  String get listingSoldOut;

  /// No description provided for @listingNotYet.
  ///
  /// In uz, this message translates to:
  /// **'Hali bozorda emas'**
  String get listingNotYet;

  /// No description provided for @produceName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get produceName;

  /// No description provided for @priceField.
  ///
  /// In uz, this message translates to:
  /// **'1 kg narxi, so‘m'**
  String get priceField;

  /// No description provided for @availableField.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud, kg'**
  String get availableField;

  /// No description provided for @minimumField.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam buyurtma, kg'**
  String get minimumField;

  /// No description provided for @stepField.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘shish qadami, kg'**
  String get stepField;

  /// No description provided for @stepHelp.
  ///
  /// In uz, this message translates to:
  /// **'Xaridor eng kam miqdorga shuncha kg dan qo‘shadi.'**
  String get stepHelp;

  /// No description provided for @description.
  ///
  /// In uz, this message translates to:
  /// **'Tavsif (shart emas)'**
  String get description;

  /// No description provided for @numberWrong.
  ///
  /// In uz, this message translates to:
  /// **'Son bilan yozing, masalan 1 500.'**
  String get numberWrong;

  /// No description provided for @minimumTooBig.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam buyurtma mavjud miqdordan ko‘p bo‘lmasin.'**
  String get minimumTooBig;

  /// No description provided for @onSaleAsk.
  ///
  /// In uz, this message translates to:
  /// **'Bozorda ko‘rinsinmi?'**
  String get onSaleAsk;

  /// No description provided for @sellNow.
  ///
  /// In uz, this message translates to:
  /// **'Ha, sotuvda'**
  String get sellNow;

  /// No description provided for @pauseNow.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘q, vaqtincha to‘xtatish'**
  String get pauseNow;

  /// No description provided for @stockChanged.
  ///
  /// In uz, this message translates to:
  /// **'Siz yozayotganda miqdor o‘zgardi. Hozir {amount} kg bor. Tekshirib, qayta saqlang.'**
  String stockChanged(String amount);

  /// No description provided for @unsureProduce.
  ///
  /// In uz, this message translates to:
  /// **'Internet uzildi, mahsulot saqlanganini bilmaymiz. Qayta bosing: ikkinchi marta qo‘shilmaydi.'**
  String get unsureProduce;

  /// No description provided for @draftKept.
  ///
  /// In uz, this message translates to:
  /// **'Avval yozganlaringiz saqlab qolindi.'**
  String get draftKept;

  /// No description provided for @startOver.
  ///
  /// In uz, this message translates to:
  /// **'Boshidan boshlash'**
  String get startOver;

  /// No description provided for @produceAdded.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qo‘shildi.'**
  String get produceAdded;

  /// No description provided for @tradeAsk.
  ///
  /// In uz, this message translates to:
  /// **'Hosil Bozorda nima qilasiz?'**
  String get tradeAsk;

  /// No description provided for @buying.
  ///
  /// In uz, this message translates to:
  /// **'Sotib olaman'**
  String get buying;

  /// No description provided for @buyingFor.
  ///
  /// In uz, this message translates to:
  /// **'Do‘kon, restoran va ulgurji savdogarlar uchun'**
  String get buyingFor;

  /// No description provided for @selling.
  ///
  /// In uz, this message translates to:
  /// **'Sotaman'**
  String get selling;

  /// No description provided for @sellingFor.
  ///
  /// In uz, this message translates to:
  /// **'Hosilini ulgurji sotadigan xo‘jaliklar uchun'**
  String get sellingFor;

  /// No description provided for @accountSellSignIn.
  ///
  /// In uz, this message translates to:
  /// **'Xo‘jaligingiz va mahsulotlaringizni qo‘shish uchun kiring.'**
  String get accountSellSignIn;

  /// No description provided for @regionName.
  ///
  /// In uz, this message translates to:
  /// **'{code, select, ANDIJAN{Andijon} BUKHARA{Buxoro} FERGANA{Farg‘ona} JIZZAKH{Jizzax} KARAKALPAKSTAN{Qoraqalpog‘iston} KASHKADARYA{Qashqadaryo} KHOREZM{Xorazm} NAMANGAN{Namangan} NAVOI{Navoiy} SAMARKAND{Samarqand} SIRDARYA{Sirdaryo} SURKHANDARYA{Surxondaryo} TASHKENT_CITY{Toshkent shahri} TASHKENT_REGION{Toshkent viloyati} other{}}'**
  String regionName(String code);

  /// No description provided for @photos.
  ///
  /// In uz, this message translates to:
  /// **'Rasmlar'**
  String get photos;

  /// No description provided for @photosHelp.
  ///
  /// In uz, this message translates to:
  /// **'{count} tagacha rasm. Birinchisi bozorda ko‘rinadi.'**
  String photosHelp(int count);

  /// No description provided for @addPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Rasm qo‘shish'**
  String get addPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Suratga olish'**
  String get takePhoto;

  /// No description provided for @choosePhotos.
  ///
  /// In uz, this message translates to:
  /// **'Galereyadan tanlash'**
  String get choosePhotos;

  /// No description provided for @removePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Rasmni olib tashlash'**
  String get removePhoto;

  /// No description provided for @photoOf.
  ///
  /// In uz, this message translates to:
  /// **'{number}-rasm, jami {count} ta'**
  String photoOf(int number, int count);

  /// No description provided for @photoProblem.
  ///
  /// In uz, this message translates to:
  /// **'Rasmni ochib bo‘lmadi. Boshqa rasmni sinab ko‘ring.'**
  String get photoProblem;

  /// No description provided for @photosNotSent.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot saqlandi, lekin rasmlar to‘liq yuborilmadi. Yana «Saqlash»ni bosing.'**
  String get photosNotSent;

  /// No description provided for @verifiedFarm.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirilgan xo‘jalik'**
  String get verifiedFarm;

  /// No description provided for @otherProducts.
  ///
  /// In uz, this message translates to:
  /// **'Boshqalar'**
  String get otherProducts;

  /// No description provided for @inStock.
  ///
  /// In uz, this message translates to:
  /// **'{amount} kg bor'**
  String inStock(String amount);

  /// No description provided for @harvested.
  ///
  /// In uz, this message translates to:
  /// **'Hosil: {date}'**
  String harvested(String date);

  /// No description provided for @telegramTitle.
  ///
  /// In uz, this message translates to:
  /// **'Telegramdagi xabarlar'**
  String get telegramTitle;

  /// No description provided for @telegramOff.
  ///
  /// In uz, this message translates to:
  /// **'Yangi buyurtma va o‘zgarishlar haqida Telegramda darhol bilib oling.'**
  String get telegramOff;

  /// No description provided for @telegramOn.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalaringiz haqidagi xabarlar Telegramga keladi.'**
  String get telegramOn;

  /// No description provided for @telegramConnect.
  ///
  /// In uz, this message translates to:
  /// **'Telegramni ulash'**
  String get telegramConnect;

  /// No description provided for @telegramDisconnect.
  ///
  /// In uz, this message translates to:
  /// **'Xabarlarni o‘chirish'**
  String get telegramDisconnect;

  /// No description provided for @telegramConnected.
  ///
  /// In uz, this message translates to:
  /// **'Telegram ulandi.'**
  String get telegramConnected;

  /// No description provided for @telegramNotOpened.
  ///
  /// In uz, this message translates to:
  /// **'Telegram ochilmadi. U telefoningizga o‘rnatilganini tekshiring.'**
  String get telegramNotOpened;
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  Future<AppText> load(Locale locale) {
    return SynchronousFuture<AppText>(lookupAppText(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextDelegate old) => false;
}

AppText lookupAppText(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppTextRu();
    case 'uz':
      return AppTextUz();
  }

  throw FlutterError(
    'AppText.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
