import 'package:shared_preferences/shared_preferences.dart';

/// O pouco de `shared_preferences` que o app usa, atrás de um contrato que os
/// testes trocam por memória.
abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

final class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._preferences, {required String namespace})
    : _prefix = '$namespace.';

  final SharedPreferencesAsync _preferences;
  final String _prefix;

  @override
  Future<String?> read(String key) => _preferences.getString('$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString('$_prefix$key', value);

  @override
  Future<void> remove(String key) => _preferences.remove('$_prefix$key');
}
