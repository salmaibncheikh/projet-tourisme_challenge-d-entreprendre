import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final envConfigProvider = Provider<EnvConfig>((ref) => const EnvConfig());

class EnvConfig {
  const EnvConfig({
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get hasSupabase =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  static Future<EnvConfig> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Demo mode is supported when no environment file exists yet.
    }

    return EnvConfig(
      supabaseUrl: dotenv.maybeGet('SUPABASE_URL') ?? '',
      supabaseAnonKey: dotenv.maybeGet('SUPABASE_ANON_KEY') ?? '',
    );
  }
}
