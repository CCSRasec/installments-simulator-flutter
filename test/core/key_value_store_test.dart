import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/storage/key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('lê, grava e apaga com o prefixo do flavor', () async {
    final preferences = SharedPreferencesAsync();
    final store = SharedPreferencesStore(preferences, namespace: 'app.dev');

    expect(await store.read('k'), isNull);
    await store.write('k', 'v');
    expect(await store.read('k'), 'v');
    expect(await preferences.getString('app.dev.k'), 'v');

    await store.remove('k');
    expect(await store.read('k'), isNull);
  });

  test('flavors diferentes não enxergam os dados um do outro', () async {
    final preferences = SharedPreferencesAsync();
    final dev = SharedPreferencesStore(preferences, namespace: 'app.dev');
    final prod = SharedPreferencesStore(preferences, namespace: 'app');
    await dev.write('k', 'dev');
    expect(await prod.read('k'), isNull);
  });
}
