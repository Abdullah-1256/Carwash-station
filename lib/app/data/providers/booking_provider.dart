import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/supabase_endpoints.dart';
import 'package:carwash/app/core/utils/booking_time_slot_utils.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/utils/booking_schedule_parser.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/booking_model_create_payload.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/data/models/package_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/reward_summary_model.dart';
import 'package:carwash/app/data/models/service_model.dart';
import 'package:carwash/app/data/models/time_slot_model.dart';
import 'package:carwash/app/data/models/washer_model.dart';
import 'package:carwash/app/data/providers/booking_flow_seed_data.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'booking_catalog_provider.dart';
part 'booking_customer_provider.dart';
part 'booking_customer_provider_insert.dart';

class BookingProvider {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  SupabaseClient get _client => _supabaseService.client!;

  bool get _hasCurrentUser {
    return _supabaseService.isConfigured && _client.auth.currentUser != null;
  }

  Future<List<T>> _fetchPublicList<T>({
    required String table,
    required String orderBy,
    required T Function(Map<String, dynamic> json) parser,
    List<T> Function()? fallbackData,
  }) async {
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      return fallbackData?.call() ?? <T>[];
    }
    try {
      final List<Map<String, dynamic>> rows = await _client
          .from(table)
          .select()
          .order(orderBy);
      Helpers.logApiResponse(source: '$table.select', data: rows);
      return rows.map(parser).toList();
    } catch (error, stackTrace) {
      if (!_supabaseService.isConfigured && fallbackData != null) {
        Helpers.logger.w(
          'Unable to fetch $table. Falling back to seeded data.',
          error: error,
          stackTrace: stackTrace,
        );
        return fallbackData();
      }
      Helpers.logger.e(
        'Unable to fetch $table.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Map<String, dynamic> _jsonObject(Object? response) {
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    if (response is List && response.isNotEmpty && response.first is Map) {
      return Map<String, dynamic>.from(response.first as Map);
    }
    return <String, dynamic>{};
  }

  bool _isMissingRpc(PostgrestException error, String functionName) {
    final String message =
        '${error.code} ${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
            .toLowerCase();
    return message.contains(functionName) &&
        (message.contains('pgrst202') ||
            message.contains('42883') ||
            message.contains('function'));
  }
}
