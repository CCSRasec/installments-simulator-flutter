import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installments/core/time/clock.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/history/domain/history_repository.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();
}

final class HistoryLoading extends HistoryState {
  const HistoryLoading();
  @override
  List<Object?> get props => const [];
}

final class HistoryLoaded extends HistoryState {
  const HistoryLoaded(this.entries, {this.lastWriteFailed = false});

  final List<HistoryEntry> entries;
  final bool lastWriteFailed;

  @override
  List<Object?> get props => [entries, lastWriteFailed];
}

final class HistoryFailure extends HistoryState {
  const HistoryFailure();
  @override
  List<Object?> get props => const [];
}

final class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({required this._repository, required this._clock})
    : super(const HistoryLoading());

  final HistoryRepository _repository;
  final Clock _clock;

  Future<void> load() async {
    emit(const HistoryLoading());
    try {
      emit(HistoryLoaded(await _repository.load()));
    } on Object {
      emit(const HistoryFailure());
    }
  }

  Future<void> record(SimulationResult result) async {
    final entry = HistoryEntry.fromResult(result, _clock());
    try {
      emit(HistoryLoaded(await _repository.add(entry)));
    } on Object {
      emit(HistoryLoaded(_currentEntries, lastWriteFailed: true));
    }
  }

  Future<void> clear() async {
    try {
      await _repository.clear();
      emit(const HistoryLoaded([]));
    } on Object {
      emit(HistoryLoaded(_currentEntries, lastWriteFailed: true));
    }
  }

  List<HistoryEntry> get _currentEntries => switch (state) {
    HistoryLoaded(:final entries) => entries,
    HistoryLoading() || HistoryFailure() => const [],
  };
}
