import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'backend.dart';
import 'install_helper.dart';

/// Android үчүн APK жүктөө шилтемеси (GitHub Releases'ке автоматтык жүктөлөт)
const apkUrl = 'https://github.com/esakg2027/birge/releases/latest/download/birge.apk';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Db.init();
  runApp(const BirgeApp());
}

// ============================================================
// ТҮСТӨР
// ============================================================
class C {
  static final ValueNotifier<bool> dark = ValueNotifier(false);
  static final ValueNotifier<bool> ru = ValueNotifier(false);
  static const red = Color(0xFFE8412F);
  static const gold = Color(0xFFF7B731);
  static const teal = Color(0xFF12B5A6);
  static bool get d => dark.value;
  static Color get bg => d ? const Color(0xFF16120F) : const Color(0xFFFFF8F0);
  static Color get card => d ? const Color(0xFF221C18) : const Color(0xFFFFFFFF);
  static Color get border => d ? const Color(0xFF3A312B) : const Color(0xFFF1E7DA);
  static Color get text => d ? const Color(0xFFF5EFE6) : const Color(0xFF231A15);
  static Color get muted => d ? const Color(0xFFA9A096) : const Color(0xFF857A70);
  static Color get accent => d ? gold : const Color(0xFFE8412F);
}

// ============================================================
// ТИЛ (КЫР / РУС)
// ============================================================
const Map<String, String> _ru = {
  // категориялар
  'Баары': 'Все',
  'Той буюмдары': 'Для торжеств',
  'Жайлоо жана кемпинг': 'Джайлоо и кемпинг',
  'Улуттук кийим': 'Национальная одежда',
  'Кол өнөрчүлүк': 'Рукоделие и ремёсла',
  'Үй жана оңдоо': 'Дом и ремонт',
  'Балдар буюмдары': 'Для детей',
  'Электроника': 'Электроника',
  'Спорт': 'Спорт',
  'Окуу': 'Учёба и хобби',
  // абал
  'Жаңы': 'Новое',
  'Абдан жакшы': 'Отличное',
  'Жакшы': 'Хорошее',
  'Канааттандырарлык': 'Нормальное',
  'Оңдоону талап кылат': 'Нужен ремонт',
  // шаарлар
  'Бишкек': 'Бишкек',
  'Ош': 'Ош',
  'Ысык-Көл': 'Иссык-Куль',
  'Нарын': 'Нарын',
  'Каракол': 'Каракол',
  'Талас': 'Талас',
  'Чолпон-Ата': 'Чолпон-Ата',
  'Кыргызстан': 'Кыргызстан',
  // навигация
  'Башкы': 'Главная',
  'Сакталган': 'Избранное',
  'Чат': 'Чат',
  'Профиль': 'Профиль',
  'Кутман таң': 'Доброе утро',
  'Кутман күн': 'Добрый день',
  'Кутман кеч': 'Добрый вечер',
  'Кутман түн': 'Доброй ночи',
  'Бирге — бардыгы жакын': 'Вместе — всё рядом',
  'Өз жарыяңды кош': 'Подать объявление',
  'Бөлүш. Колдон. Жардамдаш.': 'Делись. Пользуйся. Помогай.',
  'Эмне издеп жатасың?': 'Что вы ищете?',
  'Категориялар': 'Категории',
  'Сага сунуштайбыз': 'Найдено для вас',
  'Актуалдуу': 'Популярное',
  'Баарын көрүү': 'Смотреть все',
  'буюм': 'шт.',
  'Бардыгы': 'Все',
  'Бекер': 'Бесплатно',
  'Бирге алуу': 'Вскладчину',
  'Менин шаарым': 'Мой город',
  'Бирге ижарага алуу': 'Арендовать вскладчину',
  'Буюмду бир нече киши бөлүшүп ижарага алат — ар бирине арзан': 'Вещь арендуют вскладчину несколько человек — каждому выходит дешевле',
  'Бир кишиге': 'На одного',
  'Сиз кошулдуңуз': 'Вы в группе',
  'Топ толду': 'Группа набрана',
  'киши': 'чел.',
  'күн': 'день',
  'Буюм табылган жок': 'Ничего не найдено',
  'Башка категорияны же сөздү байкап көр': 'Попробуйте другую категорию или другое слово',
  'Азырынча сакталган жок': 'В избранном пока пусто',
  'Жүрөкчөнү басып, жактырганыңды сакта': 'Нажмите на сердечко, чтобы сохранить понравившееся',
  'Сакталган буюмдар': 'Избранные вещи',
  'Жактырган буюмдарың ушул жерде': 'Здесь ваши любимые вещи',
  'Чаттар': 'Чаты',
  'Буюм ээлери менен сүйлөшүүлөр': 'Переписка с владельцами вещей',
  'Азырынча чаттар жок': 'Чатов пока нет',
  'Буюмга кирип «Байланышуу» басыңыз': 'Откройте вещь и нажмите «Связаться»',
  'Сүйлөшүүнү баштаңыз': 'Начните разговор',
  'Байланышуу': 'Связаться',
  'Билдирүү жаз...': 'Напишите сообщение...',
  'Салам! Буюм боюнча сурооңузду жазыңыз.': 'Здравствуйте! Напишите свой вопрос о вещи.',
  'Бул буюм бош бекен?': 'Эта вещь свободна?',
  'Качан алып кетсем болот?': 'Когда можно забрать?',
  'Дарегиңиз кайда?': 'Где вы находитесь?',
  'Баасын азайтсаңыз болобу?': 'Можно ли немного снизить цену?',
  'Салам!': 'Здравствуйте!',
  'Ооба, буюм бош.': 'Да, вещь свободна.',
  'Күн сайын 10:00дөн 20:00гө чейин алып кетсеңиз болот.': 'Забрать можно каждый день с 10:00 до 20:00.',
  'Баасы жарыяда жазылган, бирок макулдашсак болот.': 'Цена указана в объявлении, но договориться можно.',
  'Дарек': 'Адрес',
  'Макул, ойлонуп көрөйүн.': 'Хорошо, я подумаю.',
  'Жакшы, буйрутма бергенден кийин жазыңыз.': 'Хорошо, напишите после оформления заказа.',
  'Албетте, суроо болсо жазыңыз.': 'Конечно, пишите, если будут вопросы.',
  'Жабуу': 'Закрыть',
  'Жок': 'Нет',
  'Менин профилим': 'Мой профиль',
  'Жеке кабинетиңди башкар': 'Управляйте личным кабинетом',
  'Жарыялар': 'Объявления',
  'Берекет': 'Даром',
  'Чаттар ': 'Чаты',
  'Ишеним деңгээли': 'Уровень доверия',
  'Жаңы кошулган': 'Новичок',
  'Дос': 'Друг',
  'Ишенимдүү': 'Надёжный',
  'Аксакал': 'Аксакал',
  'АККАУНТ': 'АККАУНТ',
  'ЖАРДАМ': 'ПОМОЩЬ',
  'Жеке маалыматтар': 'Личные данные',
  'Атыңды жана шаарыңды өзгөртүү': 'Изменить имя и город',
  'Менин жарыяларым': 'Мои объявления',
  'Жарыяларды көрүү жана өчүрүү': 'Просмотр и удаление объявлений',
  'Менин буйрутмаларым': 'Мои заказы',
  'Алган жана төлөгөн буюмдар': 'Взятые и оплаченные вещи',
  'Төлөм картасы': 'Платёжные карты',
  'Карталарды улоо жана башкаруу': 'Привязка и управление картами',
  'Паспорт текшерүү': 'Проверка паспорта',
  'Ырасталды': 'Подтверждено',
  'Буюм алуу үчүн керек': 'Нужно, чтобы брать вещи',
  'Билдирүүлөр': 'Уведомления',
  'Жаңы аракеттер жана эскертүүлөр': 'Новые события и напоминания',
  'Жөндөөлөр': 'Настройки',
  'Тема жана тил': 'Тема и язык',
  'Караңгы тема': 'Тёмная тема',
  'Тил': 'Язык',
  'Чыгуу': 'Выйти',
  'Аккаунттан чыгуу': 'Выйти из аккаунта',
  'Азырынча билдирүү жок': 'Уведомлений пока нет',
  'Сизде азырынча жарыя жок': 'У вас пока нет объявлений',
  'Азырынча буйрутма жок': 'Заказов пока нет',
  'Азырынча карта жок': 'Карт пока нет',
  'Жаңы жарыя': 'Новое объявление',
  'Сүрөт тандоо': 'Выбрать фото',
  'Галереядан буюмдун сүрөтүн жүктө': 'Загрузите фото вещи из галереи',
  'Буюмдун аталышы': 'Название вещи',
  'Баасы (сом / күн)': 'Цена (сом в день)',
  'Шаар': 'Город',
  'Дареги (көчө, үй)': 'Адрес (улица, дом)',
  'Кыскача сүрөттөмө': 'Краткое описание',
  'Категория': 'Категория',
  'Буюмдун абалы': 'Состояние вещи',
  'Бекер берем (Берекет)': 'Отдаю даром (Береке)',
  'Бир нече киши бөлүшүп ижарага алсын': 'Разрешить аренду вскладчину',
  'Топтогу киши саны': 'Человек в группе',
  'Жарыялоо': 'Опубликовать',
  'Аталышы өтө кыска': 'Слишком короткое название',
  'Баасын сан менен жазыңыз': 'Укажите цену числом',
  'Жарыя ийгиликтүү кошулду!': 'Объявление добавлено!',
  'Жарыя өчүрүлдү': 'Объявление удалено',
  'Жарыяны өчүрөсүзбү?': 'Удалить объявление?',
  'Өчүрүү': 'Удалить',
  'Сактоо': 'Сохранить',
  'Жарыяны оңдоо': 'Редактировать объявление',
  'Жарыя жаңыртылды': 'Объявление обновлено',
  'Оңдоо': 'Изменить',
  'Аты-жөнү': 'Имя и фамилия',
  'Телефон номери': 'Номер телефона',
  'Маалыматтар сакталды!': 'Данные сохранены!',
  'Толук сүрөттөмөсү': 'Полное описание',
  'Ээси': 'Владелец',
  'Бул буюм бекер берилет. Жакшылык таратыңыз!': 'Эта вещь отдаётся даром. Творите добро!',
  'Тап': 'Найди',
  'Байланыш': 'Свяжись',
  'Бөлүш': 'Поделись',
  'Керектүү буюмду жакын жерден тап': 'Найди нужную вещь рядом с домом',
  'Ээси менен түз сүйлөш': 'Общайся с владельцем напрямую',
  'Өз буюмуңду бер, бата ал': 'Отдай свою вещь и получи бата — благодарность',
  'Улантуу': 'Далее',
  'Баштоо': 'Начать',
  'Өткөрүп жиберүү': 'Пропустить',
  'Телефон': 'Телефон',
  'Сиз жаңы жарыя коштуңуз': 'Вы добавили объявление',
  'Катталуу': 'Регистрация',
  'Кирүү': 'Вход',
  'Сырсөз': 'Пароль',
  'Аккаунт түзүү': 'Создать аккаунт',
  'Аккаунтуңузга кириңиз': 'Войдите в аккаунт',
  'Ар бир колдонуучу өз аты жана номери менен катталат': 'Каждый пользователь регистрируется со своим именем и номером',
  'Аты-жөнүңүздү жазыңыз': 'Введите имя и фамилию',
  'Телефон номерин туура жазыңыз (9 сан)': 'Введите номер правильно (9 цифр)',
  'Сырсөз кеминде 6 символ болсун': 'Пароль — не менее 6 символов',
  'Бул номер менен аккаунт бар': 'Аккаунт с этим номером уже существует',
  'Номер же сырсөз туура эмес': 'Неверный номер или пароль',
  'Жеке башты ырастоо': 'Подтверждение личности',
  'Буюмду алуу үчүн паспорт же ID-картаңыздын маалыматы керек. Бул сизди да, буюм ээсин да коргойт.': 'Чтобы взять вещь, нужны данные паспорта или ID-карты. Это защищает и вас, и владельца вещи.',
  'Паспорт / ID номери (мис: ID1234567)': 'Номер паспорта / ID (напр.: ID1234567)',
  'Паспорттун сүрөтүн жүктөө': 'Загрузить фото паспорта',
  'Номер туура эмес. Мисал: ID1234567': 'Неверный номер. Пример: ID1234567',
  'Документтин сүрөтүн жүктөңүз': 'Загрузите фото документа',
  'Ырастоо': 'Подтвердить',
  'Өз буюмуңузду ала албайсыз': 'Нельзя взять собственную вещь',
  'Бекер алуу': 'Взять даром',
  'Ижарага алуу': 'Арендовать',
  'Төлөм': 'Оплата',
  'Күн саны': 'Количество дней',
  'Жалпы': 'Итого',
  'Карта': 'Карта',
  'QR-код': 'QR-код',
  'Накталай': 'Наличные',
  'Картаны улоо': 'Привязать карту',
  'Башка карта улоо': 'Привязать другую карту',
  'Карта номери': 'Номер карты',
  'Мөөнөтү (ММ/ЖЖ)': 'Срок (ММ/ГГ)',
  'CVV': 'CVV',
  'Ээсинин аты (картадагыдай)': 'Имя владельца (как на карте)',
  'Картаны сактоо': 'Сохранить карту',
  'Карта номери туура эмес': 'Неверный номер карты',
  'Карта мөөнөтү туура эмес': 'Неверный срок действия карты',
  'CVV туура эмес': 'Неверный CVV',
  'Ээсинин атын жазыңыз': 'Введите имя владельца',
  'Банк колдонмоңуз менен QR-кодду сканерлеңиз': 'Отсканируйте QR-код в приложении вашего банка',
  'Төлөдүм': 'Я оплатил(а)',
  'Накталай төлөйм': 'Оплачу наличными',
  'Буюмду алганда ээсине накталай төлөйсүз.': 'Вы заплатите владельцу наличными при получении вещи.',
  'Төлөө': 'Оплатить',
  'сом': 'сом',
  'Буйрутма кабыл алынды': 'Заказ принят',
  'Буюм алынчу жер': 'Где забрать вещь',
  'Картадан көрүү': 'Показать на карте',
  'Буюм кайда': 'Где находится вещь',
  'Ээси менен чатта убакытты макулдашыңыз.': 'Согласуйте время с владельцем в чате.',
  'Карта менен': 'Картой',
  'QR менен': 'Через QR',
  'Накталай (жеткирүүдө)': 'Наличными при получении',
  'Пикирлер': 'Отзывы',
  'Пикир жаз...': 'Напишите отзыв...',
  'Баа бериңиз': 'Поставьте оценку',
  'Жөнөтүү': 'Отправить',
  'Азырынча пикир жок': 'Отзывов пока нет',
  'Биринчи болуп пикир жазыңыз': 'Напишите первый отзыв',
  'Пикириңиз кошулду': 'Ваш отзыв добавлен',
  'Кыргызча': 'Кыргызча',
  'Катталуу ишке ашкан жок, кайра аракет кылыңыз': 'Не удалось зарегистрироваться, попробуйте ещё раз',
  'Орнотуу': 'Установить',
  'Колдонмону орнотуу': 'Установить приложение',
  'Телефонуңузга орнотуп, колдонмодой колдонуңуз': 'Установите на телефон и пользуйтесь как приложением',
  'iPhone: Safari браузеринде «Бөлүшүү» баскычын басып, «Башкы экранга кошуу» тандаңыз.': 'iPhone: в Safari нажмите «Поделиться» и выберите «На экран Домой».',
  'Браузердин менюсун (⋮) ачып, «Колдонмону орнотуу» же «Башкы экранга кошуу» тандаңыз.': 'Откройте меню браузера (⋮) и выберите «Установить приложение» или «Добавить на главный экран».',
  'Орнотулгандан кийин БИРГЕ иконкасы телефонуңуздун экранында пайда болот.': 'После установки значок БИРГЕ появится на экране телефона.',
  'APK жүктөп алуу': 'Скачать APK',
};

