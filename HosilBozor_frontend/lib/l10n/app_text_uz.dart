// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_text.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppTextUz extends AppText {
  AppTextUz([String locale = 'uz']) : super(locale);

  @override
  String get tabMarket => 'Bozor';

  @override
  String get tabOrders => 'Buyurtmalar';

  @override
  String get tabAccount => 'Hisob';

  @override
  String get marketSlogan => 'Ulgurji xarid';

  @override
  String get marketTitle => 'To‘g‘ridan-to‘g‘ri fermerdan oling';

  @override
  String get searchHint => 'Mahsulot, xo‘jalik yoki tuman';

  @override
  String get clearSearch => 'Qidiruvni tozalash';

  @override
  String get filterProduct => 'Mahsulot';

  @override
  String get filterRegion => 'Hudud';

  @override
  String get filterPrice => 'Narx va tartib';

  @override
  String get allProducts => 'Barcha mahsulotlar';

  @override
  String get allRegions => 'Barcha hududlar';

  @override
  String get priceFrom => 'Eng past narx, so‘m';

  @override
  String get priceTo => 'Eng yuqori narx, so‘m';

  @override
  String get sortNewest => 'Avval yangilari';

  @override
  String get sortCheapest => 'Avval arzonlari';

  @override
  String get sortExpensive => 'Avval qimmatlari';

  @override
  String get showResults => 'Ko‘rsatish';

  @override
  String get clearFilters => 'Filtrlarni tozalash';

  @override
  String get nothingFound =>
      'Hech narsa topilmadi. Boshqa mahsulot yoki hududni tanlang.';

  @override
  String get marketEmpty =>
      'Hozircha bozorda mahsulot yo‘q. Keyinroq qayta kiring.';

  @override
  String get perKg => 'so‘m / kg';

  @override
  String sum(String amount) {
    return '$amount so‘m';
  }

  @override
  String kg(String amount) {
    return '$amount kg';
  }

  @override
  String fromKg(String amount) {
    return '$amount kg dan';
  }

  @override
  String get back => 'Orqaga';

  @override
  String get available => 'Mavjud';

  @override
  String get minimumOrder => 'Eng kam buyurtma';

  @override
  String get harvest => 'Hosil yig‘ilgan sana';

  @override
  String get farm => 'Xo‘jalik';

  @override
  String get howMuch => 'Qancha kerak?';

  @override
  String get less => 'Kamaytirish';

  @override
  String get more => 'Ko‘paytirish';

  @override
  String get typeQuantity => 'Miqdorni yozish';

  @override
  String quantityStep(String minimum, String step) {
    return 'Eng kam $minimum kg, keyin $step kg dan qo‘shiladi.';
  }

  @override
  String get quantityWrong => 'Miqdorni son bilan yozing.';

  @override
  String get done => 'Tayyor';

  @override
  String get howGet => 'Qanday olasiz?';

  @override
  String get pickup => 'O‘zim olib ketaman';

  @override
  String get farmerDelivers => 'Fermer yetkazadi';

  @override
  String get payOnHandover => 'To‘lovni mahsulotni olganda fermerga berasiz';

  @override
  String get total => 'Jami';

  @override
  String get continueOrder => 'Davom etish';

  @override
  String get soldOut => 'Bu mahsulot hozir sotuvda yo‘q.';

  @override
  String get backToMarket => 'Bozorga qaytish';

  @override
  String get checkTitle => 'Buyurtmani tekshiring';

  @override
  String get whoBuys => 'Kim sotib oladi?';

  @override
  String get needBusiness =>
      'Buyurtma berish uchun do‘kon, restoran yoki boshqa biznesingizni qo‘shing.';

  @override
  String get addBusiness => 'Biznes qo‘shish';

  @override
  String get editBusiness => 'Biznesni o‘zgartirish';

  @override
  String get businessName => 'Biznes nomi';

  @override
  String get businessType => 'Turi';

  @override
  String get typeShop => 'Do‘kon';

  @override
  String get typeRestaurant => 'Restoran yoki oshxona';

  @override
  String get typeWholesaler => 'Ulgurji savdogar';

  @override
  String get typeOther => 'Boshqa';

  @override
  String get region => 'Hudud';

  @override
  String get address => 'Manzil';

  @override
  String get addressHint => 'Tuman, ko‘cha va uy';

  @override
  String get deliverTo => 'Qayerga yetkazilsin?';

  @override
  String get save => 'Saqlash';

  @override
  String get fillIn => 'To‘ldirilishi shart.';

  @override
  String get placeOrder => 'Buyurtma berish';

  @override
  String get unsureOrder =>
      'Internet uzildi, buyurtma yetib borganini bilmaymiz. Qayta bosing: ikkinchi buyurtma yaratilmaydi.';

  @override
  String get signInTitle => 'Telefon raqamingiz';

  @override
  String get signInText => 'Kirish kodi shu raqamning Telegramiga keladi.';

  @override
  String get phone => 'Telefon raqami';

  @override
  String get phoneWrong => 'Raqamning 9 ta raqamini to‘liq kiriting.';

  @override
  String get sendCode => 'Kod olish';

  @override
  String get codeTitle => 'Kodni kiriting';

  @override
  String codeText(String phone) {
    return '$phone raqamining Telegramiga 6 xonali kod yubordik.';
  }

  @override
  String get code => 'Kod';

  @override
  String get codeWrong => '6 ta raqamni kiriting.';

  @override
  String resendIn(String seconds) {
    return 'Yangi kodni $seconds soniyadan keyin olish mumkin';
  }

  @override
  String get resend => 'Yangi kod olish';

  @override
  String get changePhone => 'Raqamni o‘zgartirish';

  @override
  String get signIn => 'Kirish';

  @override
  String get ordersTitle => 'Buyurtmalarim';

  @override
  String get ordersSignIn => 'Buyurtmalaringizni ko‘rish uchun kiring.';

  @override
  String get ordersEmpty => 'Siz hali hech narsa buyurtma qilmagansiz.';

  @override
  String get browseMarket => 'Bozorni ko‘rish';

  @override
  String get statusWaiting => 'Fermer javobi kutilmoqda';

  @override
  String get statusAccepted => 'Qabul qilindi';

  @override
  String get statusReady => 'Olib ketishga tayyor';

  @override
  String get statusOnTheWay => 'Yo‘lda';

  @override
  String get statusReceived => 'Topshirildi';

  @override
  String get statusDeclined => 'Rad etildi';

  @override
  String get statusCancelled => 'Bekor qilindi';

  @override
  String get statusExpired => 'Muddati tugadi';

  @override
  String helpWaiting(String time) {
    return 'Fermer buyurtmani qabul qiladi yoki rad etadi. Javob muddati: $time.';
  }

  @override
  String get helpAccepted => 'Fermer mahsulotni tayyorlamoqda.';

  @override
  String get helpReady => 'Mahsulotni xo‘jalikdan olib ketishingiz mumkin.';

  @override
  String get helpOnTheWay => 'Fermer mahsulotni sizga olib kelmoqda.';

  @override
  String get helpReceived => 'Mahsulotni oldingiz.';

  @override
  String get helpDeclined =>
      'Fermer buyurtmani qabul qilmadi. Siz hech narsa to‘lamadingiz.';

  @override
  String get helpCancelled =>
      'Buyurtma bekor qilingan. Mahsulot bozorga qaytdi.';

  @override
  String get helpExpired =>
      'Fermer vaqtida javob bermadi. Siz hech narsa to‘lamadingiz.';

  @override
  String reasonGiven(String reason) {
    return 'Sabab: $reason';
  }

  @override
  String get price => 'Narxi';

  @override
  String get farmerName => 'Fermer';

  @override
  String get buyer => 'Xaridor';

  @override
  String get handover => 'Topshirish';

  @override
  String get place => 'Joyi';

  @override
  String get callFarmer => 'Fermerga qo‘ng‘iroq qilish';

  @override
  String callFailed(String phone) {
    return 'Qo‘ng‘iroq ochilmadi. Raqam: $phone';
  }

  @override
  String get received => 'Mahsulotni oldim';

  @override
  String get receivedAsk => 'Mahsulotni oldingizmi?';

  @override
  String get receivedText => 'Tasdiqlaganingizdan keyin buyurtma yopiladi.';

  @override
  String get notYet => 'Hali yo‘q';

  @override
  String get cancelOrder => 'Buyurtmani bekor qilish';

  @override
  String get cancelReason => 'Nega bekor qilyapsiz? Fermer buni ko‘radi.';

  @override
  String get keepOrder => 'Bekor qilmaslik';

  @override
  String get accountTitle => 'Hosil hisobingiz';

  @override
  String get accountSignIn =>
      'Buyurtma berish va biznesingizni qo‘shish uchun kiring.';

  @override
  String get yourName => 'Ismingiz';

  @override
  String get nameHint => 'Fermer sizni shu ism bilan ko‘radi';

  @override
  String get nameMissing => 'Ism qo‘shish';

  @override
  String get language => 'Til';

  @override
  String get businesses => 'Bizneslarim';

  @override
  String get signOut => 'Hisobdan chiqish';

  @override
  String get signOutAsk => 'Hisobdan chiqasizmi?';

  @override
  String get cancel => 'Orqaga';

  @override
  String get tryAgain => 'Qayta urinish';

  @override
  String get noConnection =>
      'Internetga ulanib bo‘lmadi. Aloqani tekshirib, qayta urinib ko‘ring.';

  @override
  String get unknownProblem =>
      'Xatolik yuz berdi. Keyinroq qayta urinib ko‘ring.';

  @override
  String regionName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'ANDIJAN': 'Andijon',
      'BUKHARA': 'Buxoro',
      'FERGANA': 'Farg‘ona',
      'JIZZAKH': 'Jizzax',
      'KARAKALPAKSTAN': 'Qoraqalpog‘iston',
      'KASHKADARYA': 'Qashqadaryo',
      'KHOREZM': 'Xorazm',
      'NAMANGAN': 'Namangan',
      'NAVOI': 'Navoiy',
      'SAMARKAND': 'Samarqand',
      'SIRDARYA': 'Sirdaryo',
      'SURKHANDARYA': 'Surxondaryo',
      'TASHKENT_CITY': 'Toshkent shahri',
      'TASHKENT_REGION': 'Toshkent viloyati',
      'other': '',
    });
    return '$_temp0';
  }
}
