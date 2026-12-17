import 'package:flutter_test/flutter_test.dart';
import 'package:installments/app/flavor.dart';

void main() {
  test('flavor do Gradle tem prioridade sobre o dart-define', () {
    expect(
      AppFlavor.resolve(gradleFlavor: 'prod', dartDefine: 'dev'),
      AppFlavor.prod,
    );
    expect(
      AppFlavor.resolve(gradleFlavor: 'dev', dartDefine: 'prod'),
      AppFlavor.dev,
    );
  });

  test('no iOS vale o dart-define, sem diferenciar caixa', () {
    expect(
      AppFlavor.resolve(gradleFlavor: null, dartDefine: ' PROD '),
      AppFlavor.prod,
    );
  });

  test('sem nada, ou valor desconhecido, cai em dev', () {
    expect(
      AppFlavor.resolve(gradleFlavor: null, dartDefine: ''),
      AppFlavor.dev,
    );
    expect(
      AppFlavor.resolve(gradleFlavor: null, dartDefine: 'staging'),
      AppFlavor.dev,
    );
  });

  test('dev e prod têm título e espaço de dados próprios', () {
    expect(AppFlavor.dev.appTitle, isNot(AppFlavor.prod.appTitle));
    expect(
      AppFlavor.dev.storageNamespace,
      isNot(AppFlavor.prod.storageNamespace),
    );
  });
}