String t(String s) => C.ru.value ? (_ru[s] ?? s) : s;

/// «кыргызча|русча» түрүндөгү эки тилдүү тексттен тандайт
String bi(String s) {
  final i = s.indexOf('|');
  if (i < 0) return s;
  return C.ru.value ? s.substring(i + 1) : s.substring(0, i);
}

String kgPart(String s) => s.split('|').first;
String clean(String s) => s.replaceAll('|', '/').trim();
String cap(String s, int n) => s.length > n ? s.substring(0, n) : s;

String money(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('\u00A0');
    b.write(s[i]);
  }
  return b.toString();
}

// ============================================================
// ТЕКСТ СТИЛДЕРИ
// ============================================================
TextStyle body(double size, {Color? color, FontWeight w = FontWeight.w600, double? height, double? ls}) =>
    GoogleFonts.manrope(fontSize: size, color: color ?? C.text, fontWeight: w, height: height, letterSpacing: ls).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']);
TextStyle disp(double size, {Color? color, FontWeight w = FontWeight.w800, double? height}) =>
    GoogleFonts.unbounded(fontSize: size, color: color ?? C.text, fontWeight: w, height: height).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']);

// ============================================================
// МОДЕЛДЕР
// ============================================================
class Review {
  final String author, text;
  final int stars;
  final DateTime date;
  Review(this.author, this.stars, this.text, this.date);
  factory Review.fromRow(JsonMap r) => Review((r['author_name'] as String?) ?? '', (r['stars'] as num).toInt(), (r['body'] as String?) ?? '', DateTime.parse(r['created_at'] as String).toLocal());
}

class PayCard {
  final String brand, last4, holder, exp;
  PayCard(this.brand, this.last4, this.holder, this.exp);
}

class Order {
  final String product, method;
  final int total, days;
  final bool share;
  final DateTime date;
  Order(this.product, this.total, this.method, this.date, this.days, this.share);
  factory Order.fromRow(JsonMap r) => Order((r['product_name'] as String?) ?? '', (r['total'] as num).toInt(), r['method'] as String, DateTime.parse(r['created_at'] as String).toLocal(), (r['days'] as num).toInt(), r['share'] == true);
}

class Note {
  final String key, arg;
  bool read;
  Note(this.key, this.arg, {this.read = false});
  factory Note.fromRow(JsonMap r) => Note(r['key'] as String, (r['arg'] as String?) ?? '', read: r['read'] == true);
}

class Msg {
  final String text;
  final String? key;
  final bool mine;
  final String id;
  Msg(this.text, this.mine, {this.key, this.id = ''});
  factory Msg.fromRow(JsonMap r) {
    final b = (r['body'] as String?) ?? '';
    return Msg(b, r['sender_id'] != null && r['sender_id'] == Db.uid, key: _ru.containsKey(b) ? b : null, id: '${r['id']}');
  }
  String get shown => key != null ? t(key!) : text;
}

class Chat {
  final Product product;
  final List<Msg> messages = [];
  final String id;
  Chat(this.product, {this.id = ''});
}

/// Ар бир колдонуучунун өз маалыматы (сакталгандар, чаттар, буйрутмалар...)
class Account {
  String name, phone, city, password, passportNo;
  String id = '', avatarUrl = '';
  bool passportOk;
  Uint8List? avatar;
  final List<PayCard> cards = [];
  final Set<String> favs = {};
  final Set<String> joined = {};
  final List<Order> orders = [];
  final List<Chat> chats = [];
  final List<Note> notes = [];
  Account({required this.name, required this.phone, required this.city, this.password = '', this.passportNo = '', this.passportOk = false});
  factory Account.fromRow(JsonMap r) {
    dynamic pp = r['profile_private'];
    if (pp is List) pp = pp.isEmpty ? null : pp.first;
    final Map priv = pp is Map ? pp : const {};
    return Account(
      name: (r['name'] as String?) ?? '',
      phone: (priv['phone'] as String?) ?? '',
      city: (r['city'] as String?) ?? 'Бишкек',
      passportNo: (priv['passport_masked'] as String?) ?? '',
      passportOk: priv['passport_ok'] == true,
    )
      ..id = '${r['id']}'
      ..avatarUrl = (r['avatar_url'] as String?) ?? '';
  }
}

class Product {
  final String id;
  String name, city, category, condition, description, image, owner, address, phone;
  String ownerId, assetKey;
  int price, joined, need, ownerPts, views;
  Uint8List? bytes;
  IconData icon;
  bool mine, free, ashar;
  final List<Review> reviews;
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.city,
    required this.category,
    required this.condition,
    required this.description,
    this.icon = Icons.inventory_2_rounded,
    this.image = '',
    this.owner = 'Айбек',
    this.address = '',
    this.phone = '+996 700 000 000',
    this.ownerId = '',
    this.assetKey = '',
    this.bytes,
    this.mine = false,
    this.free = false,
    this.ashar = false,
    this.joined = 0,
    this.need = 0,
    this.ownerPts = 5,
    this.views = 0,
    List<Review>? reviews,
  }) : reviews = reviews ?? [];

  /// Supabase-тин `products` сабынан (reviews жана group_members(count) менен) түзөт.
  factory Product.fromRow(JsonMap r, String? myId) {
    final seed = (r['seed_key'] as String?) ?? '';
    final cat = r['category'] as String;
    final price = (r['price'] as num).toInt();
    final need = (r['need'] as num?)?.toInt() ?? 0;
    final gm = r['group_members'];
    final extra = (gm is List && gm.isNotEmpty) ? ((gm.first as Map)['count'] as num).toInt() : 0;
    final revs = ((r['reviews'] as List?) ?? const []).map((e) => Review.fromRow(e as JsonMap)).toList()..sort((a, b) => b.date.compareTo(a.date));
    final ownerId = (r['owner_id'] as String?) ?? '';
    return Product(
      id: '${r['id']}',
      assetKey: seed,
      ownerId: ownerId,
      name: r['name'] as String,
      price: price,
      city: r['city'] as String,
      category: cat,
      condition: r['condition'] as String,
      description: (r['description'] as String?) ?? '',
      icon: seedIcons[seed] ?? catIcons[cat] ?? Icons.inventory_2_rounded,
      image: (r['image_url'] as String?) ?? '',
      owner: (r['owner_name'] as String?) ?? '',
      address: (r['address'] as String?) ?? '',
      phone: (r['phone'] as String?) ?? '',
      mine: myId != null && ownerId == myId,
      free: price == 0,
      ashar: need > 0,
      joined: ((r['joined_base'] as num?)?.toInt() ?? 0) + extra,
      need: need,
      ownerPts: (r['owner_pts'] as num?)?.toInt() ?? 1,
      views: (r['views'] as num?)?.toInt() ?? 0,
      reviews: revs,
    );
  }

  String get title => bi(name);
  String get desc => bi(description);
  String get ownerName => bi(owner);
  String get priceText => free ? t('Бекер') : '${money(price)} ${t('сом')} / ${t('күн')}';
  String get place => '${t(city)}${address.isEmpty ? '' : ', ${bi(address)}'}';
  int get share => need > 0 ? (price / need).ceil() : price;
  double get rating => reviews.isEmpty ? 0 : reviews.fold<int>(0, (s, r) => s + r.stars) / reviews.length;
  int get score => views + reviews.length * 20 + (rating * 10).round();
}

class _CardFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    var d = n.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 16) d = d.substring(0, 16);
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    final s = b.toString();
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class _ExpFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    var d = n.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 4) d = d.substring(0, 4);
    final s = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

// Даяр жарыялардын иконкалары (seed_key -> икон). Жарыялардын өзү эми Supabase'те.
const Map<String, IconData> seedIcons = {
  'p1': Icons.restaurant_rounded,
  'p2': Icons.event_seat_rounded,
  'p3': Icons.auto_awesome_rounded,
  'p4': Icons.speaker_rounded,
  'p5': Icons.emoji_food_beverage_rounded,
  'p6': Icons.holiday_village_rounded,
  'p7': Icons.festival_rounded,
  'p8': Icons.bedtime_rounded,
  'p9': Icons.backpack_rounded,
  'p10': Icons.local_fire_department_rounded,
  'p11': Icons.checkroom_rounded,
  'p12': Icons.dry_cleaning_rounded,
  'p13': Icons.woman_rounded,
  'p14': Icons.diamond_rounded,
  'p15': Icons.man_rounded,
  'p16': Icons.texture_rounded,
  'p17': Icons.grid_on_rounded,
  'p18': Icons.content_cut_rounded,
  'p19': Icons.gesture_rounded,
  'p20': Icons.brush_rounded,
  'p21': Icons.construction_rounded,
  'p22': Icons.stairs_rounded,
  'p23': Icons.hardware_rounded,
  'p24': Icons.cleaning_services_rounded,
  'p25': Icons.grass_rounded,
  'p26': Icons.child_friendly_rounded,
  'p27': Icons.bed_rounded,
  'p28': Icons.airline_seat_recline_normal_rounded,
  'p29': Icons.toys_rounded,
  'p30': Icons.electric_scooter_rounded,
  'p31': Icons.photo_camera_rounded,
  'p32': Icons.laptop_mac_rounded,
  'p33': Icons.movie_rounded,
  'p34': Icons.flight_rounded,
  'p35': Icons.sports_esports_rounded,
  'p36': Icons.pedal_bike_rounded,
  'p37': Icons.sports_soccer_rounded,
  'p38': Icons.sports_tennis_rounded,
  'p39': Icons.downhill_skiing_rounded,
  'p40': Icons.fitness_center_rounded,
  'p41': Icons.auto_stories_rounded,
  'p42': Icons.menu_book_rounded,
  'p43': Icons.tablet_mac_rounded,
  'p44': Icons.music_note_rounded,
  'p45': Icons.translate_rounded,
};

const Map<String, IconData> catIcons = {
  'Баары': Icons.grid_view_rounded,
  'Той буюмдары': Icons.celebration_rounded,
  'Жайлоо жана кемпинг': Icons.holiday_village_rounded,
  'Улуттук кийим': Icons.checkroom_rounded,
  'Кол өнөрчүлүк': Icons.palette_rounded,
  'Үй жана оңдоо': Icons.handyman_rounded,
  'Балдар буюмдары': Icons.child_friendly_rounded,
  'Электроника': Icons.devices_rounded,
  'Спорт': Icons.sports_basketball_rounded,
  'Окуу': Icons.menu_book_rounded,
};
const Map<String, Color> catColors = {
  'Баары': Color(0xFFE8412F),
  'Той буюмдары': Color(0xFFEC4899),
  'Жайлоо жана кемпинг': Color(0xFF22A06B),
  'Улуттук кийим': Color(0xFFF59E0B),
  'Кол өнөрчүлүк': Color(0xFF8B5CF6),
  'Үй жана оңдоо': Color(0xFF3B82F6),
  'Балдар буюмдары': Color(0xFFFF7A59),
  'Электроника': Color(0xFF0EA5E9),
  'Спорт': Color(0xFF12B5A6),
  'Окуу': Color(0xFF6366F1),
};
List<BoxShadow> shadow([double blur = 16]) =>
    C.d ? [] : [BoxShadow(color: const Color(0x1A5A3A1E), blurRadius: blur, offset: const Offset(0, 6))];
String trustLevel(int pts) {
  if (pts < 4) return 'Жаңы кошулган';
  if (pts < 9) return 'Дос';
  if (pts < 16) return 'Ишенимдүү';
  return 'Аксакал';
}

Color trustColor(int pts) {
  if (pts < 4) return C.muted;
  if (pts < 9) return C.teal;
  if (pts < 16) return C.gold;
  return C.red;
}

// ============================================================
// ОРНАМЕНТТЕР
// ============================================================
class OrnamentPainter extends CustomPainter {
  final Color color;
  final double strokeW;
  OrnamentPainter(this.color, {this.strokeW = 1.4});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;
    final h = size.height;
    final step = h * 2.4;
    final cy = h / 2;
    final r = h * .2;
    for (double x = step / 2; x < size.width + step; x += step) {
      final d = Path()
        ..moveTo(x, cy - r)
        ..lineTo(x + r, cy)
        ..lineTo(x, cy + r)
        ..lineTo(x - r, cy)
        ..close();
      canvas.drawPath(d, p);
      for (final s in [1.0, -1.0]) {
        final m = Path()
          ..moveTo(x + s * r, cy)
          ..cubicTo(x + s * h * .55, cy - h * .45, x + s * h * .95, cy - h * .05, x + s * h * .75, cy + h * .2)
          ..cubicTo(x + s * h * .62, cy + h * .35, x + s * h * .45, cy + h * .22, x + s * h * .55, cy + h * .1);
        canvas.drawPath(m, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant OrnamentPainter old) => old.color != color;
}

class OrnamentFieldPainter extends CustomPainter {
  final Color color;
  OrnamentFieldPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    const rh = 26.0;
    for (double y = 0; y < size.height; y += rh) {
      canvas.save();
      canvas.translate(0, y);
      OrnamentPainter(color, strokeW: 1.2).paint(canvas, Size(size.width, rh));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant OrnamentFieldPainter old) => old.color != color;
}

class OrnamentStrip extends StatelessWidget {
  final double height;
  final double alpha;
  const OrnamentStrip({super.key, this.height = 16, this.alpha = .6});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: OrnamentPainter(C.gold.withValues(alpha: alpha))),
  );
}

