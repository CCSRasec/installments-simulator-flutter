import 'package:flutter/widgets.dart';
import 'package:installments/app/app.dart';
import 'package:installments/app/dependencies.dart';
import 'package:installments/app/flavor.dart';
import 'package:installments/core/format/formatters.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(AppFormat.locale);
  runApp(
    InstallmentsApp(
      dependencies: AppDependencies.production(AppFlavor.current),
    ),
  );
}
