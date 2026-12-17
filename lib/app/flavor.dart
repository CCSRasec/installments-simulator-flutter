import 'package:flutter/services.dart';

enum AppFlavor {
  dev,
  prod;

  /// No Android vale o `--flavor` do Gradle (exposto em `appFlavor`); no iOS,
  /// sem schemes por flavor, vale `--dart-define=APP_FLAVOR=...`.
  static AppFlavor resolve({
    required String? gradleFlavor,
    required String? dartDefine,
  }) {
    final raw = (gradleFlavor ?? dartDefine ?? '').trim().toLowerCase();
    return raw == 'prod' ? AppFlavor.prod : AppFlavor.dev;
  }

  static AppFlavor get current => resolve(
    gradleFlavor: appFlavor,
    dartDefine: const String.fromEnvironment('APP_FLAVOR'),
  );

  String get appTitle => switch (this) {
    dev => 'Parcelas Dev',
    prod => 'Parcelas',
  };

  /// Prefixo das chaves locais. No iOS os dois flavors dividem o mesmo
  /// bundle, então o prefixo é o que separa os dados.
  String get storageNamespace => switch (this) {
    dev => 'installments.dev',
    prod => 'installments',
  };
}
