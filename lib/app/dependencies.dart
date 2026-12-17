import 'package:installments/app/flavor.dart';
import 'package:installments/core/platform/native_share.dart';
import 'package:installments/core/storage/key_value_store.dart';
import 'package:installments/core/time/clock.dart';
import 'package:installments/features/fees/data/local_fee_table_repository.dart';
import 'package:installments/features/fees/domain/fee_table_repository.dart';
import 'package:installments/features/history/data/local_history_repository.dart';
import 'package:installments/features/history/domain/history_repository.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: o único lugar que conhece as implementações concretas.
final class AppDependencies {
  const AppDependencies({
    required this.flavor,
    required this.feeTables,
    required this.history,
    required this.share,
    required this.clock,
    this.simulator = const Simulator(),
  });

  factory AppDependencies.production(AppFlavor flavor) {
    final store = SharedPreferencesStore(
      SharedPreferencesAsync(),
      namespace: flavor.storageNamespace,
    );
    return AppDependencies(
      flavor: flavor,
      feeTables: LocalFeeTableRepository(store),
      history: LocalHistoryRepository(store),
      share: MethodChannelNativeShare(),
      clock: systemClock,
    );
  }

  final AppFlavor flavor;
  final FeeTableRepository feeTables;
  final HistoryRepository history;
  final NativeShare share;
  final Clock clock;
  final Simulator simulator;
}
