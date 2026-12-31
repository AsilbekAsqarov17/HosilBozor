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
  String get nameHint => 'Boshqalar sizni shu ism bilan ko‘radi';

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
  String get tabProduce => 'Mahsulotlarim';

  @override
  String get salesTitle => 'Kelgan buyurtmalar';

  @override
  String get salesSignIn =>
      'Xo‘jaligingizga kelgan buyurtmalarni ko‘rish uchun kiring.';

  @override
  String get salesEmpty =>
      'Hali buyurtma yo‘q. Xaridorlar sizni mahsulotlaringiz orqali topadi.';

  @override
  String get seeProduce => 'Mahsulotlarimni ko‘rish';

  @override
  String answerBy(String time) {
    return 'Javob muddati: $time';
  }

  @override
  String get newOrder => 'Yangi buyurtma';

  @override
  String sellerWaiting(String time) {
    return 'Shu miqdorni bera olsangiz, qabul qiling. Javob muddati: $time.';
  }

  @override
  String get sellerAccepted => 'Mahsulotni topshirishga tayyorlang.';

  @override
  String get sellerReady =>
      'Xaridor kelib olib ketishi mumkin. U olganini tasdiqlagach, buyurtma yopiladi.';

  @override
  String get sellerOnTheWay =>
      'Mahsulot xaridorga yo‘lda. U olganini tasdiqlagach, buyurtma yopiladi.';

  @override
  String get sellerReceived => 'Xaridor mahsulotni oldi.';

  @override
  String get sellerDeclined =>
      'Siz buyurtmani rad etdingiz. Mahsulot bozorga qaytdi.';

  @override
  String get sellerExpired =>
      'Buyurtmaga vaqtida javob berilmadi. Mahsulot bozorga qaytdi.';

  @override
  String get buyerCollects => 'Xaridor olib ketadi';

  @override
  String get youDeliver => 'O‘zingiz yetkazasiz';

  @override
  String get buyerContact => 'Aloqa uchun';

  @override
  String get acceptOrder => 'Qabul qilish';

  @override
  String get declineOrder => 'Rad etish';

  @override
  String get declineReason => 'Nega rad etyapsiz? Xaridor buni ko‘radi.';

  @override
  String get optional => 'Yozish shart emas.';

  @override
  String get markReady => 'Tayyor deb belgilash';

  @override
  String get markOnTheWay => 'Yo‘lga chiqdi deb belgilash';

  @override
  String get callBuyer => 'Xaridorga qo‘ng‘iroq qilish';

  @override
  String get cancelReasonSeller =>
      'Nega bekor qilyapsiz? Xaridor buni ko‘radi.';

  @override
  String get produceSignIn => 'Mahsulot sotish uchun kiring.';

  @override
  String get needFarm =>
      'Mahsulot sotish uchun avval xo‘jaligingizni qo‘shing.';

  @override
  String get addFarm => 'Xo‘jalik qo‘shish';

  @override
  String get editFarm => 'Xo‘jalikni o‘zgartirish';

  @override
  String get farms => 'Xo‘jaliklarim';

  @override
  String get farmName => 'Xo‘jalik nomi';

  @override
  String get district => 'Tuman';

  @override
  String get pickupPoint => 'Olib ketish joyi';

  @override
  String get pickupPointHint => 'Qishloq, ko‘cha yoki mo‘ljal';

  @override
  String get farmPending => 'Tekshirilmoqda';

  @override
  String get farmVerified => 'Tasdiqlangan';

  @override
  String get farmRejected => 'Tasdiqlanmadi';

  @override
  String get farmPendingHelp =>
      'Xodimlarimiz xo‘jalikni tekshirmoqda. Tasdiqlangach, mahsulotlaringiz bozorda ko‘rinadi.';

  @override
  String get farmRejectedHelp =>
      'Xo‘jalik tasdiqlanmadi. Ma’lumotlarni tuzatib saqlang, biz qayta tekshiramiz.';

  @override
  String get noProduce => 'Bu xo‘jalikda hali mahsulot yo‘q.';

  @override
  String get addProduce => 'Mahsulot qo‘shish';

  @override
  String get editProduce => 'Mahsulotni o‘zgartirish';

  @override
  String get listingOnSale => 'Sotuvda';

  @override
  String get listingPaused => 'To‘xtatilgan';

  @override
  String get listingHidden => 'Xodimlar yashirgan';

  @override
  String get listingSoldOut => 'Qolmagan';

  @override
  String get listingNotYet => 'Hali bozorda emas';

  @override
  String get produceName => 'Nomi';

  @override
  String get priceField => '1 kg narxi, so‘m';

  @override
  String get availableField => 'Mavjud, kg';

  @override
  String get minimumField => 'Eng kam buyurtma, kg';

  @override
  String get stepField => 'Qo‘shish qadami, kg';

  @override
  String get stepHelp => 'Xaridor eng kam miqdorga shuncha kg dan qo‘shadi.';

  @override
  String get description => 'Tavsif (shart emas)';

  @override
  String get numberWrong => 'Son bilan yozing, masalan 1 500.';

  @override
  String get minimumTooBig =>
      'Eng kam buyurtma mavjud miqdordan ko‘p bo‘lmasin.';

  @override
  String get onSaleAsk => 'Bozorda ko‘rinsinmi?';

  @override
  String get sellNow => 'Ha, sotuvda';

  @override
  String get pauseNow => 'Yo‘q, vaqtincha to‘xtatish';

  @override
  String stockChanged(String amount) {
    return 'Siz yozayotganda miqdor o‘zgardi. Hozir $amount kg bor. Tekshirib, qayta saqlang.';
  }

  @override
  String get unsureProduce =>
      'Internet uzildi, mahsulot saqlanganini bilmaymiz. Qayta bosing: ikkinchi marta qo‘shilmaydi.';

  @override
  String get draftKept => 'Avval yozganlaringiz saqlab qolindi.';

  @override
  String get startOver => 'Boshidan boshlash';

  @override
  String get produceAdded => 'Mahsulot qo‘shildi.';

  @override
  String get tradeAsk => 'Hosil Bozorda nima qilasiz?';

  @override
  String get buying => 'Sotib olaman';

  @override
  String get buyingFor => 'Do‘kon, restoran va ulgurji savdogarlar uchun';

  @override
  String get selling => 'Sotaman';

  @override
  String get sellingFor => 'Hosilini ulgurji sotadigan xo‘jaliklar uchun';

  @override
  String get accountSellSignIn =>
      'Xo‘jaligingiz va mahsulotlaringizni qo‘shish uchun kiring.';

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

  @override
  String get photos => 'Rasmlar';

  @override
  String photosHelp(int count) {
    return '$count tagacha rasm. Birinchisi bozorda ko‘rinadi.';
  }

  @override
  String get addPhoto => 'Rasm qo‘shish';

  @override
  String get takePhoto => 'Suratga olish';

  @override
  String get choosePhotos => 'Galereyadan tanlash';

  @override
  String get removePhoto => 'Rasmni olib tashlash';

  @override
  String photoOf(int number, int count) {
    return '$number-rasm, jami $count ta';
  }

  @override
  String get photoProblem =>
      'Rasmni ochib bo‘lmadi. Boshqa rasmni sinab ko‘ring.';

  @override
  String get photosNotSent =>
      'Mahsulot saqlandi, lekin rasmlar to‘liq yuborilmadi. Yana «Saqlash»ni bosing.';

  @override
  String get verifiedFarm => 'Tekshirilgan xo‘jalik';

  @override
  String get otherProducts => 'Boshqalar';

  @override
  String inStock(String amount) {
    return '$amount kg bor';
  }

  @override
  String harvested(String date) {
    return 'Hosil: $date';
  }

  @override
  String get telegramTitle => 'Telegramdagi xabarlar';

  @override
  String get telegramOff =>
      'Yangi buyurtma va o‘zgarishlar haqida Telegramda darhol bilib oling.';

  @override
  String get telegramOn =>
      'Buyurtmalaringiz haqidagi xabarlar Telegramga keladi.';

  @override
  String get telegramConnect => 'Telegramni ulash';

  @override
  String get telegramDisconnect => 'Xabarlarni o‘chirish';

  @override
  String get telegramConnected => 'Telegram ulandi.';

  @override
  String get telegramNotOpened =>
      'Telegram ochilmadi. U telefoningizga o‘rnatilganini tekshiring.';
}
