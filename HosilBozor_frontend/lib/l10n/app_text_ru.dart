// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_text.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppTextRu extends AppText {
  AppTextRu([String locale = 'ru']) : super(locale);

  @override
  String get tabMarket => 'Рынок';

  @override
  String get tabOrders => 'Заказы';

  @override
  String get tabAccount => 'Профиль';

  @override
  String get marketSlogan => 'Покупки оптом';

  @override
  String get marketTitle => 'Покупайте прямо у фермера';

  @override
  String get searchHint => 'Продукт, хозяйство или район';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get filterProduct => 'Продукт';

  @override
  String get filterRegion => 'Регион';

  @override
  String get filterPrice => 'Цена и порядок';

  @override
  String get allProducts => 'Все продукты';

  @override
  String get allRegions => 'Все регионы';

  @override
  String get priceFrom => 'Цена от, сум';

  @override
  String get priceTo => 'Цена до, сум';

  @override
  String get sortNewest => 'Сначала новые';

  @override
  String get sortCheapest => 'Сначала дешёвые';

  @override
  String get sortExpensive => 'Сначала дорогие';

  @override
  String get showResults => 'Показать';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get nothingFound =>
      'Ничего не найдено. Выберите другой продукт или регион.';

  @override
  String get marketEmpty => 'На рынке пока нет продуктов. Загляните позже.';

  @override
  String get perKg => 'сум за кг';

  @override
  String sum(String amount) {
    return '$amount сум';
  }

  @override
  String kg(String amount) {
    return '$amount кг';
  }

  @override
  String fromKg(String amount) {
    return 'от $amount кг';
  }

  @override
  String get back => 'Назад';

  @override
  String get available => 'В наличии';

  @override
  String get minimumOrder => 'Минимальный заказ';

  @override
  String get harvest => 'Дата сбора';

  @override
  String get farm => 'Хозяйство';

  @override
  String get howMuch => 'Сколько вам нужно?';

  @override
  String get less => 'Меньше';

  @override
  String get more => 'Больше';

  @override
  String get typeQuantity => 'Ввести количество';

  @override
  String quantityStep(String minimum, String step) {
    return 'Минимум $minimum кг, далее шагом $step кг.';
  }

  @override
  String get quantityWrong => 'Введите количество числом.';

  @override
  String get done => 'Готово';

  @override
  String get howGet => 'Как вы получите заказ?';

  @override
  String get pickup => 'Заберу сам';

  @override
  String get farmerDelivers => 'Привезёт фермер';

  @override
  String get payOnHandover => 'Оплата фермеру при получении';

  @override
  String get total => 'Итого';

  @override
  String get continueOrder => 'Продолжить';

  @override
  String get soldOut => 'Этого продукта сейчас нет в продаже.';

  @override
  String get backToMarket => 'Вернуться на рынок';

  @override
  String get checkTitle => 'Проверьте заказ';

  @override
  String get whoBuys => 'Кто покупает?';

  @override
  String get needBusiness =>
      'Чтобы сделать заказ, добавьте свой магазин, ресторан или другой бизнес.';

  @override
  String get addBusiness => 'Добавить бизнес';

  @override
  String get editBusiness => 'Изменить бизнес';

  @override
  String get businessName => 'Название бизнеса';

  @override
  String get businessType => 'Тип';

  @override
  String get typeShop => 'Магазин';

  @override
  String get typeRestaurant => 'Ресторан или столовая';

  @override
  String get typeWholesaler => 'Оптовик';

  @override
  String get typeOther => 'Другое';

  @override
  String get region => 'Регион';

  @override
  String get address => 'Адрес';

  @override
  String get addressHint => 'Район, улица и дом';

  @override
  String get deliverTo => 'Куда привезти?';

  @override
  String get save => 'Сохранить';

  @override
  String get fillIn => 'Обязательное поле.';

  @override
  String get placeOrder => 'Заказать';

  @override
  String get unsureOrder =>
      'Связь прервалась, и мы не знаем, дошёл ли заказ. Нажмите ещё раз: второй заказ не появится.';

  @override
  String get signInTitle => 'Ваш номер телефона';

  @override
  String get signInText => 'Код для входа придёт в Telegram на этот номер.';

  @override
  String get phone => 'Номер телефона';

  @override
  String get phoneWrong => 'Введите все 9 цифр номера.';

  @override
  String get sendCode => 'Получить код';

  @override
  String get codeTitle => 'Введите код';

  @override
  String codeText(String phone) {
    return 'Мы отправили 6-значный код в Telegram на номер $phone.';
  }

  @override
  String get code => 'Код';

  @override
  String get codeWrong => 'Введите 6 цифр.';

  @override
  String resendIn(String seconds) {
    return 'Новый код можно получить через $seconds с';
  }

  @override
  String get resend => 'Получить новый код';

  @override
  String get changePhone => 'Изменить номер';

  @override
  String get signIn => 'Войти';

  @override
  String get ordersTitle => 'Мои заказы';

  @override
  String get ordersSignIn => 'Войдите, чтобы увидеть свои заказы.';

  @override
  String get ordersEmpty => 'Вы ещё ничего не заказывали.';

  @override
  String get browseMarket => 'Посмотреть рынок';

  @override
  String get statusWaiting => 'Ждём ответа фермера';

  @override
  String get statusAccepted => 'Принят';

  @override
  String get statusReady => 'Готов к выдаче';

  @override
  String get statusOnTheWay => 'В пути';

  @override
  String get statusReceived => 'Получен';

  @override
  String get statusDeclined => 'Отклонён';

  @override
  String get statusCancelled => 'Отменён';

  @override
  String get statusExpired => 'Срок истёк';

  @override
  String helpWaiting(String time) {
    return 'Фермер примет или отклонит заказ. Срок ответа: $time.';
  }

  @override
  String get helpAccepted => 'Фермер готовит ваш заказ.';

  @override
  String get helpReady => 'Заказ можно забрать в хозяйстве.';

  @override
  String get helpOnTheWay => 'Фермер везёт вам заказ.';

  @override
  String get helpReceived => 'Вы получили заказ.';

  @override
  String get helpDeclined => 'Фермер не принял заказ. Вы ничего не заплатили.';

  @override
  String get helpCancelled => 'Заказ отменён. Продукт вернулся на рынок.';

  @override
  String get helpExpired =>
      'Фермер не ответил вовремя. Вы ничего не заплатили.';

  @override
  String reasonGiven(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get price => 'Цена';

  @override
  String get farmerName => 'Фермер';

  @override
  String get buyer => 'Покупатель';

  @override
  String get handover => 'Получение';

  @override
  String get place => 'Место';

  @override
  String get callFarmer => 'Позвонить фермеру';

  @override
  String callFailed(String phone) {
    return 'Не удалось открыть звонок. Номер: $phone';
  }

  @override
  String get received => 'Я получил заказ';

  @override
  String get receivedAsk => 'Вы получили заказ?';

  @override
  String get receivedText => 'После подтверждения заказ закроется.';

  @override
  String get notYet => 'Ещё нет';

  @override
  String get cancelOrder => 'Отменить заказ';

  @override
  String get cancelReason => 'Почему вы отменяете? Фермер это увидит.';

  @override
  String get keepOrder => 'Не отменять';

  @override
  String get accountTitle => 'Ваш профиль Hosil';

  @override
  String get accountSignIn =>
      'Войдите, чтобы делать заказы и добавить свой бизнес.';

  @override
  String get yourName => 'Ваше имя';

  @override
  String get nameHint => 'Это имя увидят другие';

  @override
  String get nameMissing => 'Добавить имя';

  @override
  String get language => 'Язык';

  @override
  String get businesses => 'Мой бизнес';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutAsk => 'Выйти из профиля?';

  @override
  String get cancel => 'Назад';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get noConnection =>
      'Нет связи. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get unknownProblem => 'Произошла ошибка. Попробуйте позже.';

  @override
  String get tabProduce => 'Мои продукты';

  @override
  String get salesTitle => 'Заказы покупателей';

  @override
  String get salesSignIn => 'Войдите, чтобы увидеть заказы вашего хозяйства.';

  @override
  String get salesEmpty =>
      'Заказов пока нет. Покупатели найдут вас по вашим продуктам.';

  @override
  String get seeProduce => 'Посмотреть мои продукты';

  @override
  String answerBy(String time) {
    return 'Срок ответа: $time';
  }

  @override
  String get newOrder => 'Новый заказ';

  @override
  String sellerWaiting(String time) {
    return 'Примите заказ, если можете поставить это количество. Срок ответа: $time.';
  }

  @override
  String get sellerAccepted => 'Подготовьте продукт к передаче.';

  @override
  String get sellerReady =>
      'Покупатель может забрать заказ. Когда он подтвердит получение, заказ закроется.';

  @override
  String get sellerOnTheWay =>
      'Продукт в пути к покупателю. Когда он подтвердит получение, заказ закроется.';

  @override
  String get sellerReceived => 'Покупатель получил заказ.';

  @override
  String get sellerDeclined => 'Вы отклонили заказ. Продукт вернулся на рынок.';

  @override
  String get sellerExpired =>
      'На заказ не ответили вовремя. Продукт вернулся на рынок.';

  @override
  String get buyerCollects => 'Покупатель заберёт сам';

  @override
  String get youDeliver => 'Вы привозите сами';

  @override
  String get buyerContact => 'Контактное лицо';

  @override
  String get acceptOrder => 'Принять заказ';

  @override
  String get declineOrder => 'Отклонить';

  @override
  String get declineReason =>
      'Почему вы отклоняете заказ? Покупатель это увидит.';

  @override
  String get optional => 'Необязательно.';

  @override
  String get markReady => 'Отметить, что заказ готов';

  @override
  String get markOnTheWay => 'Отметить, что заказ в пути';

  @override
  String get callBuyer => 'Позвонить покупателю';

  @override
  String get cancelReasonSeller =>
      'Почему вы отменяете? Покупатель это увидит.';

  @override
  String get produceSignIn => 'Войдите, чтобы продавать продукты.';

  @override
  String get needFarm => 'Чтобы продавать, сначала добавьте своё хозяйство.';

  @override
  String get addFarm => 'Добавить хозяйство';

  @override
  String get editFarm => 'Изменить хозяйство';

  @override
  String get farms => 'Мои хозяйства';

  @override
  String get farmName => 'Название хозяйства';

  @override
  String get district => 'Район';

  @override
  String get pickupPoint => 'Место выдачи';

  @override
  String get pickupPointHint => 'Село, улица или ориентир';

  @override
  String get farmPending => 'На проверке';

  @override
  String get farmVerified => 'Подтверждено';

  @override
  String get farmRejected => 'Не подтверждено';

  @override
  String get farmPendingHelp =>
      'Мы проверяем хозяйство. После подтверждения ваши продукты появятся на рынке.';

  @override
  String get farmRejectedHelp =>
      'Хозяйство не подтверждено. Исправьте данные и сохраните, мы проверим снова.';

  @override
  String get noProduce => 'В этом хозяйстве пока нет продуктов.';

  @override
  String get addProduce => 'Добавить продукт';

  @override
  String get editProduce => 'Изменить продукт';

  @override
  String get listingOnSale => 'В продаже';

  @override
  String get listingPaused => 'Остановлено';

  @override
  String get listingHidden => 'Скрыто сотрудниками';

  @override
  String get listingSoldOut => 'Закончилось';

  @override
  String get listingNotYet => 'Ещё не на рынке';

  @override
  String get produceName => 'Название';

  @override
  String get priceField => 'Цена за 1 кг, сум';

  @override
  String get availableField => 'В наличии, кг';

  @override
  String get minimumField => 'Минимальный заказ, кг';

  @override
  String get stepField => 'Шаг заказа, кг';

  @override
  String get stepHelp => 'Покупатель добавляет к минимуму по столько кг.';

  @override
  String get description => 'Описание (необязательно)';

  @override
  String get numberWrong => 'Введите число, например 1 500.';

  @override
  String get minimumTooBig =>
      'Минимальный заказ не может быть больше, чем есть в наличии.';

  @override
  String get onSaleAsk => 'Показывать на рынке?';

  @override
  String get sellNow => 'Да, продаётся';

  @override
  String get pauseNow => 'Нет, временно остановить';

  @override
  String stockChanged(String amount) {
    return 'Пока вы вводили данные, количество изменилось. Сейчас в наличии $amount кг. Проверьте и сохраните ещё раз.';
  }

  @override
  String get unsureProduce =>
      'Связь прервалась, и мы не знаем, сохранён ли продукт. Нажмите ещё раз: второй раз он не добавится.';

  @override
  String get draftKept => 'Мы сохранили то, что вы вводили раньше.';

  @override
  String get startOver => 'Начать заново';

  @override
  String get produceAdded => 'Продукт добавлен.';

  @override
  String get tradeAsk => 'Что вы делаете в Hosil Bozor?';

  @override
  String get buying => 'Покупаю';

  @override
  String get buyingFor => 'Для магазинов, ресторанов и оптовиков';

  @override
  String get selling => 'Продаю';

  @override
  String get sellingFor => 'Для хозяйств, которые продают урожай оптом';

  @override
  String get accountSellSignIn =>
      'Войдите, чтобы добавить хозяйство и продукты.';

  @override
  String regionName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'ANDIJAN': 'Андижан',
      'BUKHARA': 'Бухара',
      'FERGANA': 'Фергана',
      'JIZZAKH': 'Джизак',
      'KARAKALPAKSTAN': 'Каракалпакстан',
      'KASHKADARYA': 'Кашкадарья',
      'KHOREZM': 'Хорезм',
      'NAMANGAN': 'Наманган',
      'NAVOI': 'Навои',
      'SAMARKAND': 'Самарканд',
      'SIRDARYA': 'Сырдарья',
      'SURKHANDARYA': 'Сурхандарья',
      'TASHKENT_CITY': 'город Ташкент',
      'TASHKENT_REGION': 'Ташкентская область',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get photos => 'Фото';

  @override
  String photosHelp(int count) {
    return 'До $count фото. Первое видно на рынке.';
  }

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get takePhoto => 'Сфотографировать';

  @override
  String get choosePhotos => 'Выбрать из галереи';

  @override
  String get removePhoto => 'Убрать фото';

  @override
  String photoOf(int number, int count) {
    return 'Фото $number из $count';
  }

  @override
  String get photoProblem => 'Не удалось открыть фото. Попробуйте другое.';

  @override
  String get photosNotSent =>
      'Продукт сохранён, но не все фото отправлены. Нажмите «Сохранить» ещё раз.';

  @override
  String get verifiedFarm => 'Проверенное хозяйство';

  @override
  String get otherProducts => 'Другие';

  @override
  String inStock(String amount) {
    return '$amount кг в наличии';
  }

  @override
  String harvested(String date) {
    return 'Сбор: $date';
  }

  @override
  String get telegramTitle => 'Сообщения в Telegram';

  @override
  String get telegramOff =>
      'Узнавайте о новых заказах и изменениях сразу в Telegram.';

  @override
  String get telegramOn => 'Сообщения о ваших заказах приходят в Telegram.';

  @override
  String get telegramConnect => 'Подключить Telegram';

  @override
  String get telegramDisconnect => 'Отключить сообщения';

  @override
  String get telegramConnected => 'Telegram подключён.';

  @override
  String get telegramNotOpened =>
      'Не удалось открыть Telegram. Проверьте, установлен ли он на телефоне.';
}
