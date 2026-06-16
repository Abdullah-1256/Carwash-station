part of 'profile_provider.dart';

bool _isMissingTable(PostgrestException error, String table) {
  final String message =
      '${error.code} ${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
          .toLowerCase();
  return message.contains(table) &&
      (message.contains('pgrst205') ||
          message.contains('42p01') ||
          message.contains('schema cache'));
}

String _requireCurrentUserId(User? user) {
  final String userId = user?.id ?? '';
  if (userId.isEmpty) {
    throw StateError(AppStrings.genericError);
  }
  return userId;
}

List<Map<String, dynamic>> _responseRows(Object? data) {
  if (data is List) {
    return data
        .whereType<Map>()
        .map((Map row) => Map<String, dynamic>.from(row))
        .toList();
  }
  if (data is Map) {
    return <Map<String, dynamic>>[Map<String, dynamic>.from(data)];
  }
  return <Map<String, dynamic>>[];
}
