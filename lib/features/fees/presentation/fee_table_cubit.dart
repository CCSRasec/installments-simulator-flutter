import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/fees/domain/fee_table_repository.dart';

sealed class FeeTableState extends Equatable {
  const FeeTableState();
}

final class FeeTableLoading extends FeeTableState {
  const FeeTableLoading();
  @override
  List<Object?> get props => const [];
}

enum FeeSaveStatus { idle, saving, saved, failed }

final class FeeTableReady extends FeeTableState {
  const FeeTableReady(this.table, {this.saveStatus = FeeSaveStatus.idle});

  final FeeTable table;
  final FeeSaveStatus saveStatus;

  bool get isDefault => table == FeeTable.standard;

  @override
  List<Object?> get props => [table, saveStatus];
}

final class FeeTableCubit extends Cubit<FeeTableState> {
  FeeTableCubit(this._repository) : super(const FeeTableLoading());

  final FeeTableRepository _repository;

  /// Leitura que falha não trava o app: simula com a tabela padrão.
  Future<void> load() async {
    try {
      emit(FeeTableReady(await _repository.load()));
    } on Object {
      emit(const FeeTableReady(FeeTable.standard));
    }
  }

  Future<void> save(FeeTable table) async {
    if (table.firstInvalidField() != null) return;
    final previous = state;
    emit(FeeTableReady(table, saveStatus: FeeSaveStatus.saving));
    try {
      await _repository.save(table);
      emit(FeeTableReady(table, saveStatus: FeeSaveStatus.saved));
    } on Object {
      final kept = previous is FeeTableReady
          ? previous.table
          : FeeTable.standard;
      emit(FeeTableReady(kept, saveStatus: FeeSaveStatus.failed));
    }
  }

  Future<void> reset() async {
    try {
      await _repository.reset();
      emit(
        const FeeTableReady(FeeTable.standard, saveStatus: FeeSaveStatus.saved),
      );
    } on Object {
      final current = state;
      if (current is FeeTableReady) {
        emit(FeeTableReady(current.table, saveStatus: FeeSaveStatus.failed));
      }
    }
  }
}
