import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase менен иштөөчү бардык код ушул жерде.
/// URL жана ачкыч ачык (publishable) — маалыматты RLS эрежелери коргойт.
/// Каалаган учурда алмаштырууга болот:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
const _url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://foaskcavbqxjbabrslgd.supabase.co');
const _anon = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue:
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZvYXNrY2F2YnF4amJhYnJzbGdkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTcwMzE2NTUsImV4cCI6MjExMjYwNzY1NX0.tQMassuifHucHms3B6DS0Q9uwy4tf9hhUHqIf5sZg5s',
);

typedef JsonMap = Map<String, dynamic>;

class Db {
  static SupabaseClient get c => Supabase.instance.client;
  static String? get uid => c.auth.currentUser?.id;

  static Future<void> init() => Supabase.initialize(url: _url, anonKey: _anon);

  // ---------------- кирүү / катталуу ----------------
  static String _digits(String phone) {
    var d = phone.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('996') && d.length == 12) d = d.substring(3);
    return d;
  }

  static String _email(String phone) => '996${_digits(phone)}@phone.birge.kg';

  /// Катталуу: сервер функциясы аккаунтту түзөт, анан кирип алабыз.
  static Future<void> signUp({required String name, required String phone, required String city, required String password}) async {
    try {
      final res = await c.functions.invoke('signup', body: {'name': name, 'phone': phone, 'city': city, 'password': password});
      final data = res.data;
      if (res.status != 200 || (data is Map && data['error'] != null)) throw _signUpError(data);
    } on FunctionException catch (e) {
      // supabase_flutter 2.x бросает исключение на любой не-2xx ответ — иначе «номер уже есть» не показывалось.
      throw _signUpError(e.details);
    }
    await signIn(phone, password);
  }

  static DbError _signUpError(dynamic data) {
    final code = data is Map ? '${data['error']}' : 'failed';
    return DbError(code == 'exists' ? 'Бул номер менен аккаунт бар' : 'Катталуу ишке ашкан жок, кайра аракет кылыңыз');
  }

  static Future<void> signIn(String phone, String password) async {
    try {
      await c.auth.signInWithPassword(email: _email(phone), password: password);
    } on AuthException {
      throw DbError('Номер же сырсөз туура эмес');
    }
  }

  static Future<void> signOut() => c.auth.signOut();

  // ---------------- профиль ----------------
  static Future<JsonMap?> myProfile() async {
    final id = uid;
    if (id == null) return null;
    return await c.from('profiles').select('*, profile_private(*)').eq('id', id).maybeSingle();
  }

  static Future<void> updateProfile(String name, String city) => c.from('profiles').update({'name': name, 'city': city}).eq('id', uid!);

  static Future<String> setAvatar(Uint8List bytes) async {
    final url = await uploadImage('avatars', bytes);
    await c.from('profiles').update({'avatar_url': url}).eq('id', uid!);
    return url;
  }

  static Future<void> setPassport(String masked) => c.from('profile_private').update({'passport_ok': true, 'passport_masked': masked}).eq('id', uid!);

  // ---------------- сүрөт жүктөө ----------------
  static Future<String> uploadImage(String bucket, Uint8List bytes) async {
    final png = bytes.length > 4 && bytes[0] == 0x89 && bytes[1] == 0x50;
    final webp = bytes.length > 12 && bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50;
    final ext = png ? 'png' : webp ? 'webp' : 'jpg';
    final mime = png ? 'image/png' : webp ? 'image/webp' : 'image/jpeg';
    final path = '${uid!}/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await c.storage.from(bucket).uploadBinary(path, bytes, fileOptions: FileOptions(contentType: mime, upsert: false));
    return c.storage.from(bucket).getPublicUrl(path);
  }

  // ---------------- жарыялар ----------------
  static Future<List<JsonMap>> products() async {
    final r = await c.from('products').select('*, reviews(*), group_members(count)').order('created_at', ascending: false).limit(500);
    return List<JsonMap>.from(r);
  }

  static Future<JsonMap> addProduct(JsonMap data) async => await c.from('products').insert({...data, 'owner_id': uid}).select().single();

  static Future<JsonMap> updateProduct(String id, JsonMap data) async => await c.from('products').update(data).eq('id', id).select().single();

  static Future<void> deleteProduct(String id) => c.from('products').delete().eq('id', id);

  static Future<void> view(String id) async {
    try {
      await c.rpc('increment_views', params: {'p_product': id});
    } catch (_) {}
  }

  static Future<void> addReview(String productId, int stars, String body) =>
      c.from('reviews').insert({'product_id': productId, 'author_id': uid, 'stars': stars, 'body': body});

  // ---------------- менин маалыматым ----------------
  static Future<JsonMap> myState() async {
    final id = uid!;
    final r = await Future.wait<List<Map<String, dynamic>>>([
      c.from('favorites').select('product_id').eq('user_id', id),
      c.from('group_members').select('product_id').eq('user_id', id),
      c.from('orders').select().eq('user_id', id).order('created_at', ascending: false),
      c.from('notifications').select().eq('user_id', id).order('created_at', ascending: false).limit(100),
    ]);
    return {'favs': r[0], 'joined': r[1], 'orders': r[2], 'notes': r[3]};
  }

  static Future<void> setFav(String productId, bool on) async {
    if (on) {
      await c.from('favorites').upsert({'user_id': uid, 'product_id': productId});
    } else {
      await c.from('favorites').delete().eq('user_id', uid!).eq('product_id', productId);
    }
  }

  static Future<void> joinGroup(String productId) => c.rpc('join_group', params: {'p_product': productId});

  static Future<JsonMap> addOrder(String productId, String method, int days, bool share) async =>
      await c.from('orders').insert({'user_id': uid, 'product_id': productId, 'method': method, 'days': days, 'share': share, 'total': 0}).select().single();

  static Future<void> addNote(String key, String arg) => c.from('notifications').insert({'user_id': uid, 'key': key, 'arg': arg});

  static Future<void> markNotesRead() => c.from('notifications').update({'read': true}).eq('user_id', uid!).eq('read', false);

  // ---------------- чат ----------------
  static Future<JsonMap> chatsAndMessages() async {
    final chats = List<JsonMap>.from(await c.from('chats').select().order('created_at', ascending: false));
    var msgs = <JsonMap>[];
    if (chats.isNotEmpty) {
      msgs = List<JsonMap>.from(await c.from('messages').select().inFilter('chat_id', chats.map((e) => e['id']).toList()).order('created_at').limit(1000));
    }
    return {'chats': chats, 'messages': msgs};
  }

  static Future<String> openChat(String productId) async {
    final found = await c.from('chats').select('id').eq('product_id', productId).eq('buyer_id', uid!).maybeSingle();
    if (found != null) return found['id'] as String;
    try {
      final row = await c.from('chats').insert({'product_id': productId, 'buyer_id': uid}).select('id').single();
      return row['id'] as String;
    } on PostgrestException {
      final again = await c.from('chats').select('id').eq('product_id', productId).eq('buyer_id', uid!).single();
      return again['id'] as String;
    }
  }

  static Future<List<JsonMap>> messages(String chatId) async => List<JsonMap>.from(await c.from('messages').select().eq('chat_id', chatId).order('created_at'));

  static Future<JsonMap> sendMessage(String chatId, String body) async =>
      await c.from('messages').insert({'chat_id': chatId, 'sender_id': uid, 'body': body}).select().single();

  /// Чатка жаңы билдирүү келгенде чакырылат (реалтайм).
  static RealtimeChannel listen(String chatId, void Function(JsonMap) onInsert) {
    return c
        .channel('chat:$chatId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'chat_id', value: chatId),
          callback: (p) => onInsert(p.newRecord),
        )
        .subscribe();
  }

  static Future<void> unlisten(RealtimeChannel ch) => c.removeChannel(ch);

  // ---------------- ката тексти ----------------
  static String errText(Object e) {
    if (e is DbError) return e.message;
    final m = e is PostgrestException ? e.message : e is AuthException ? e.message : e.toString();
    if (m.contains('group full')) return 'Топ толду';
    if (m.contains('cannot order own')) return 'Өз буюмуңузду ала албайсыз';
    if (m.contains('SocketException') || m.contains('ClientException') || m.contains('Failed host lookup')) {
      return 'Интернет байланышы жок / Нет подключения к интернету';
    }
    return 'Ката кетти, кайра аракет кылыңыз / Произошла ошибка, попробуйте ещё раз';
  }
}

class DbError implements Exception {
  final String message;
  DbError(this.message);
  @override
  String toString() => message;
}
