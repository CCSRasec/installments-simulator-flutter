import 'package:installments/features/fees/domain/fee_table.dart';

abstract interface class FeeTableRepository {
  /// Tabela salva, ou a padrão se nada foi salvo ou o conteúdo está corrompido.
  Future<FeeTable> load();

  Future<void> save(FeeTable table);

  Future<void> reset();
}