class TundukPainter extends CustomPainter {
  final Color color;
  TundukPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 1.5;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, r * .07)
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, p);
    canvas.drawCircle(c, r * .8, p);
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      final v = Offset(math.cos(a), math.sin(a)) * r * .8;
      canvas.drawLine(c + v, c - v, p);
    }
    p.strokeWidth = math.max(1, r * .04);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final v = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + v * r * .8, c + v * r, p);
    }
  }

  @override
  bool shouldRepaint(covariant TundukPainter old) => old.color != color;
}

class BirgeLogo extends StatelessWidget {
  final double size;
  const BirgeLogo({super.key, this.size = 46});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: C.red,
      borderRadius: BorderRadius.circular(size * .32),
      boxShadow: [BoxShadow(color: C.red.withValues(alpha: .35), blurRadius: 12, offset: const Offset(0, 4))],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: EdgeInsets.all(size * .1),
          child: CustomPaint(size: Size.square(size * .8), painter: TundukPainter(C.gold)),
        ),
        Icon(Icons.handshake_rounded, color: Colors.white, size: size * .32),
      ],
    ),
  );
}

class MountainPainter extends CustomPainter {
  final double t;
  final bool hero;
  MountainPainter(this.t, {this.hero = false});
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cols = C.d
        ? [const Color(0xFF2A211D), const Color(0xFF3B2D26), const Color(0xFF52392D)]
        : hero
        ? [const Color(0x33FFFFFF), const Color(0x66FFFFFF), const Color(0xB3FFFFFF)]
        : [const Color(0xFFFFE3D6), const Color(0xFFFFCDB8), const Color(0xFFFFB59A)];
    final layers = [
      [0.55, 0.55, 0.012, 1.0],
      [0.72, 0.42, 0.018, 2.0],
      [0.88, 0.3, 0.026, 3.0],
    ];
    for (var i = 0; i < 3; i++) {
      final base = h * layers[i][0];
      final amp = h * layers[i][1] * .6;
      final f = layers[i][2];
      final phase = t * 2 * math.pi * layers[i][3] + i * 1.7;
      final path = Path()..moveTo(0, h);
      for (double x = 0; x <= w; x += 4) {
        final y = base - amp * (1 - math.sin(x * f + phase).abs()) - amp * .25 * math.sin(x * f * 2.3 + phase * .5);
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = cols[i]);
    }
  }

  @override
  bool shouldRepaint(covariant MountainPainter old) => true;
}

// ============================================================
// КИЧИ ВИДЖЕТТЕР
// ============================================================
class Shimmer extends StatefulWidget {
  const Shimmer({super.key});
  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (_, __) => Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.6 + 3 * c.value, 0),
          end: Alignment(-0.6 + 3 * c.value, 0),
          colors: [C.card, C.border, C.card],
        ),
      ),
    ),
  );
}

class HeartButton extends StatefulWidget {
  final bool active;
  final VoidCallback onTap;
  final double size;
  const HeartButton({super.key, required this.active, required this.onTap, this.size = 19});
  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {
      if (!widget.active) c.forward(from: 0);
      widget.onTap();
    },
    child: AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final v = c.value;
        final scale = 1 + .5 * math.sin(v * math.pi);
        return SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              CustomPaint(size: const Size(40, 40), painter: _BurstPainter(v)),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: C.d ? Colors.black.withValues(alpha: .55) : Colors.white.withValues(alpha: .95), shape: BoxShape.circle, boxShadow: shadow(6)),
                child: Transform.scale(
                  scale: scale,
                  child: Icon(widget.active ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: widget.active ? C.red : (C.d ? C.gold : C.muted), size: widget.size),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _BurstPainter extends CustomPainter {
  final double v;
  _BurstPainter(this.v);
  @override
  void paint(Canvas canvas, Size size) {
    if (v <= 0 || v >= 1) return;
    final c = size.center(Offset.zero);
    final p = Paint()..color = C.gold.withValues(alpha: 1 - v);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * (10 + 14 * v), 2.4 * (1 - v) + .6, p);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.v != v;
}

Widget pill(String text, Color color, {IconData? icon, Color? textColor}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
  child: Row(mainAxisSize: MainAxisSize.min, children: [
    if (icon != null) ...[Icon(icon, size: 11, color: textColor ?? Colors.white), const SizedBox(width: 3)],
    Text(text, style: body(9.5, color: textColor ?? Colors.white, w: FontWeight.w800)),
  ]),
);

Color conditionColor(String c) {
  switch (c) {
    case 'Жаңы':
    case 'Абдан жакшы':
      return C.teal;
    case 'Жакшы':
      return const Color(0xFFB07A14);
    default:
      return C.red;
  }
}

/// Заманбап «обложка»: категория түсүндөгү градиент + буюмга ылайык икон.
/// Сүрөт жок болгондо же жүктөлбөй калганда көрсөтүлөт.
class ProductCover extends StatelessWidget {
  final Product p;
  const ProductCover(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    final col = catColors[p.category] ?? C.red;
    return LayoutBuilder(builder: (_, cs) {
      final s = math.min(cs.maxWidth.isFinite ? cs.maxWidth : 200, cs.maxHeight.isFinite ? cs.maxHeight : 200);
      final bubble = (s * .5).clamp(30.0, 110.0);
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(col, Colors.white, C.d ? .0 : .28)!, Color.lerp(col, Colors.black, C.d ? .35 : .08)!],
          ),
        ),
        child: Stack(alignment: Alignment.center, children: [
          Positioned.fill(child: Opacity(opacity: .13, child: CustomPaint(painter: OrnamentFieldPainter(Colors.white)))),
          Positioned(right: -s * .12, top: -s * .12, child: Container(width: s * .5, height: s * .5, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), shape: BoxShape.circle))),
          Positioned(left: -s * .1, bottom: -s * .1, child: Container(width: s * .4, height: s * .4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), shape: BoxShape.circle))),
          Container(
            width: bubble,
            height: bubble,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .22),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .55), width: 1.4),
            ),
            child: Icon(p.icon, color: Colors.white, size: bubble * .52),
          ),
        ]),
      );
    });
  }
}

