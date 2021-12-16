import 'package:backendless_sdk/backendless_sdk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Test Backendless', () {

    testWidgets('Create table', (tester) async {
      const text = 'some text';
      const field = 'foo';
      Map testObject = {};
      var _testTableDataStore = Backendless.data.of('TestTable');

      void _subscribeForObjectUpdate() {
        _testTableDataStore.rt().addUpdateListener(
                (response) {
                  expect(response[field], text);
                });
      }

      testObject[field] = text;
      _testTableDataStore.save(testObject).then((response) {
        _subscribeForObjectUpdate();
      });
    });
  });
}
