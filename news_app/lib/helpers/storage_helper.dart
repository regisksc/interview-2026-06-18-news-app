import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageHelper {
  final FlutterSecureStorage storage;
  StorageHelper(this.storage);

  static const knownKey = 'articles';

  Future<List<Map<String, dynamic>>?> getAll({required String key}) async {
    if (await storage.containsKey(key: key)) {
      final object = await storage.read(key: key);
      return const JsonDecoder().convert(object!);
    }
    return null;
  }

  void save(String input) {
    storage.write(key: StorageHelper.knownKey, value: input);
  }
}
