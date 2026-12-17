import 'dart:io';

/// Resume `coverage/lcov.info` por camada, grava `coverage/summary.md` e
/// falha se a cobertura de domínio + cubits ficar abaixo do mínimo.
///
/// Uso: dart run tool/coverage_report.dart [mínimo=90]
void main(List<String> args) {
  final minimum = args.isEmpty ? 90.0 : double.parse(args.first);
  final lcov = File('coverage/lcov.info');
  if (!lcov.existsSync()) {
    stderr.writeln(
      'coverage/lcov.info não encontrado: rode flutter test --coverage',
    );
    exit(2);
  }

  final perFile = <String, ({int hit, int found})>{};
  String? file;
  for (final line in lcov.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      file = line.substring(3);
      perFile[file] = (hit: 0, found: 0);
    } else if (line.startsWith('DA:') && file != null) {
      final hits = int.parse(line.split(',')[1]);
      final current = perFile[file]!;
      perFile[file] = (
        hit: current.hit + (hits > 0 ? 1 : 0),
        found: current.found + 1,
      );
    }
  }

  bool isCubit(String f) => f.endsWith('_cubit.dart');
  bool isDomain(String f) =>
      f.contains('/domain/') || f.contains('/core/money/');
  final layers = <String, bool Function(String)>{
    'Domínio (regras e dinheiro)': isDomain,
    'Cubits': isCubit,
    'Domínio + Cubits': (f) => isDomain(f) || isCubit(f),
    'Dados': (f) => f.contains('/data/') || f.contains('/core/storage/'),
    'Apresentação (widgets)': (f) =>
        f.contains('/presentation/') && !isCubit(f),
    'Total': (_) => true,
  };

  final report = StringBuffer()
    ..writeln('# Cobertura')
    ..writeln()
    ..writeln('| Camada | Linhas | % |')
    ..writeln('|---|---|---|');
  var gate = 0.0;
  for (final MapEntry(key: name, value: matches) in layers.entries) {
    var hit = 0;
    var found = 0;
    for (final MapEntry(key: path, value: counts) in perFile.entries) {
      if (!matches(path)) continue;
      hit += counts.hit;
      found += counts.found;
    }
    final percent = found == 0 ? 0.0 : 100 * hit / found;
    if (name == 'Domínio + Cubits') gate = percent;
    report.writeln('| $name | $hit/$found | ${percent.toStringAsFixed(1)} |');
  }

  File('coverage/summary.md').writeAsStringSync(report.toString());
  stdout.write(report);
  if (gate < minimum) {
    stderr.writeln(
      'Domínio + Cubits em ${gate.toStringAsFixed(1)}%, abaixo de $minimum%',
    );
    exit(1);
  }
}
