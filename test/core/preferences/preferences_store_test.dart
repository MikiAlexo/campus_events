import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_events_clubs/core/preferences/preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPreferencesStore', () {
    test('saves and reads strings and bools', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences = await SharedPreferences.getInstance();
      final SharedPreferencesStore store = SharedPreferencesStore(preferences);

      expect(store.getString('missing'), isNull);
      expect(store.getBool('missing'), isNull);

      expect(await store.setString('theme', 'dark'), isTrue);
      expect(await store.setBool('notifications', false), isTrue);

      expect(store.getString('theme'), equals('dark'));
      expect(store.getBool('notifications'), isFalse);
    });

    test('preferencesStoreProvider throws until it is overridden', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        () => container.read(preferencesStoreProvider),
        throwsA(
          predicate(
            (Object error) => error
                .toString()
                .contains('preferencesStoreProvider must be overridden'),
          ),
        ),
      );
    });
  });
}