Widget productImage(Product p) {
  if (p.bytes != null) return Image.memory(p.bytes!, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
  final Widget fallback = p.image.isEmpty
      ? ProductCover(p)
      : Image.network(
          p.image,
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => ProductCover(p),
          loadingBuilder: (_, child, progress) => progress == null ? child : const Shimmer(),
        );
  // Алгач телефондогу даяр сүрөт (assets/photos/p1.jpg ...), жок болсо - шилтеме же обложка.
  if (p.assetKey.isEmpty) return fallback;
  return Image.asset(
    'assets/photos/${p.assetKey}.jpg',
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (_, __, ___) => fallback,
  );
}

// ============================================================
// ТИРКЕМЕ
// ============================================================
class BirgeApp extends StatelessWidget {
  const BirgeApp({super.key});
  ThemeData _theme() {
    final base = C.d ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: C.bg,
      colorScheme: (C.d ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(primary: C.red, secondary: C.gold, surface: C.card),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(fontFamilyFallback: const ['Roboto', 'sans-serif']),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: C.dark,
    builder: (_, __) => MaterialApp(
      title: 'БИРГЕ',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      home: const BirgeHome(),
    ),
  );
}

class BirgeHome extends StatefulWidget {
  const BirgeHome({super.key});
  @override
  State<BirgeHome> createState() => _BirgeHomeState();
}

class _BirgeHomeState extends State<BirgeHome> with SingleTickerProviderStateMixin {
  bool onboarding = true;
  int tab = 0;
  int filter = 0; // 0 бардыгы, 1 бекер, 2 бирге алуу, 3 менин шаарым
  String category = 'Баары';
  String search = '';
  Account? me;
  String get userName => me?.name ?? '';
  String get phone => me?.phone ?? '';
  String get userCity => me?.city ?? '';
  Uint8List? get avatarBytes => me?.avatar;
  List<Chat> get chats => me!.chats;
  List<Order> get orders => me!.orders;
  List<Note> get notes => me!.notes;
  bool fav(Product p) => me?.favs.contains(p.id) ?? false;
  bool joinedByMe(Product p) => me?.joined.contains(p.id) ?? false;

  late final AnimationController _bg = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();
  final searchController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final messageController = TextEditingController();
  final List<Product> products = [];
  bool loading = false;
  final categories = ['Баары', 'Той буюмдары', 'Жайлоо жана кемпинг', 'Улуттук кийим', 'Кол өнөрчүлүк', 'Үй жана оңдоо', 'Балдар буюмдары', 'Электроника', 'Спорт', 'Окуу'];
  final conditions = ['Жаңы', 'Абдан жакшы', 'Жакшы', 'Канааттандырарлык', 'Оңдоону талап кылат'];

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    C.dark.addListener(_rebuild);
    C.ru.addListener(_rebuild);
    _restoreSession();
  }

  @override
  void dispose() {
    C.dark.removeListener(_rebuild);
    C.ru.removeListener(_rebuild);
    _bg.dispose();
    searchController.dispose();
    nameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    messageController.dispose();
    super.dispose();
  }

  // ---------- маалымат ----------
  List<Product> get visible {
    final q = search.trim().toLowerCase();
    return products.where((p) {
      final catOk = category == 'Баары' || p.category == category;
      final sOk = q.isEmpty || p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q) || p.city.toLowerCase().contains(q);
      final fOk = filter == 0 ||
          (filter == 1 && p.free) ||
          (filter == 2 && p.ashar) ||
          (filter == 3 && p.city.toLowerCase() == userCity.toLowerCase());
      return catOk && sOk && fOk;
    }).toList();
  }

  List<Product> get myProducts => products.where((p) => p.mine).toList();
  int get freeGiven => myProducts.where((p) => p.free).length;
  int get myPts => me == null ? 0 : 1 + myProducts.length * 3 + freeGiven * 4 + orders.length * 2;
  int get unread => me == null ? 0 : notes.where((n) => !n.read).length;

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 5) return 'Кутман түн';
    if (h < 12) return 'Кутман таң';
    if (h < 18) return 'Кутман күн';
    return 'Кутман кеч';
  }

  void toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text, style: body(13, color: Colors.white, w: FontWeight.w700)), backgroundColor: C.red, behavior: SnackBarBehavior.floating),
    );
  }

  void toggleFavorite(Product p) {
    final on = !me!.favs.contains(p.id);
    setState(() => on ? me!.favs.add(p.id) : me!.favs.remove(p.id));
    Db.setFav(p.id, on).catchError((e) {
      if (!mounted) return;
      setState(() => on ? me!.favs.remove(p.id) : me!.favs.add(p.id));
      toast(_errText(e));
    });
  }

  Future<Uint8List?> pickImage() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);
      if (file == null) return null;
      return await file.readAsBytes();
    } catch (e) {
      toast('Галерея ачылган жок / Не удалось открыть галерею');
      return null;
    }
  }

  // ---------- стиль жардамчылары ----------
  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: t(label),
    labelStyle: body(13, color: C.muted),
    prefixIcon: Icon(icon, color: C.accent),
    filled: true,
    fillColor: C.bg,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  );

  Widget _field(TextEditingController c, String label, IconData icon, {int maxLines = 1, bool enabled = true, TextInputType? kb, List<TextInputFormatter>? fmt}) =>
      TextField(controller: c, maxLines: maxLines, enabled: enabled, keyboardType: kb, inputFormatters: fmt, style: body(14), decoration: _decoration(label, icon));

  Future<void> _sheet(String title, Widget Function(BuildContext ctx, StateSetter setS) builder, {double? height, List<Widget> actions = const []}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ListenableBuilder(
        listenable: Listenable.merge([C.dark, C.ru]),
        builder: (_, __) => StatefulBuilder(
          builder: (ctx, setS) => Container(
            decoration: BoxDecoration(color: C.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
            clipBehavior: Clip.antiAlias,
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SizedBox(
              height: height,
              child: Column(
                mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
                children: [
                  const OrnamentStrip(height: 18, alpha: .55),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 4),
                    child: Row(children: [
                      Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: disp(15))),
                      ...actions,
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: Icon(Icons.close_rounded, color: C.muted)),
                    ]),
                  ),
                  Divider(color: C.border, height: 8),
                  height == null ? Flexible(child: builder(ctx, setS)) : Expanded(child: builder(ctx, setS)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- катталуу / паспорт / карта / төлөм ----------
  String _errText(Object e) => t(Db.errText(e));

  /// «Орнотуу»: браузердин терезесин ачат, болбосо кантип орнотууну түшүндүрөт.
  Future<void> _installApp() async {
    if (await promptInstall()) return;
    if (!mounted) return;
    final ios = isIOS();
    final android = isAndroid();
    _sheet(
      t('Колдонмону орнотуу'),
      (ctx, _) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            t(ios ? 'iPhone: Safari браузеринде «Бөлүшүү» баскычын басып, «Башкы экранга кошуу» тандаңыз.' : 'Браузердин менюсун (⋮) ачып, «Колдонмону орнотуу» же «Башкы экранга кошуу» тандаңыз.'),
            style: body(13.5, height: 1.45),
          ),
          const SizedBox(height: 8),
          Text(t('Орнотулгандан кийин БИРГЕ иконкасы телефонуңуздун экранында пайда болот.'), style: body(12, color: C.muted, height: 1.4, w: FontWeight.w500)),
          if (android) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: () => launchUrl(Uri.parse(apkUrl), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.android_rounded),
                label: Text(t('APK жүктөп алуу'), style: body(14, color: Colors.white, w: FontWeight.w900)),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  /// Колдонмо ачылганда мурунку сессия бар болсо, автоматтык кирет.
  Future<void> _restoreSession() async {
    if (Db.uid == null) return;
    try {
      final r = await Db.myProfile();
      if (r == null || !mounted) return;
      setState(() => onboarding = false);
      await onAuth(Account.fromRow(r));
    } catch (_) {
      // интернет жок же сессия эскирген — кирүү барагы көрсөтүлөт
    }
  }

  Future<void> onAuth(Account a) async {
    setState(() {
      me = a;
      tab = 0;
      filter = 0;
      category = 'Баары';
      search = '';
      searchController.clear();
      loading = true;
    });
    await _reload();
  }

  /// Бардык маалыматты Supabase'ден жаңыртат.
  Future<void> _reload() async {
    if (me == null) return;
    try {
      final prows = await Db.products();
      final st = await Db.myState();
      final cm = await Db.chatsAndMessages();
      if (!mounted || me == null) return;
      final list = prows.map((r) => Product.fromRow(r, Db.uid)).toList();
      final a = me!;
      setState(() {
        products
          ..clear()
          ..addAll(list);
        a.favs
          ..clear()
          ..addAll((st['favs'] as List).map((e) => '${e['product_id']}'));
        a.joined
          ..clear()
          ..addAll((st['joined'] as List).map((e) => '${e['product_id']}'));
        a.orders
          ..clear()
          ..addAll((st['orders'] as List).map((e) => Order.fromRow(e as JsonMap)));
        a.notes
          ..clear()
          ..addAll((st['notes'] as List).map((e) => Note.fromRow(e as JsonMap)));
        _setChats(cm);
      });
    } catch (e) {
      toast(_errText(e));
    }
    if (mounted) setState(() => loading = false);
  }

  void _setChats(JsonMap cm) {
    final byId = {for (final p in products) p.id: p};
    final msgs = (cm['messages'] as List).cast<JsonMap>();
    final out = <Chat>[];
    for (final r in (cm['chats'] as List).cast<JsonMap>()) {
      final p = byId['${r['product_id']}'];
      if (p == null) continue;
      final ch = Chat(p, id: '${r['id']}');
      ch.messages.addAll(msgs.where((m) => '${m['chat_id']}' == ch.id).map(Msg.fromRow));
      out.add(ch);
    }
    me!.chats
      ..clear()
      ..addAll(out);
  }

  Future<void> _loadChats() async {
    if (me == null) return;
    try {
      final cm = await Db.chatsAndMessages();
      if (!mounted) return;
      setState(() => _setChats(cm));
    } catch (_) {}
  }

  void _note(String key, String arg) {
    setState(() => notes.insert(0, Note(key, arg)));
    Db.addNote(key, arg).catchError((_) {});
  }

  Future<void> logout() async {
    try {
      await Db.signOut();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      me = null;
      tab = 0;
      products.clear();
    });
  }

  bool _validPassport(String v) => RegExp(r'^(ID|AN|AC)\d{7}$').hasMatch(v) || RegExp(r'^\d{14}$').hasMatch(v);

  bool _luhn(String n) {
    var sum = 0;
    var alt = false;
    for (var i = n.length - 1; i >= 0; i--) {
      var d = int.parse(n[i]);
      if (alt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      alt = !alt;
    }
    return sum % 10 == 0;
  }

  String _brand(String n) {
    if (n.startsWith('9417')) return 'Элкарт';
    if (n.startsWith('4')) return 'Visa';
    if (n.startsWith('5') || n.startsWith('2')) return 'Mastercard';
    return 'Карта';
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  Future<bool> verifyPassport() async {
    if (me == null) return false;
    if (me!.passportOk) return true;
    final numC = TextEditingController();
    Uint8List? photo;
    var err = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dc) => StatefulBuilder(
        builder: (dc, set) => AlertDialog(
          backgroundColor: C.card,
          title: Text(t('Жеке башты ырастоо'), style: disp(15)),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(t('Буюмду алуу үчүн паспорт же ID-картаңыздын маалыматы керек. Бул сизди да, буюм ээсин да коргойт.'), style: body(12, color: C.muted, height: 1.4, w: FontWeight.w500)),
                const SizedBox(height: 12),
                _field(numC, 'Паспорт / ID номери (мис: ID1234567)', Icons.badge_outlined),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    final b = await pickImage();
                    if (b != null) set(() => photo = b);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.gold.withValues(alpha: .6), width: 1.3)),
                    clipBehavior: Clip.antiAlias,
                    child: photo == null
                        ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.document_scanner_outlined, size: 34, color: C.accent),
                      const SizedBox(height: 6),
                      Text(t('Паспорттун сүрөтүн жүктөө'), style: body(12.5, color: C.accent, w: FontWeight.w800)),
                    ])
                        : Image.memory(photo!, fit: BoxFit.cover, width: double.infinity),
                  ),
                ),
                if (err.isNotEmpty) ...[const SizedBox(height: 8), Text(t(err), style: body(12, color: C.red))],
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dc, false), child: Text(t('Жабуу'), style: body(13, color: C.muted))),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
              onPressed: () {
                final v = numC.text.replaceAll(RegExp(r'\s'), '').toUpperCase();
                if (!_validPassport(v)) {
                  set(() => err = 'Номер туура эмес. Мисал: ID1234567');
                  return;
                }
                if (photo == null) {
                  set(() => err = 'Документтин сүрөтүн жүктөңүз');
                  return;
                }
                setState(() {
                  me!.passportOk = true;
                  me!.passportNo = '${v.substring(0, 2)}•••${v.substring(v.length - 2)}';
                });
                Db.setPassport(me!.passportNo).catchError((e) {
                  toast(_errText(e));
                });
                Navigator.pop(dc, true);
              },
              child: Text(t('Ырастоо'), style: body(13, color: Colors.white, w: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
    numC.dispose();
    return ok == true;
  }

  Future<bool> linkCard() async {
    if (me == null) return false;
    final numC = TextEditingController();
    final expC = TextEditingController();
    final holderC = TextEditingController();
    final cvvC = TextEditingController();
    var err = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dc) => StatefulBuilder(
        builder: (dc, set) => AlertDialog(
          backgroundColor: C.card,
          title: Text(t('Картаны улоо'), style: disp(15)),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: numC, keyboardType: TextInputType.number, inputFormatters: [_CardFmt()], style: body(14), decoration: _decoration('Карта номери', Icons.credit_card_rounded)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: expC, keyboardType: TextInputType.number, inputFormatters: [_ExpFmt()], style: body(14), decoration: _decoration('Мөөнөтү (ММ/ЖЖ)', Icons.event_outlined))),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 110,
                    child: TextField(controller: cvvC, obscureText: true, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)], style: body(14), decoration: _decoration('CVV', Icons.lock_outline_rounded)),
                  ),
                ]),
                const SizedBox(height: 10),
                TextField(controller: holderC, textCapitalization: TextCapitalization.characters, style: body(14), decoration: _decoration('Ээсинин аты (картадагыдай)', Icons.person_outline_rounded)),
                if (err.isNotEmpty) ...[const SizedBox(height: 8), Text(t(err), style: body(12, color: C.red))],
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dc, false), child: Text(t('Жабуу'), style: body(13, color: C.muted))),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
              onPressed: () {
                final n = numC.text.replaceAll(' ', '');
                if (n.length != 16 || !_luhn(n)) {
                  set(() => err = 'Карта номери туура эмес');
                  return;
                }
                final m = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch(expC.text);
                if (m == null || DateTime(2000 + int.parse(m.group(2)!), int.parse(m.group(1)!) + 1).isBefore(DateTime.now())) {
                  set(() => err = 'Карта мөөнөтү туура эмес');
                  return;
                }
                if (cvvC.text.length != 3) {
                  set(() => err = 'CVV туура эмес');
                  return;
                }
                if (holderC.text.trim().length < 3) {
                  set(() => err = 'Ээсинин атын жазыңыз');
                  return;
                }
                setState(() {
                  if (!me!.cards.any((c) => c.last4 == n.substring(12) && c.brand == _brand(n))) {
                    me!.cards.add(PayCard(_brand(n), n.substring(12), holderC.text.trim().toUpperCase(), expC.text));
                  }
                });
                Navigator.pop(dc, true); // CVV жана толук номер сакталбайт
              },
              child: Text(t('Картаны сактоо'), style: body(13, color: Colors.white, w: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
    numC.dispose();
    expC.dispose();
    holderC.dispose();
    cvvC.dispose();
    return ok == true;
  }

  Future<void> startCheckout(Product p, {bool share = false}) async {
    if (p.mine) {
      toast(t('Өз буюмуңузду ала албайсыз'));
      return;
    }
    if (share && (joinedByMe(p) || p.joined >= p.need)) return;
    if (!await verifyPassport()) return;
    if (!mounted) return;
    if (p.free) {
      await _confirmFree(p);
    } else {
      await _paymentSheet(p, share);
    }
  }

  Future<void> _confirmFree(Product p) => showDialog<void>(
    context: context,
    builder: (dc) => AlertDialog(
      backgroundColor: C.card,
      title: Text(t('Бекер алуу'), style: disp(15)),
      content: Text('${p.title}\n${t('Буюм алынчу жер')}: ${p.place}', style: body(13, height: 1.4)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dc), child: Text(t('Жабуу'), style: body(13, color: C.muted))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
          onPressed: () {
            Navigator.pop(dc);
            _completeOrder(p, 'free', 0, 1, false);
          },
          child: Text(t('Ырастоо'), style: body(13, color: Colors.white, w: FontWeight.w800)),
        ),
      ],
    ),
  );

  Future<void> _paymentSheet(Product p, bool share) {
    var days = 1;
    var method = 'card';
    PayCard? sel = me!.cards.isNotEmpty ? me!.cards.first : null;
    final unit = share ? p.share : p.price;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final total = unit * (share ? 1 : days);
          Widget methodTile(String id, IconData icon, String title) {
            final a = method == id;
            return Expanded(
              child: GestureDetector(
                onTap: () => set(() => method = id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: a ? C.red : C.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: a ? C.red : C.border)),
                  child: Column(children: [
                    Icon(icon, color: a ? Colors.white : C.accent, size: 24),
                    const SizedBox(height: 4),
                    Text(t(title), style: body(12, color: a ? Colors.white : C.text, w: FontWeight.w800)),
                  ]),
                ),
              ),
            );
          }

          final canPay = !(method == 'card' && sel == null);
          final label = method == 'qr' ? t('Төлөдүм') : method == 'cash' ? t('Накталай төлөйм') : '${t('Төлөө')} · ${money(total)} ${t('сом')}';
          return Container(
            decoration: BoxDecoration(color: C.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
            clipBehavior: Clip.antiAlias,
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const OrnamentStrip(height: 18, alpha: .55),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('Төлөм'), style: disp(16)),
                      const SizedBox(height: 10),
                      Row(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 48, height: 48, child: productImage(p))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(14, w: FontWeight.w800))),
                      ]),
                      const SizedBox(height: 12),
                      if (share)
                        Text('${t('Бир кишиге')}: ${money(p.share)} ${t('сом')}', style: body(13, color: C.teal, w: FontWeight.w800))
                      else
                        Row(children: [
                          Text(t('Күн саны'), style: body(13, color: C.muted)),
                          const Spacer(),
                          IconButton(onPressed: days > 1 ? () => set(() => days--) : null, icon: const Icon(Icons.remove_circle_outline_rounded)),
                          Text('$days', style: disp(15)),
                          IconButton(onPressed: days < 30 ? () => set(() => days++) : null, icon: const Icon(Icons.add_circle_outline_rounded)),
                        ]),
                      Row(children: [
                        Text(t('Жалпы'), style: body(13, color: C.muted)),
                        const Spacer(),
                        Text('${money(total)} ${t('сом')}', style: disp(17, color: C.accent)),
                      ]),
                      const SizedBox(height: 14),
                      Row(children: [
                        methodTile('card', Icons.credit_card_rounded, 'Карта'),
                        methodTile('qr', Icons.qr_code_2_rounded, 'QR-код'),
                        methodTile('cash', Icons.payments_rounded, 'Накталай'),
                      ]),
                      const SizedBox(height: 14),
                      if (method == 'card') ...[
                        if (me!.cards.isEmpty)
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.gold), padding: const EdgeInsets.symmetric(vertical: 13)),
                              onPressed: () async {
                                if (await linkCard()) set(() => sel = me!.cards.last);
                              },
                              icon: const Icon(Icons.add_card_rounded),
                              label: Text(t('Картаны улоо'), style: body(13.5, color: C.accent, w: FontWeight.w800)),
                            ),
                          )
                        else ...[
                          for (final c in me!.cards)
                            GestureDetector(
                              onTap: () => set(() => sel = c),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: identical(sel, c) ? C.red : C.border, width: identical(sel, c) ? 1.6 : 1)),
                                child: Row(children: [
                                  Icon(identical(sel, c) ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: identical(sel, c) ? C.red : C.muted, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text('${c.brand} •••• ${c.last4}', style: body(13.5, w: FontWeight.w800))),
                                  Text(c.exp, style: body(11.5, color: C.muted)),
                                ]),
                              ),
                            ),
                          TextButton.icon(
                            onPressed: () async {
                              if (await linkCard()) set(() => sel = me!.cards.last);
                            },
                            icon: Icon(Icons.add_rounded, color: C.accent, size: 18),
                            label: Text(t('Башка карта улоо'), style: body(12.5, color: C.accent, w: FontWeight.w800)),
                          ),
                        ],
                      ],
                      if (method == 'qr')
                        Center(
                          child: Column(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.gold)),
                              child: QrImageView(data: 'birge://pay?item=${p.id}&sum=$total&user=${me!.phone}', size: 170, backgroundColor: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(t('Банк колдонмоңуз менен QR-кодду сканерлеңиз'), textAlign: TextAlign.center, style: body(12, color: C.muted)),
                          ]),
                        ),
                      if (method == 'cash')
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: C.gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(14), border: Border.all(color: C.gold.withValues(alpha: .7))),
                          child: Row(children: [
                            const Icon(Icons.payments_rounded, color: C.gold),
                            const SizedBox(width: 10),
                            Expanded(child: Text(t('Буюмду алганда ээсине накталай төлөйсүз.'), style: body(12.5, height: 1.35))),
                          ]),
                        ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          onPressed: !canPay
                              ? null
                              : () {
                            Navigator.pop(ctx);
                            _completeOrder(p, method, total, days, share);
                          },
                          child: Text(label, style: body(15, color: Colors.white, w: FontWeight.w900)),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _completeOrder(Product p, String method, int total, int days, bool share) async {
    try {
      if (share) await Db.joinGroup(p.id);
      // Сумманы сервер өзү эсептейт (total жөн гана көрсөтүү үчүн)
      final row = await Db.addOrder(p.id, method, days, share);
      if (!mounted) return;
      setState(() {
        orders.insert(0, Order.fromRow(row));
        if (share) {
          me!.joined.add(p.id);
          p.joined++;
        }
      });
      _note('Буйрутма кабыл алынды', p.name);
    } catch (e) {
      toast(_errText(e));
      return;
    }
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dc) => AlertDialog(
        backgroundColor: C.card,
        title: Row(children: [
          const Icon(Icons.check_circle_rounded, color: C.teal),
          const SizedBox(width: 8),
          Expanded(child: Text(t('Буйрутма кабыл алынды'), style: disp(15))),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.title, style: body(14, w: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${t('Буюм алынчу жер')}:', style: body(11.5, color: C.muted)),
          Text(p.place, style: body(13)),
          const SizedBox(height: 8),
          Text(t('Ээси менен чатта убакытты макулдашыңыз.'), style: body(12, color: C.muted, w: FontWeight.w500)),
        ]),
        actions: [
          TextButton(onPressed: () => openMap(p), child: Text(t('Картадан көрүү'), style: body(13, color: C.accent, w: FontWeight.w800))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(dc),
            child: Text(t('Жабуу'), style: body(13, color: Colors.white, w: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Future<void> openMap(Product p) async {
    final q = Uri.encodeComponent('${p.city} ${kgPart(p.address)}');
    try {
      final ok = await launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=$q'), mode: LaunchMode.externalApplication);
      if (!ok) toast('${t('Дарек')}: ${p.place}');
    } catch (e) {
      toast('${t('Дарек')}: ${p.place}');
    }
  }

  String _methodLabel(String m) => m == 'card' ? t('Карта менен') : m == 'qr' ? t('QR менен') : m == 'cash' ? t('Накталай (жеткирүүдө)') : t('Бекер');

  void _openOrders() {
    _sheet(t('Менин буйрутмаларым'), height: 480, (ctx, _) {
      if (orders.isEmpty) return Center(child: Text(t('Азырынча буйрутма жок'), style: body(13, color: C.muted)));
      return ListView(
        padding: const EdgeInsets.all(14),
        children: orders
            .map((o) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border)),
          child: Row(children: [
            Icon(o.share ? Icons.groups_rounded : Icons.shopping_bag_outlined, color: C.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(bi(o.product), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13.5, w: FontWeight.w800)),
                Text('${_methodLabel(o.method)} · ${_fmtDate(o.date)}', style: body(11.5, color: C.muted)),
              ]),
            ),
            Text(o.method == 'free' ? t('Бекер') : '${money(o.total)} ${t('сом')}', style: body(13, color: C.accent, w: FontWeight.w900)),
          ]),
        ))
            .toList(),
      );
    });
  }

  void _openCards() {
    _sheet(t('Төлөм картасы'), height: 420, (ctx, setS) {
      return ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (me!.cards.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(t('Азырынча карта жок'), style: body(13, color: C.muted)))),
          for (final c in me!.cards)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border)),
              child: Row(children: [
                Icon(Icons.credit_card_rounded, color: C.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${c.brand} •••• ${c.last4}', style: body(14, w: FontWeight.w800)),
                    Text('${c.holder} · ${c.exp}', style: body(11.5, color: C.muted)),
                  ]),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: C.red),
                  onPressed: () {
                    setState(() => me!.cards.remove(c));
                    setS(() {});
                  },
                ),
              ]),
            ),
          const SizedBox(height: 6),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () async {
              await linkCard();
              setS(() {});
            },
            icon: const Icon(Icons.add_card_rounded),
            label: Text(t('Картаны улоо'), style: body(14, color: Colors.white, w: FontWeight.w800)),
          ),
        ],
      );
    });
  }

  Future<void> _openPassport() async {
    if (me!.passportOk) {
      toast('${t('Паспорт текшерүү')}: ${t('Ырасталды')} (${me!.passportNo})');
      return;
    }
    await verifyPassport();
  }

  // ---------- өчүрүү ----------
  Future<bool> _confirmDelete(Product p) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (dc) => AlertDialog(
        backgroundColor: C.card,
        title: Text(t('Жарыяны өчүрөсүзбү?'), style: disp(14)),
        content: Text(p.title, style: body(13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dc, false), child: Text(t('Жабуу'), style: body(13, color: C.muted))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(dc, true),
            child: Text(t('Өчүрүү'), style: body(13, color: Colors.white, w: FontWeight.w800)),
          ),
        ],
      ),
    );
    return r == true;
  }

  Future<bool> _removeProduct(Product p) async {
    try {
      await Db.deleteProduct(p.id);
    } catch (e) {
      toast(_errText(e));
      return false;
    }
    if (!mounted) return false;
    setState(() {
      products.remove(p);
      me?.favs.remove(p.id);
      me?.joined.remove(p.id);
      me?.chats.removeWhere((c) => c.product.id == p.id);
    });
    return true;
  }

  // ---------- жарыя кошуу ----------
  void addListing([Product? edit]) {
    final isEdit = edit != null;
    final name = TextEditingController();
    final price = TextEditingController();
    final city = TextEditingController(text: userCity);
    final address = TextEditingController();
    final description = TextEditingController();
    var selectedCategory = 'Электроника';
    var condition = 'Жакшы';
    var free = false;
    var ashar = false;
    var group = 4.0;
    Uint8List? photo;
    var busy = false;
    if (edit != null) {
      name.text = edit.name;
      price.text = edit.free ? '' : '${edit.price}';
      city.text = edit.city;
      address.text = edit.address;
      description.text = edit.description;
      if (categories.contains(edit.category)) selectedCategory = edit.category;
      if (conditions.contains(edit.condition)) condition = edit.condition;
      free = edit.free;
      ashar = edit.ashar;
      group = edit.need.clamp(2, 10).toDouble();
    }
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, dialogSet) => AlertDialog(
          backgroundColor: C.card,
          title: Text(t(isEdit ? 'Жарыяны оңдоо' : 'Жаңы жарыя'), style: disp(16)),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      final bytes = await pickImage();
                      if (bytes != null) dialogSet(() => photo = bytes);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.gold.withValues(alpha: .6), width: 1.5)),
                      clipBehavior: Clip.antiAlias,
                      child: (photo == null && !(edit != null && (edit.image.isNotEmpty || edit.bytes != null)))
                          ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_photo_alternate_rounded, size: 44, color: C.accent),
                        const SizedBox(height: 8),
                        Text(t('Сүрөт тандоо'), style: body(14, color: C.accent, w: FontWeight.w800)),
                        Text(t('Галереядан буюмдун сүрөтүн жүктө'), style: body(11.5, color: C.muted)),
                      ])
                          : (photo != null ? Image.memory(photo!, fit: BoxFit.cover, width: double.infinity) : productImage(edit!)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _field(name, 'Буюмдун аталышы', Icons.inventory_2_outlined),
                  const SizedBox(height: 10),
                  _field(price, 'Баасы (сом / күн)', Icons.payments_outlined, enabled: !free, kb: TextInputType.number, fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)]),
                  const SizedBox(height: 10),
                  _field(city, 'Шаар', Icons.location_on_outlined),
                  const SizedBox(height: 10),
                  _field(address, 'Дареги (көчө, үй)', Icons.home_outlined),
                  const SizedBox(height: 10),
                  _field(description, 'Кыскача сүрөттөмө', Icons.notes_rounded, maxLines: 2),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    dropdownColor: C.card,
                    decoration: _decoration('Категория', Icons.category_outlined),
                    items: categories.where((e) => e != 'Баары').map((e) => DropdownMenuItem(value: e, child: Text(t(e), style: body(13)))).toList(),
                    onChanged: (v) {
                      if (v != null) dialogSet(() => selectedCategory = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: condition,
                    isExpanded: true,
                    dropdownColor: C.card,
                    decoration: _decoration('Буюмдун абалы', Icons.verified_outlined),
                    items: conditions.map((e) => DropdownMenuItem(value: e, child: Text(t(e), style: body(13)))).toList(),
                    onChanged: (v) {
                      if (v != null) dialogSet(() => condition = v);
                    },
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: C.gold,
                    title: Text(t('Бекер берем (Берекет)'), style: body(13, w: FontWeight.w700)),
                    secondary: const Icon(Icons.star_rounded, color: C.gold),
                    value: free,
                    onChanged: (v) => dialogSet(() {
                      free = v;
                      if (v) {
                        ashar = false;
                        price.clear();
                      }
                    }),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: C.gold,
                    title: Text(t('Бир нече киши бөлүшүп ижарага алсын'), style: body(13, w: FontWeight.w700)),
                    secondary: Icon(Icons.groups_rounded, color: C.teal),
                    value: ashar,
                    onChanged: free ? null : (v) => dialogSet(() => ashar = v),
                  ),
                  if (ashar)
                    Row(children: [
                      Text('${t('Топтогу киши саны')}: ${group.round()}', style: body(12.5, color: C.muted)),
                      Expanded(
                        child: Slider(
                          value: group,
                          min: 2,
                          max: 10,
                          divisions: 8,
                          activeColor: C.teal,
                          onChanged: (v) => dialogSet(() => group = v),
                        ),
                      ),
                    ]),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(t('Жабуу'), style: body(13, color: C.muted))),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
              onPressed: busy
                  ? null
                  : () async {
                      final newName = cap(clean(name.text), 200);
                      final priceVal = int.tryParse(price.text.trim()) ?? 0;
                      if (newName.length < 3) {
                        toast(t('Аталышы өтө кыска'));
                        return;
                      }
                      if (!free && priceVal <= 0) {
                        toast(t('Баасын сан менен жазыңыз'));
                        return;
                      }
                      final cityText = cap(clean(city.text), 80);
                      final descText = cap(clean(description.text), 2000);
                      dialogSet(() => busy = true);
                      try {
                        final url = photo == null ? null : await Db.uploadImage('product-images', photo!);
                        final data = <String, dynamic>{
                          'name': newName,
                          'price': free ? 0 : priceVal,
                          'city': cityText.isEmpty ? 'Кыргызстан' : cityText,
                          'address': cap(clean(address.text), 200),
                          'category': selectedCategory,
                          'condition': condition,
                          'description': descText.isEmpty ? 'Колдонуучу кошкон жарыя.|Объявление пользователя.' : descText,
                          'image_url': url,
                          'need': ashar ? group.round() : 0,
                        };
                        if (edit != null) {
                          if (url == null) data.remove('image_url');
                          await Db.updateProduct(edit.id, data);
                          if (!mounted) return;
                          setState(() {
                            edit.name = newName;
                            edit.price = free ? 0 : priceVal;
                            edit.city = data['city'] as String;
                            edit.address = data['address'] as String;
                            edit.category = selectedCategory;
                            edit.condition = condition;
                            edit.description = data['description'] as String;
                            edit.free = free;
                            edit.ashar = ashar;
                            edit.need = ashar ? group.round() : 0;
                            if (url != null) {
                              edit.image = url;
                              edit.bytes = photo;
                            }
                          });
                          if (dialogContext.mounted) Navigator.pop(dialogContext);
                          toast(t('Жарыя жаңыртылды'));
                          return;
                        }
                        final row = await Db.addProduct(data);
                        final np = Product.fromRow(row, Db.uid)..bytes = photo;
                        if (!mounted) return;
                        setState(() {
                          products.insert(0, np);
                          tab = 0;
                          category = 'Баары';
                          filter = 0;
                          search = '';
                          searchController.clear();
                        });
                        _note('Сиз жаңы жарыя коштуңуз', newName);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        toast(t('Жарыя ийгиликтүү кошулду!'));
                      } catch (e) {
                        if (dialogContext.mounted) dialogSet(() => busy = false);
                        toast(_errText(e));
                      }
                    },
              child: Text(t(isEdit ? 'Сактоо' : 'Жарыялоо'), style: body(13, color: Colors.white, w: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- негизги ----------
  @override
  Widget build(BuildContext context) {
    if (onboarding) return OnboardingPage(onDone: () => setState(() => onboarding = false));
    if (me == null) return AuthPage(onAuth: onAuth);
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            Expanded(
              child: loading
                  ? Center(child: CircularProgressIndicator(color: C.red))
                  : RefreshIndicator(color: C.red, onRefresh: _reload, child: [_homePage, _savedPage, _chatPage, _profilePage][tab]()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _bottomBar() => Container(
    decoration: BoxDecoration(color: C.card, boxShadow: C.d ? [] : [const BoxShadow(color: Color(0x1A5A3A1E), blurRadius: 20, offset: Offset(0, -4))], border: C.d ? Border(top: BorderSide(color: C.border)) : null),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 66,
        child: Row(children: [
          _navItem(0, Icons.home_outlined, Icons.home_rounded, 'Башкы'),
          _navItem(1, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Сакталган'),
          Expanded(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -8),
                child: GestureDetector(
                  onTap: addListing,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: C.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: C.gold, width: 2.2),
                      boxShadow: [BoxShadow(color: C.red.withValues(alpha: .4), blurRadius: 14, offset: const Offset(0, 5))],
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
                  ),
                ),
              ),
            ),
          ),
          _navItem(2, Icons.chat_bubble_outline_rounded, Icons.chat_rounded, 'Чат'),
          _navItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Профиль'),
        ]),
      ),
    ),
  );

  Widget _navItem(int i, IconData icon, IconData activeIcon, String label) {
    final a = tab == i;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => tab = i);
          if (i == 2) _loadChats();
        },
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(a ? activeIcon : icon, color: a ? C.accent : C.muted, size: 24),
          const SizedBox(height: 3),
          Text(t(label), style: body(10, color: a ? C.accent : C.muted, w: a ? FontWeight.w800 : FontWeight.w600)),
          const SizedBox(height: 3),
          AnimatedContainer(duration: const Duration(milliseconds: 200), width: a ? 16 : 0, height: 3, decoration: BoxDecoration(color: C.red, borderRadius: BorderRadius.circular(3))),
        ]),
      ),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 12, 6),
    child: Row(children: [
      const BirgeLogo(size: 44),
      const SizedBox(width: 11),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('БИРГЕ', style: disp(19, w: FontWeight.w900)),
          Text(t('Бөлүш. Колдон. Жардамдаш.'), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10, color: C.muted)),
        ]),
      ),
      GestureDetector(
        onTap: () => C.ru.value = !C.ru.value,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.border)),
          child: Text(C.ru.value ? 'РУС' : 'КЫР', style: body(11, color: C.accent, w: FontWeight.w900)),
        ),
      ),
      if (installSupported())
        IconButton(tooltip: t('Орнотуу'), onPressed: _installApp, icon: Icon(Icons.download_rounded, color: C.accent)),
      IconButton(
        onPressed: () => C.dark.value = !C.dark.value,
        icon: Icon(C.d ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: C.text),
      ),
      IconButton(
        onPressed: _openNotifications,
        icon: Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          backgroundColor: C.red,
          child: Icon(Icons.notifications_none_rounded, color: C.text),
        ),
      ),
    ]),
  );

  // ---------- башкы бет ----------
  Widget _hero() => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: Container(
      height: 218,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: C.d ? [const Color(0xFF3A1E19), const Color(0xFF1F1A17)] : [const Color(0xFFFF8A5B), const Color(0xFFE8412F)],
        ),
        boxShadow: C.d ? [] : [const BoxShadow(color: Color(0x40E8412F), blurRadius: 22, offset: Offset(0, 10))],
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(children: [
        Positioned.fill(
          child: Opacity(opacity: .12, child: CustomPaint(painter: OrnamentFieldPainter(C.d ? C.gold : Colors.white))),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 130,
          child: AnimatedBuilder(animation: _bg, builder: (_, __) => CustomPaint(painter: MountainPainter(_bg.value, hero: true))),
        ),
        Positioned(
          right: 16,
          top: 16,
          child: SizedBox(width: 62, height: 62, child: CustomPaint(painter: TundukPainter(C.d ? C.gold.withValues(alpha: .9) : Colors.white.withValues(alpha: .9)))),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t(greeting)},\n${userName.split(' ').first}!', style: disp(21, height: 1.2, color: C.d ? C.text : Colors.white)),
            const SizedBox(height: 8),
            Text(t('Бирге — бардыгы жакын'), style: body(13, color: C.d ? C.accent : const Color(0xFFFFF0B8), w: FontWeight.w800)),
            const Spacer(),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: C.d ? C.red : Colors.white, foregroundColor: C.d ? Colors.white : C.red, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13)),
              onPressed: addListing,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(t('Өз жарыяңды кош'), style: body(13, color: C.d ? Colors.white : C.red, w: FontWeight.w900)),
            ),
          ]),
        ),
      ]),
    ),
  );

  Widget _hRow(List<Product> list) => SizedBox(
    height: 240,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: list.map((p) => Container(width: 160, margin: const EdgeInsets.only(right: 12, bottom: 6), child: _productCard(p))).toList(),
    ),
  );

  Widget _homePage() {
    final list = visible;
    final ashars = products.where((p) => p.ashar).toList();
    final browsing = filter == 0 && search.isEmpty && category == 'Баары';
    final hot = ([...products]..sort((a, b) => b.score.compareTo(a.score))).take(8).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      children: [
        _hero(),
        const SizedBox(height: 16),
        TextField(
          controller: searchController,
          onChanged: (v) => setState(() => search = v),
          style: body(14),
          decoration: InputDecoration(
            hintText: t('Эмне издеп жатасың?'),
            hintStyle: body(14, color: C.muted),
            prefixIcon: Icon(Icons.search_rounded, color: C.accent),
            suffixIcon: search.isEmpty
                ? null
                : IconButton(
              onPressed: () {
                searchController.clear();
                setState(() => search = '');
              },
              icon: Icon(Icons.close, color: C.muted),
            ),
            filled: true,
            fillColor: C.card,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: C.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: C.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: C.gold)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            _filterChip(0, 'Бардыгы', Icons.apps_rounded),
            _filterChip(1, 'Бекер', Icons.star_rounded),
            _filterChip(2, 'Бирге алуу', Icons.groups_rounded),
            _filterChip(3, 'Менин шаарым', Icons.location_on_rounded),
          ]),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Категориялар', ''),
        const SizedBox(height: 12),
        SizedBox(height: 114, child: ListView(scrollDirection: Axis.horizontal, children: categories.map(_categoryItem).toList())),
        if (browsing) ...[
          const SizedBox(height: 18),
          _sectionTitle('Актуалдуу', ''),
          const SizedBox(height: 12),
          _hRow(hot),
          if (ashars.isNotEmpty) ...[
            const SizedBox(height: 18),
            _sectionTitle('Бирге ижарага алуу', ''),
            const SizedBox(height: 4),
            Text(t('Буюмду бир нече киши бөлүшүп ижарага алат — ар бирине арзан'), style: body(11.5, color: C.muted)),
            const SizedBox(height: 12),
            SizedBox(height: 132, child: ListView(scrollDirection: Axis.horizontal, children: ashars.map(_asharCard).toList())),
          ],
          for (final c in categories.where((e) => e != 'Баары')) ...[
            const SizedBox(height: 14),
            const OrnamentStrip(height: 14, alpha: .45),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: (catColors[c] ?? C.red).withValues(alpha: .15), shape: BoxShape.circle),
                child: Icon(catIcons[c], color: catColors[c] ?? C.red, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(t(c), maxLines: 1, overflow: TextOverflow.ellipsis, style: disp(14))),
              GestureDetector(
                onTap: () => setState(() => category = c),
                child: Text(t('Баарын көрүү'), style: body(12, color: C.accent, w: FontWeight.w800)),
              ),
            ]),
            const SizedBox(height: 10),
            _hRow(products.where((p) => p.category == c).take(8).toList()),
          ],
        ] else ...[
          const SizedBox(height: 22),
          const OrnamentStrip(height: 16, alpha: .5),
          const SizedBox(height: 16),
          _sectionTitle('Сага сунуштайбыз', '${list.length} ${t('буюм')}'),
          const SizedBox(height: 12),
          _productGrid(list),
        ],
      ],
    );
  }

  Widget _filterChip(int i, String label, IconData icon) {
    final a = filter == i;
    return GestureDetector(
      onTap: () => setState(() => filter = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(color: a ? C.red : C.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: a ? C.red : C.border)),
        child: Row(children: [
          Icon(icon, size: 15, color: a ? Colors.white : C.accent),
          const SizedBox(width: 6),
          Text(t(label), style: body(12, color: a ? Colors.white : C.text, w: FontWeight.w800)),
        ]),
      ),
    );
  }

  Widget _categoryItem(String label) {
    final active = category == label;
    final col = catColors[label] ?? C.red;
    return GestureDetector(
      onTap: () => setState(() => category = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 92,
        margin: const EdgeInsets.only(right: 10, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: active ? col : C.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: active ? [BoxShadow(color: col.withValues(alpha: .4), blurRadius: 14, offset: const Offset(0, 6))] : shadow(10),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: active ? Colors.white.withValues(alpha: .25) : col.withValues(alpha: .14), shape: BoxShape.circle),
            child: Icon(catIcons[label], color: active ? Colors.white : col, size: 23),
          ),
          const SizedBox(height: 7),
          Text(t(label), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: body(10, height: 1.15, color: active ? Colors.white : C.text, w: active ? FontWeight.w900 : FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _asharCard(Product p) => GestureDetector(
    onTap: () => _openDetails(p),
    child: Container(
      width: 250,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: C.gold.withValues(alpha: .7)), boxShadow: shadow()),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: C.teal.withValues(alpha: .18), shape: BoxShape.circle),
            child: Icon(p.icon, color: C.teal, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: body(13, w: FontWeight.w800))),
        ]),
        const Spacer(),
        Row(children: [
          Icon(Icons.groups_rounded, size: 15, color: C.accent),
          const SizedBox(width: 5),
          Text('${p.joined}/${p.need} ${t('киши')}', style: body(11.5, color: C.accent, w: FontWeight.w800)),
          const Spacer(),
          Flexible(child: Text('${money(p.share)} ${t('сом')}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11, color: C.muted))),
        ]),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: p.need == 0 ? 0 : (p.joined / p.need).clamp(0.0, 1.0), minHeight: 7, backgroundColor: C.bg, valueColor: const AlwaysStoppedAnimation(C.teal)),
        ),
      ]),
    ),
  );

  Widget _sectionTitle(String title, String trailing) => Row(children: [
    Expanded(child: Text(t(title), style: disp(15))),
    if (trailing.isNotEmpty) Text(trailing, style: body(11.5, color: C.accent, w: FontWeight.w800)),
  ]);

  Widget _empty(IconData icon, String title, String subtitle) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 30),
    child: Column(children: [
      const OrnamentStrip(height: 16, alpha: .4),
      const SizedBox(height: 22),
      Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(color: C.card, shape: BoxShape.circle, border: Border.all(color: C.gold.withValues(alpha: .6))),
        child: Icon(icon, size: 34, color: C.accent),
      ),
      const SizedBox(height: 14),
      Text(t(title), textAlign: TextAlign.center, style: body(15, w: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(t(subtitle), textAlign: TextAlign.center, style: body(12, color: C.muted)),
      const SizedBox(height: 22),
      const OrnamentStrip(height: 16, alpha: .4),
    ]),
  );

  Widget _productGrid(List<Product> list) {
    if (list.isEmpty) return _empty(Icons.search_off_rounded, 'Буюм табылган жок', 'Башка категорияны же сөздү байкап көр');
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 13, childAspectRatio: .66),
      itemBuilder: (context, i) => _productCard(list[i]),
    );
  }

  Widget _productCard(Product p) => GestureDetector(
    onTap: () => _openDetails(p),
    child: Container(
      decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.free ? C.gold : (C.d ? C.border : Colors.transparent), width: p.free ? 1.6 : 1), boxShadow: shadow()),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            productImage(p),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(color: C.card.withValues(alpha: .8), child: const OrnamentStrip(height: 12, alpha: .8)),
            ),
            Positioned(
              left: 8,
              top: 8,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                pill(t(p.condition), conditionColor(p.condition)),
                if (p.free) ...[const SizedBox(height: 4), pill(t('Берекет'), C.gold, icon: Icons.star_rounded, textColor: const Color(0xFF2A1F1A))],
                if (p.ashar) ...[const SizedBox(height: 4), pill(t('Бирге алуу'), C.teal, icon: Icons.groups_rounded)],
              ]),
            ),
            Positioned(right: 4, top: 4, child: HeartButton(active: fav(p), onTap: () => toggleFavorite(p))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13, w: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(p.priceText, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, color: p.free ? C.teal : C.accent, w: FontWeight.w900)),
            const SizedBox(height: 4),
            Row(children: [
              Icon(Icons.location_on_outlined, size: 13, color: C.muted),
              const SizedBox(width: 3),
              Flexible(child: Text(t(p.city), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10.5, color: C.muted))),
              if (p.reviews.isNotEmpty) ...[
                const Spacer(),
                const Icon(Icons.star_rounded, size: 13, color: C.gold),
                const SizedBox(width: 2),
                Text(p.rating.toStringAsFixed(1), style: body(10.5, w: FontWeight.w800)),
              ],
            ]),
          ]),
        ),
      ]),
    ),
  );

  void _openDetails(Product p) {
    Db.view(p.id);
    setState(() => p.views++);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetails(
          product: p,
          userName: userName,
          ownerPts: p.mine ? myPts : p.ownerPts,
          isFav: () => fav(p),
          isJoined: () => joinedByMe(p),
          onFavorite: () => toggleFavorite(p),
          onCheckout: (share) => startCheckout(p, share: share),
          onReview: (r) async {
            final text = cap(r.text, 1000);
            try {
              await Db.addReview(p.id, r.stars, text);
            } catch (e) {
              toast(_errText(e));
              return false;
            }
            if (!mounted) return true;
            setState(() => p.reviews.insert(0, Review(userName, r.stars, text, r.date)));
            toast(t('Пикириңиз кошулду'));
            return true;
          },
          onMap: () => openMap(p),
          onContact: () async {
            Chat chat;
            try {
              final i = chats.indexWhere((c) => c.product.id == p.id);
              if (i < 0) {
                chat = Chat(p, id: await Db.openChat(p.id));
                chats.insert(0, chat);
              } else {
                chat = chats[i];
              }
            } catch (e) {
              toast(_errText(e));
              return;
            }
            if (!mounted) return;
            setState(() => tab = 2);
            Navigator.pop(context);
            WidgetsBinding.instance.addPostFrameCallback((_) => _openChat(chat));
          },
          onDelete: p.mine
              ? () async {
            if (!await _confirmDelete(p)) return;
            if (!mounted) return;
            if (!await _removeProduct(p)) return;
            if (!mounted) return;
            Navigator.pop(context);
            toast(t('Жарыя өчүрүлдү'));
          }
              : null,
        ),
      ),
    );
  }

  // ---------- сакталган ----------
  Widget _savedPage() {
    final saved = products.where((p) => fav(p)).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _pageHeading('Сакталган буюмдар', 'Жактырган буюмдарың ушул жерде'),
        const SizedBox(height: 16),
        if (saved.isEmpty) _empty(Icons.favorite_border_rounded, 'Азырынча сакталган жок', 'Жүрөкчөнү басып, жактырганыңды сакта') else _productGrid(saved),
      ],
    );
  }

  // ---------- чат ----------
  Widget _chatPage() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      _pageHeading('Чаттар', 'Буюм ээлери менен сүйлөшүүлөр'),
      const SizedBox(height: 15),
      if (chats.isEmpty)
        _empty(Icons.chat_bubble_outline_rounded, 'Азырынча чаттар жок', 'Буюмга кирип «Байланышуу» басыңыз')
      else
        ...chats.map((c) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.border)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 48, height: 48, child: productImage(c.product))),
            title: Text(c.product.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, w: FontWeight.w800)),
            subtitle: Text(c.messages.isEmpty ? t('Сүйлөшүүнү баштаңыз') : c.messages.last.shown, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: C.muted)),
            trailing: Icon(Icons.chevron_right_rounded, color: C.muted),
            onTap: () => _openChat(c),
          ),
        )),
    ],
  );

  Future<void> _openChat(Chat chat) async {
    messageController.clear();
    try {
      final rows = await Db.messages(chat.id);
      chat.messages
        ..clear()
        ..addAll(rows.map(Msg.fromRow));
    } catch (_) {}
    if (!mounted) return;
    final scroll = ScrollController();
    void toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
    const quick = ['Бул буюм бош бекен?', 'Качан алып кетсем болот?', 'Дарегиңиз кайда?', 'Баасын азайтсаңыз болобу?'];
    StateSetter? live;
    // Реалтайм: жаңы билдирүү (башка адамдан же автоматтык жооп) келгенде кошулат
    final channel = Db.listen(chat.id, (row) {
      if (chat.messages.any((m) => m.id == '${row['id']}')) return;
      chat.messages.add(Msg.fromRow(row));
      live?.call(() {});
      toEnd();
    });
    await _sheet(
      chat.product.title,
      height: 560,
      actions: [
        IconButton(onPressed: () => toast('${t('Телефон')}: ${chat.product.phone}'), icon: Icon(Icons.phone_rounded, color: C.teal)),
      ],
          (ctx, sheetSet) {
        live = sheetSet;
        Future<void> send(String text, {String? key}) async {
          final msg = text.trim();
          if (msg.isEmpty) return;
          messageController.clear();
          try {
            final row = await Db.sendMessage(chat.id, cap(key ?? msg, 2000));
            if (!ctx.mounted) return;
            if (!chat.messages.any((m) => m.id == '${row['id']}')) {
              sheetSet(() => chat.messages.add(Msg.fromRow(row)));
            }
            toEnd();
          } catch (e) {
            toast(_errText(e));
          }
        }

        final unused = quick.where((q) => !chat.messages.any((m) => m.mine && m.key == q)).toList();
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Column(children: [
            Expanded(
              child: chat.messages.isEmpty
                  ? Center(child: Text(t('Салам! Буюм боюнча сурооңузду жазыңыз.'), textAlign: TextAlign.center, style: body(13, color: C.muted)))
                  : ListView(
                controller: scroll,
                children: chat.messages
                    .map((m) => Align(
                  alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.mine ? C.red : C.bg,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(m.mine ? 16 : 4),
                        bottomRight: Radius.circular(m.mine ? 4 : 16),
                      ),
                      border: m.mine ? null : Border.all(color: C.border),
                    ),
                    child: Text(m.shown, style: body(13.5, color: m.mine ? Colors.white : C.text)),
                  ),
                ))
                    .toList(),
              ),
            ),
            if (unused.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final q in unused)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 8),
                      child: ActionChip(
                        backgroundColor: C.bg,
                        side: BorderSide(color: C.border),
                        label: Text(t(q), style: body(11.5, color: C.accent, w: FontWeight.w700)),
                        onPressed: () => send(t(q), key: q),
                      ),
                    ),
                ]),
              ),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: messageController,
                  style: body(14),
                  onSubmitted: send,
                  decoration: InputDecoration(hintText: t('Билдирүү жаз...'), hintStyle: body(14, color: C.muted), filled: true, fillColor: C.bg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
                onPressed: () => send(messageController.text),
                icon: const Icon(Icons.send_rounded),
              ),
            ]),
          ]),
        );
      },
    );
    live = null;
    await Db.unlisten(channel); // сначала отписка: иначе realtime-колбэк может тронуть уже удалённый ScrollController
    scroll.dispose();
    _loadChats();
  }

  // ---------- профиль ----------
  Widget _profilePage() {
    final pts = myPts;
    const thresholds = [0, 4, 9, 16];
    final lvl = pts < 4 ? 0 : pts < 9 ? 1 : pts < 16 ? 2 : 3;
    final next = lvl == 3 ? pts : thresholds[lvl + 1];
    final progress = lvl == 3 ? 1.0 : (pts - thresholds[lvl]) / (next - thresholds[lvl]);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
      children: [
        _pageHeading('Менин профилим', 'Жеке кабинетиңди башкар'),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(26), border: Border.all(color: C.gold.withValues(alpha: .5))),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Container(color: C.red, child: const OrnamentStrip(height: 20, alpha: .85)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                Row(children: [
                  GestureDetector(
                    onTap: () async {
                      final bytes = await pickImage();
                      if (bytes == null) return;
                      setState(() => me!.avatar = bytes);
                      try {
                        me!.avatarUrl = await Db.setAvatar(bytes);
                      } catch (e) {
                        toast(_errText(e));
                      }
                    },
                    child: Stack(children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: C.bg,
                        backgroundImage: avatarBytes != null ? MemoryImage(avatarBytes!) : (me!.avatarUrl.isNotEmpty ? NetworkImage(me!.avatarUrl) : null),
                        child: (avatarBytes == null && me!.avatarUrl.isEmpty) ? Icon(Icons.person_rounded, color: C.accent, size: 42) : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(color: C.gold, shape: BoxShape.circle), child: const Icon(Icons.camera_alt_rounded, size: 13, color: Color(0xFF2A1F1A))),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: disp(15)),
                      const SizedBox(height: 5),
                      Text('$phone · ${t(userCity)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: C.muted)),
                      const SizedBox(height: 8),
                      pill(t(trustLevel(pts)), trustColor(pts), icon: Icons.verified_rounded, textColor: lvl == 2 ? const Color(0xFF2A1F1A) : Colors.white),
                    ]),
                  ),
                  IconButton(onPressed: editProfile, icon: Icon(Icons.edit_rounded, color: C.accent)),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  Text(t('Ишеним деңгээли'), style: body(11.5, color: C.muted)),
                  const Spacer(),
                  Text(lvl == 3 ? t('Аксакал') : '$pts / $next', style: body(11.5, color: C.accent, w: FontWeight.w800)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: C.bg, valueColor: AlwaysStoppedAnimation(trustColor(pts))),
                ),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < 4; i++)
                    Text(t(['Жаңы кошулган', 'Дос', 'Ишенимдүү', 'Аксакал'][i]), style: body(9.5, color: i <= lvl ? C.accent : C.muted, w: i == lvl ? FontWeight.w900 : FontWeight.w600)),
                ]),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _statCard(Icons.inventory_2_rounded, '${myProducts.length}', 'Жарыялар', C.teal)),
          const SizedBox(width: 9),
          Expanded(child: _statCard(Icons.favorite_rounded, '${me!.favs.length}', 'Сакталган', C.red)),
          const SizedBox(width: 9),
          Expanded(child: _statCard(Icons.chat_rounded, '${chats.length}', 'Чаттар ', C.accent)),
          const SizedBox(width: 9),
          Expanded(child: _statCard(Icons.star_rounded, '$freeGiven', 'Берекет', C.gold)),
        ]),
        const SizedBox(height: 22),
        Text(t('АККАУНТ'), style: body(11, color: C.muted, w: FontWeight.w900, ls: 1.1)),
        const SizedBox(height: 10),
        _profileTile(Icons.person_outline_rounded, 'Жеке маалыматтар', 'Атыңды жана шаарыңды өзгөртүү', editProfile),
        _profileTile(Icons.inventory_2_outlined, 'Менин жарыяларым', 'Жарыяларды көрүү жана өчүрүү', _openMyListings),
        _profileTile(Icons.shopping_bag_outlined, 'Менин буйрутмаларым', 'Алган жана төлөгөн буюмдар', _openOrders),
        _profileTile(Icons.credit_card_rounded, 'Төлөм картасы', 'Карталарды улоо жана башкаруу', _openCards),
        _profileTile(Icons.badge_outlined, 'Паспорт текшерүү', me!.passportOk ? '${t('Ырасталды')} · ${me!.passportNo}' : 'Буюм алуу үчүн керек', _openPassport),
        const SizedBox(height: 16),
        Text(t('ЖАРДАМ'), style: body(11, color: C.muted, w: FontWeight.w900, ls: 1.1)),
        const SizedBox(height: 10),
        _profileTile(Icons.notifications_none_rounded, 'Билдирүүлөр', 'Жаңы аракеттер жана эскертүүлөр', _openNotifications),
        if (installSupported()) _profileTile(Icons.install_mobile_rounded, 'Колдонмону орнотуу', 'Телефонуңузга орнотуп, колдонмодой колдонуңуз', _installApp),
        _profileTile(Icons.settings_outlined, 'Жөндөөлөр', 'Тема жана тил', _openSettings),
        _profileTile(Icons.logout_rounded, 'Чыгуу', 'Аккаунттан чыгуу', logout),
      ],
    );
  }

  Widget _pageHeading(String title, String subtitle) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(t(title), style: disp(21)),
    const SizedBox(height: 5),
    Text(t(subtitle), style: body(12, color: C.muted)),
  ]);

  Widget _statCard(IconData icon, String value, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
    decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(18), boxShadow: shadow(10)),
    child: Column(children: [
      Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withValues(alpha: .15), shape: BoxShape.circle), child: Icon(icon, color: color, size: 17)),
      const SizedBox(height: 6),
      Text(value, style: disp(15)),
      const SizedBox(height: 2),
      Text(t(label), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(9.5, color: C.muted)),
    ]),
  );

  Widget _profileTile(IconData icon, String title, String subtitle, VoidCallback action) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(18), boxShadow: shadow(10)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: C.accent, size: 21)),
      title: Text(t(title), style: body(13.5, w: FontWeight.w800)),
      subtitle: Text(t(subtitle), style: body(10.5, color: C.muted)),
      trailing: Icon(Icons.chevron_right_rounded, color: C.muted),
      onTap: action,
    ),
  );

  void _openNotifications() {
    setState(() {
      for (final n in notes) {
        n.read = true;
      }
    });
    Db.markNotesRead().catchError((_) {});
    _sheet(t('Билдирүүлөр'), height: 420, (ctx, _) {
      if (notes.isEmpty) return Center(child: Text(t('Азырынча билдирүү жок'), style: body(13, color: C.muted)));
      return ListView(
        padding: const EdgeInsets.all(14),
        children: notes
            .map((n) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border)),
          child: Row(children: [
            Icon(Icons.notifications_active_rounded, color: C.accent, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text('${t(n.key)}: ${bi(n.arg)}', style: body(12.5))),
          ]),
        ))
            .toList(),
      );
    });
  }

  void _openMyListings() {
    _sheet(t('Менин жарыяларым'), height: 480, (ctx, setS) {
      final mine = myProducts;
      if (mine.isEmpty) return Center(child: Text(t('Сизде азырынча жарыя жок'), style: body(13, color: C.muted)));
      return ListView(
        padding: const EdgeInsets.all(14),
        children: mine
            .map((p) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.border)),
          child: ListTile(
            onTap: () {
              Navigator.pop(ctx);
              _openDetails(p);
            },
            leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 46, height: 46, child: productImage(p))),
            title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13.5, w: FontWeight.w800)),
            subtitle: Text(p.priceText, style: body(11.5, color: C.accent)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: t('Оңдоо'),
                icon: Icon(Icons.edit_outlined, color: C.teal),
                onPressed: () {
                  Navigator.pop(ctx);
                  addListing(p);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: C.red),
                onPressed: () async {
                  if (!await _confirmDelete(p)) return;
                  if (!await _removeProduct(p)) return;
                  setS(() {});
                  toast(t('Жарыя өчүрүлдү'));
                },
              ),
            ]),
          ),
        ))
            .toList(),
      );
    });
  }

  void _openSettings() {
    _sheet(
      t('Жөндөөлөр'),
          (ctx, setS) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SwitchListTile(
            activeThumbColor: C.gold,
            secondary: Icon(Icons.dark_mode_outlined, color: C.accent),
            title: Text(t('Караңгы тема'), style: body(14, w: FontWeight.w700)),
            value: C.dark.value,
            onChanged: (v) => C.dark.value = v,
          ),
          ListTile(
            leading: Icon(Icons.translate_rounded, color: C.accent),
            title: Text(t('Тил'), style: body(14, w: FontWeight.w700)),
          ),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(selectedBackgroundColor: C.red, selectedForegroundColor: Colors.white, foregroundColor: C.text),
              segments: const [ButtonSegment(value: false, label: Text('Кыргызча')), ButtonSegment(value: true, label: Text('Русский'))],
              selected: {C.ru.value},
              onSelectionChanged: (s) => C.ru.value = s.first,
            ),
          ),
        ]),
      ),
    );
  }

  void editProfile() {
    nameController.text = userName;
    phoneController.text = phone;
    cityController.text = userCity;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text(t('Жеке маалыматтар'), style: disp(15)),
        content: SizedBox(
          width: 400,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _field(nameController, 'Аты-жөнү', Icons.person_outline_rounded),
            const SizedBox(height: 10),
            _field(phoneController, 'Телефон номери', Icons.phone_outlined, enabled: false),
            const SizedBox(height: 10),
            _field(cityController, 'Шаар', Icons.location_on_outlined),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('Жабуу'), style: body(13, color: C.muted))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
            onPressed: () async {
              setState(() {
                final n = cap(clean(nameController.text), 80);
                if (n.length >= 2) {
                  me!.name = n;
                  for (final p in myProducts) {
                    p.owner = n;
                  }
                }
                final c = cap(clean(cityController.text), 80);
                if (c.isNotEmpty) me!.city = c;
              });
              Navigator.pop(ctx);
              try {
                await Db.updateProfile(me!.name, me!.city);
                toast(t('Маалыматтар сакталды!'));
              } catch (e) {
                toast(_errText(e));
              }
            },
            child: Text(t('Сактоо'), style: body(13, color: Colors.white, w: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// БУЮМДУН ДЕТАЛДАРЫ
// ============================================================
class ProductDetails extends StatefulWidget {
  final Product product;
  final String userName;
  final int ownerPts;
  final bool Function() isFav, isJoined;
  final VoidCallback onFavorite, onContact, onMap;
  final Future<void> Function(bool share) onCheckout;
  final Future<bool> Function(Review) onReview;
  final VoidCallback? onDelete;
  const ProductDetails({
    super.key,
    required this.product,
    required this.userName,
    required this.ownerPts,
    required this.isFav,
    required this.isJoined,
    required this.onFavorite,
    required this.onContact,
    required this.onMap,
    required this.onCheckout,
    required this.onReview,
    this.onDelete,
  });

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  Product get p => widget.product;
  int stars = 5;
  final reviewC = TextEditingController();

  @override
  void dispose() {
    reviewC.dispose();
    super.dispose();
  }

  String _d(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  Widget _circleBtn(IconData icon, VoidCallback onTap, {Color? color}) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .55), shape: BoxShape.circle),
      child: Icon(icon, color: color ?? Colors.white, size: 20),
    ),
  );

  Widget _starRow(double v, {double size = 15}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) => Icon(i < v.round() ? Icons.star_rounded : Icons.star_border_rounded, color: C.gold, size: size)),
  );

  Future<void> _checkout(bool share) async {
    await widget.onCheckout(share);
    if (mounted) setState(() {});
  }

  Future<void> _sendReview() async {
    final text = clean(reviewC.text);
    if (text.isEmpty) return;
    final ok = await widget.onReview(Review(widget.userName, stars, text, DateTime.now()));
    if (!ok || !mounted) return;
    reviewC.clear();
    FocusScope.of(context).unfocus();
    setState(() => stars = 5);
  }

  @override
  Widget build(BuildContext context) {
    final full = p.joined >= p.need;
    final joined = widget.isJoined();
    final pts = widget.ownerPts;
    return Scaffold(
      backgroundColor: C.bg,
      body: Stack(children: [
        ListView(padding: EdgeInsets.zero, children: [
          SizedBox(
            height: 320,
            child: Stack(fit: StackFit.expand, children: [
              productImage(p),
              Positioned(left: 0, right: 0, bottom: 0, child: Container(color: C.bg.withValues(alpha: .88), child: const OrnamentStrip(height: 16, alpha: .9))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: pill(t(p.category), C.card, textColor: C.accent)),
                const SizedBox(width: 6),
                pill(t(p.condition), conditionColor(p.condition)),
                const Spacer(),
                if (p.reviews.isNotEmpty) ...[
                  const Icon(Icons.star_rounded, size: 16, color: C.gold),
                  const SizedBox(width: 2),
                  Text(p.rating.toStringAsFixed(1), style: body(12, w: FontWeight.w800)),
                ],
              ]),
              const SizedBox(height: 14),
              Text(p.title, style: disp(20, height: 1.2)),
              const SizedBox(height: 8),
              Text(p.priceText, style: disp(18, color: p.free ? C.teal : C.accent)),
              if (p.free) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: C.gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(16), border: Border.all(color: C.gold.withValues(alpha: .7))),
                  child: Row(children: [
                    const Icon(Icons.star_rounded, color: C.gold, size: 26),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t('Бул буюм бекер берилет. Жакшылык таратыңыз!'), style: body(12.5, height: 1.35))),
                  ]),
                ),
              ],
              if (p.ashar) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.teal.withValues(alpha: .7))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.groups_rounded, color: C.teal),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t('Бирге ижарага алуу'), style: body(14, w: FontWeight.w900))),
                      Text('${p.joined}/${p.need} ${t('киши')}', style: body(12.5, color: C.teal, w: FontWeight.w900)),
                    ]),
                    const SizedBox(height: 4),
                    Text(t('Буюмду бир нече киши бөлүшүп ижарага алат — ар бирине арзан'), style: body(11.5, color: C.muted, height: 1.3)),
                    const SizedBox(height: 6),
                    Text('${t('Бир кишиге')}: ${money(p.share)} ${t('сом')}', style: body(13, color: C.teal, w: FontWeight.w900)),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: p.need == 0 ? 0 : (p.joined / p.need).clamp(0.0, 1.0), minHeight: 8, backgroundColor: C.bg, valueColor: const AlwaysStoppedAnimation(C.teal)),
                    ),
                    if (!p.mine) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: joined ? Colors.white : C.teal,
                            backgroundColor: joined ? C.teal : null,
                            side: const BorderSide(color: C.teal),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: (joined || full) ? null : () => _checkout(true),
                          icon: Icon(joined ? Icons.check_rounded : Icons.add_rounded, size: 18),
                          label: Text(t(joined ? 'Сиз кошулдуңуз' : full ? 'Топ толду' : 'Бирге ижарага алуу'), style: body(13, color: joined ? Colors.white : C.teal, w: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ]),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.border)),
                child: Row(children: [
                  CircleAvatar(radius: 22, backgroundColor: trustColor(pts).withValues(alpha: .2), child: Text(p.ownerName.isEmpty ? '?' : p.ownerName[0], style: disp(15, color: trustColor(pts)))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('Ээси'), style: body(10.5, color: C.muted)),
                      Text(p.ownerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, w: FontWeight.w800)),
                    ]),
                  ),
                  pill(t(trustLevel(pts)), trustColor(pts), icon: Icons.verified_rounded, textColor: trustColor(pts) == C.gold ? const Color(0xFF2A1F1A) : Colors.white),
                ]),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.border)),
                child: Row(children: [
                  Container(width: 42, height: 42, decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(13)), child: Icon(Icons.location_on_rounded, color: C.accent)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('Буюм кайда'), style: body(10.5, color: C.muted)),
                      Text(p.place, style: body(13, w: FontWeight.w800)),
                    ]),
                  ),
                  TextButton(onPressed: widget.onMap, child: Text(t('Картадан көрүү'), style: body(12, color: C.accent, w: FontWeight.w800))),
                ]),
              ),
              const SizedBox(height: 18),
              Text(t('Толук сүрөттөмөсү'), style: body(14, w: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(p.desc, style: body(13.5, color: C.muted, height: 1.5, w: FontWeight.w500)),
              const SizedBox(height: 24),
              if (!p.mine) ...[
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    onPressed: () => _checkout(false),
                    icon: Icon(p.free ? Icons.card_giftcard_rounded : Icons.shopping_bag_outlined),
                    label: Text(t(p.free ? 'Бекер алуу' : 'Ижарага алуу'), style: body(15, color: Colors.white, w: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.gold), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    onPressed: widget.onContact,
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: Text(t('Байланышуу'), style: body(13.5, color: C.accent, w: FontWeight.w800)),
                  ),
                ),
              ],
              const SizedBox(height: 26),
              const OrnamentStrip(height: 14, alpha: .5),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: Text(t('Пикирлер'), style: disp(15))),
                if (p.reviews.isNotEmpty) ...[_starRow(p.rating), const SizedBox(width: 6), Text('${p.rating.toStringAsFixed(1)} (${p.reviews.length})', style: body(12, color: C.muted))],
              ]),
              const SizedBox(height: 12),
              if (!p.mine)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t('Баа бериңиз'), style: body(12, color: C.muted)),
                    const SizedBox(height: 6),
                    Row(children: List.generate(5, (i) => GestureDetector(onTap: () => setState(() => stars = i + 1), child: Padding(padding: const EdgeInsets.only(right: 4), child: Icon(i < stars ? Icons.star_rounded : Icons.star_border_rounded, color: C.gold, size: 32))))),
                    const SizedBox(height: 8),
                    TextField(
                      controller: reviewC,
                      maxLines: 3,
                      style: body(14),
                      decoration: InputDecoration(hintText: t('Пикир жаз...'), hintStyle: body(14, color: C.muted), filled: true, fillColor: C.bg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white),
                        onPressed: _sendReview,
                        icon: const Icon(Icons.send_rounded, size: 16),
                        label: Text(t('Жөнөтүү'), style: body(13, color: Colors.white, w: FontWeight.w800)),
                      ),
                    ),
                  ]),
                ),
              const SizedBox(height: 12),
              if (p.reviews.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text('${t('Азырынча пикир жок')}. ${t('Биринчи болуп пикир жазыңыз')}', style: body(12.5, color: C.muted)))
              else
                for (final r in p.reviews)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        CircleAvatar(radius: 16, backgroundColor: C.bg, child: Text(bi(r.author).isEmpty ? '?' : bi(r.author)[0].toUpperCase(), style: disp(12, color: C.accent))),
                        const SizedBox(width: 10),
                        Expanded(child: Text(bi(r.author), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13, w: FontWeight.w800))),
                        Text(_d(r.date), style: body(10.5, color: C.muted)),
                      ]),
                      const SizedBox(height: 6),
                      _starRow(r.stars.toDouble(), size: 14),
                      const SizedBox(height: 6),
                      Text(bi(r.text), style: body(13, height: 1.4, w: FontWeight.w500)),
                    ]),
                  ),
            ]),
          ),
        ]),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 12, 0),
              child: Row(children: [
                _circleBtn(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                const Spacer(),
                if (widget.onDelete != null) _circleBtn(Icons.delete_outline_rounded, widget.onDelete!, color: C.red),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: HeartButton(
                    active: widget.isFav(),
                    size: 20,
                    onTap: () {
                      widget.onFavorite();
                      setState(() {});
                    },
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ============================================================
// ОНБОРДИНГ
// ============================================================
class OnboardingPage extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingPage({super.key, required this.onDone});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final controller = PageController();
  int page = 0;
  static const pages = [
    ['Тап', 'Керектүү буюмду жакын жерден тап'],
    ['Байланыш', 'Ээси менен түз сүйлөш'],
    ['Бөлүш', 'Өз буюмуңду бер, бата ал'],
  ];
  static const icons = [Icons.search_rounded, Icons.chat_bubble_rounded, Icons.volunteer_activism_rounded];
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = page == 2;
    return ListenableBuilder(
      listenable: Listenable.merge([C.ru]),
      builder: (_, __) => Scaffold(
        backgroundColor: C.bg,
        body: Stack(children: [
          Positioned(left: 0, right: 0, bottom: 0, height: 260, child: CustomPaint(painter: MountainPainter(.1))),
          SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child: Row(children: [
                  const BirgeLogo(size: 40),
                  const SizedBox(width: 10),
                  Text('БИРГЕ', style: disp(17, w: FontWeight.w900)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => C.ru.value = !C.ru.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.border)),
                      child: Text(C.ru.value ? 'РУС' : 'КЫР', style: body(11, color: C.accent, w: FontWeight.w900)),
                    ),
                  ),
                  TextButton(onPressed: widget.onDone, child: Text(t('Өткөрүп жиберүү'), style: body(12, color: C.muted))),
                ]),
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: 3,
                  onPageChanged: (i) => setState(() => page = i),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      SizedBox(
                        width: 190,
                        height: 190,
                        child: Stack(alignment: Alignment.center, children: [
                          CustomPaint(size: const Size.square(190), painter: TundukPainter(C.gold.withValues(alpha: .85))),
                          Container(width: 84, height: 84, decoration: const BoxDecoration(color: C.red, shape: BoxShape.circle), child: Icon(icons[i], color: Colors.white, size: 40)),
                        ]),
                      ),
                      const SizedBox(height: 34),
                      Text(t(pages[i][0]), style: disp(30, color: C.accent)),
                      const SizedBox(height: 12),
                      Text(t(pages[i][1]), textAlign: TextAlign.center, style: body(15, color: C.text, height: 1.4)),
                    ]),
                  ),
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < 3; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == page ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(color: i == page ? C.red : C.border, borderRadius: BorderRadius.circular(8)),
                  ),
              ]),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    onPressed: () {
                      if (last) {
                        widget.onDone();
                      } else {
                        controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
                      }
                    },
                    child: Text(t(last ? 'Баштоо' : 'Улантуу'), style: body(15, color: Colors.white, w: FontWeight.w900)),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ============================================================
