
import 'package:supabase_flutter/supabase_flutter.dart';

class SyncResult {
  final String message;
  final bool success;

  const SyncResult({
    required this.message,
    required this.success,
  });
}

class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  static bool _initialized = false;

  static Future<void> initialize({
    required String supabaseUrl,
    required String supabaseAnonKey,
  }) async {
    if (_initialized) return;

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      return;
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );

    _initialized = true;
  }

  Future<SyncResult> syncContent() async {
    if (!_initialized) {
      return const SyncResult(
        message: 'المزامنة غير مفعلة حاليًا',
        success: false,
      );
    }

    try {
      final client = Supabase.instance.client;

      await client.from('app_content').select().limit(1);

      return const SyncResult(
        message: 'تم الاتصال بالخادم بنجاح',
        success: true,
      );
    } catch (e) {
      return const SyncResult(
        message: 'تعذرت المزامنة. تحقق من الاتصال وإعدادات الخادم.',
        success: false,
      );
    }
  }
}
