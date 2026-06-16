import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class StorageService extends GetxService {
  late final GetStorage _storage;

  /// Initializes the local key-value and box storage engines.
  Future<StorageService> init() async {
    await GetStorage.init();
    await Hive.initFlutter();
    _storage = GetStorage();
    return this;
  }

  /// Stores a value for the provided key.
  Future<void> write(String key, String value) async {
    await _storage.write(key, value);
  }

  /// Reads a value for the provided key.
  String? read(String key) {
    final Object? value = _storage.read(key);
    return value is String ? value : null;
  }

  /// Deletes a single stored key.
  Future<void> remove(String key) async {
    await _storage.remove(key);
  }
}