// КАТТАЛУУ / КИРҮҮ
// ============================================================
class AuthPage extends StatefulWidget {
  final Future<void> Function(Account) onAuth;
  const AuthPage({super.key, required this.onAuth});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool register = true, hide = true, busy = false;
  String err = '';
  final nameC = TextEditingController();
  final phoneC = TextEditingController();
  final cityC = TextEditingController();
  final passC = TextEditingController();

  @override
  void dispose() {
    nameC.dispose();
    phoneC.dispose();
    cityC.dispose();
    passC.dispose();
    super.dispose();
  }

  String? _normPhone(String v) {
    var d = v.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('996') && d.length == 12) d = d.substring(3);
    if (d.startsWith('0') && d.length == 10) d = d.substring(1);
    if (d.length != 9) return null;
    return '+996 ${d.substring(0, 3)} ${d.substring(3, 6)} ${d.substring(6)}';
  }

  Future<void> _submit() async {
    if (busy) return;
    final ph = _normPhone(phoneC.text);
    if (register && clean(nameC.text).length < 2) {
      setState(() => err = 'Аты-жөнүңүздү жазыңыз');
      return;
    }
    if (ph == null) {
      setState(() => err = 'Телефон номерин туура жазыңыз (9 сан)');
      return;
    }
    if (passC.text.length < 6) {
      setState(() => err = 'Сырсөз кеминде 6 символ болсун');
      return;
    }
    setState(() {
      busy = true;
      err = '';
    });
    try {
      if (register) {
        final city = cap(clean(cityC.text), 80);
        await Db.signUp(name: cap(clean(nameC.text), 80), phone: ph, city: city.isEmpty ? 'Бишкек' : city, password: passC.text);
      } else {
        await Db.signIn(ph, passC.text);
      }
      final r = await Db.myProfile();
      if (r == null) throw DbError('Ката кетти, кайра аракет кылыңыз / Произошла ошибка, попробуйте ещё раз');
      await widget.onAuth(Account.fromRow(r));
    } catch (e) {
      if (mounted) setState(() => err = Db.errText(e));
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _f(TextEditingController c, String label, IconData icon, {bool obscure = false, TextInputType? kb, Widget? suffix, String? prefix}) => TextField(
    controller: c,
    obscureText: obscure,
    keyboardType: kb,
    style: body(14),
    onSubmitted: (_) => _submit(),
    decoration: InputDecoration(
      labelText: t(label),
      labelStyle: body(13, color: C.muted),
      prefixIcon: Icon(icon, color: C.accent),
      prefixText: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: C.card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: C.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: C.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.gold)),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    body: Stack(children: [
      Positioned(left: 0, right: 0, bottom: 0, height: 220, child: CustomPaint(painter: MountainPainter(.1))),
      SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const BirgeLogo(size: 42),
                  const SizedBox(width: 10),
                  Text('БИРГЕ', style: disp(18, w: FontWeight.w900)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => C.ru.value = !C.ru.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.border)),
                      child: Text(C.ru.value ? 'РУС' : 'КЫР', style: body(11, color: C.accent, w: FontWeight.w900)),
                    ),
                  ),
                ]),
                const SizedBox(height: 26),
                Text(t(register ? 'Аккаунт түзүү' : 'Аккаунтуңузга кириңиз'), style: disp(22)),
                const SizedBox(height: 6),
                Text(t('Ар бир колдонуучу өз аты жана номери менен катталат'), style: body(12.5, color: C.muted, w: FontWeight.w500)),
                const SizedBox(height: 18),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(selectedBackgroundColor: C.red, selectedForegroundColor: Colors.white, foregroundColor: C.text),
                  segments: [ButtonSegment(value: true, label: Text(t('Катталуу'))), ButtonSegment(value: false, label: Text(t('Кирүү')))],
                  selected: {register},
                  onSelectionChanged: (s) => setState(() {
                    register = s.first;
                    err = '';
                  }),
                ),
                const SizedBox(height: 16),
                if (register) ...[_f(nameC, 'Аты-жөнү', Icons.person_outline_rounded), const SizedBox(height: 12)],
                _f(phoneC, 'Телефон номери', Icons.phone_outlined, kb: TextInputType.phone, prefix: '+996 '),
                const SizedBox(height: 12),
                if (register) ...[_f(cityC, 'Шаар', Icons.location_on_outlined), const SizedBox(height: 12)],
                _f(passC, 'Сырсөз', Icons.lock_outline_rounded, obscure: hide, suffix: IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: C.muted))),
                if (err.isNotEmpty) ...[const SizedBox(height: 10), Text(t(err), style: body(12.5, color: C.red))],
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: C.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    onPressed: busy ? null : _submit,
                    child: busy
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                        : Text(t(register ? 'Катталуу' : 'Кирүү'), style: body(15, color: Colors.white, w: FontWeight.w900)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    ]),
  );
}
