import 'package:carwash/app/core/utils/helpers.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService extends GetxService {
  String _url = '';
  String _anonKey = '';

  /// Returns true when the environment contains usable Supabase keys.
  bool get isConfigured => _url.isNotEmpty && _anonKey.isNotEmpty;

  /// Returns the active Supabase client when configuration is available.
  SupabaseClient? get client => isConfigured ? Supabase.instance.client : null;

  /// Initializes Supabase if the required environment keys are present.
  Future<SupabaseService> init() async {
    _url = dotenv.env['SUPABASE_URL']?.trim() ?? '';
    _anonKey = dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';

    if (!isConfigured) {
      Helpers.logger.w(
        'Supabase is not configured. Falling back to local seed data.',
      );
      return this;
    }

    await Supabase.initialize(
      url: _url,
      anonKey: _anonKey,
      authOptions: const FlutterAuthClientOptions(autoRefreshToken: true),
    );
    return this;
  }
}
