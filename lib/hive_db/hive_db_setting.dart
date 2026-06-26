import 'package:hive_flutter/adapters.dart';

class HiveDBSetting {
  static Box? _box;

  static const String _boxName = 'setting_app';
  static const String _fallbackBoxName = 'settings';
  static const String _keyLicenseID = 'licenseID';
  static const String _keyURI = 'uri';
  static const String _keyIrisUrl = 'irisUrl';
  static const String _keyIrisApi = 'irisApi';
  static const List<String> _keepKeys = [
    _keyURI,
    _keyLicenseID,
    _keyIrisUrl,
    _keyIrisApi,
  ];

  static Future<void> init() async {
    try {
      _box = await Hive.openBox(_boxName);
      await _pruneUnknownKeys();
    } catch (e) {
      print('Hive open error: $e');
      _box = await Hive.openBox(_fallbackBoxName);
    }
  }

  static Future<void> _pruneUnknownKeys() async {
    final keysToDelete = _box!.keys
        .where((k) => !_keepKeys.contains(k))
        .toList();

    for (final key in keysToDelete) {
      await _box!.delete(key);
    }

    print('Pruned ${keysToDelete.length} key(s)');
  }

  // --- License ID ---

  static Future<void> setLicenseID(String licenseID) async =>
      _box?.put(_keyLicenseID, licenseID);

  static String? getLicenseID() => _box?.get(_keyLicenseID);

  // --- URI ---

  static Future<void> setURI(String uri) async =>
      _box?.put(_keyURI, uri);

  static String? getURI() => _box?.get(_keyURI);

  // --- Iris ---

  static Future<void> setIrisUrl(String url) async =>
      _box?.put(_keyIrisUrl, url);

  static String? getIrisUrl() => _box?.get(_keyIrisUrl);

  static Future<void> setIrisApi(String api) async =>
      _box?.put(_keyIrisApi, api);

  static String? getIrisApi() => _box?.get(_keyIrisApi);

  // --- Lifecycle ---

  static Future<void>? close() => _box?.close();
}