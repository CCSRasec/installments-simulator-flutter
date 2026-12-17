import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/main_flow.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('simular, ver cronograma, comparar e restaurar do histórico', (
    tester,
  ) async {
    await runMainFlow(tester);
  });
}
