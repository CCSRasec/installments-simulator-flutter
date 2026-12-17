import 'package:material_ui/material_ui.dart';

/// Linha "rótulo ........ valor" lida como uma frase só pelo leitor de tela.
class ValueRow extends StatelessWidget {
  const ValueRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    super.key,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = emphasize
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyLarge;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            Text(value, style: valueStyle),
          ],
        ),
      ),
    );
  }
}
