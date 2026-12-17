import 'dart:math' as math;

import 'package:installments/core/format/formatters.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:material_ui/material_ui.dart';

/// Barras agrupadas por quantidade de parcelas: total do comprador e líquido
/// do lojista. Desenhado à mão para não puxar uma biblioteca de gráficos por
/// causa de um único gráfico de barras.
class ComparisonChart extends StatelessWidget {
  const ComparisonChart({
    required this.results,
    required this.selectedInstallments,
    super.key,
  });

  final List<SimulationResult> results;
  final int selectedInstallments;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final buyerColor = scheme.primary;
    final merchantColor = scheme.tertiary;
    return Semantics(
      label: semanticsSummary(results),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            children: [
              _Legend(color: buyerColor, label: 'Total do comprador'),
              _Legend(color: merchantColor, label: 'Lojista recebe'),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            width: double.infinity,
            child: CustomPaint(
              painter: _BarsPainter(
                results: results,
                selectedInstallments: selectedInstallments,
                buyerColor: buyerColor,
                merchantColor: merchantColor,
                labelStyle: Theme.of(context).textTheme.labelSmall!,
                highlight: scheme.secondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String semanticsSummary(List<SimulationResult> results) {
    if (results.isEmpty) return 'Nenhuma opção de parcelamento disponível.';
    final best = results.reduce(
      (a, b) => b.merchantNet > a.merchantNet ? b : a,
    );
    final worst = results.reduce(
      (a, b) => b.merchantNet < a.merchantNet ? b : a,
    );
    return 'Gráfico de 1x a ${results.last.input.installments}x. '
        'Lojista recebe mais em ${best.input.installments}x, '
        '${AppFormat.money(best.merchantNet)}, e menos em '
        '${worst.input.installments}x, ${AppFormat.money(worst.merchantNet)}.';
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 6),
        Flexible(child: Text(label)),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.results,
    required this.selectedInstallments,
    required this.buyerColor,
    required this.merchantColor,
    required this.labelStyle,
    required this.highlight,
  });

  final List<SimulationResult> results;
  final int selectedInstallments;
  final Color buyerColor;
  final Color merchantColor;
  final TextStyle labelStyle;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (results.isEmpty) return;
    const labelHeight = 16.0;
    final chartHeight = size.height - labelHeight;
    final maxCents = results
        .map((r) => math.max(r.buyerTotal.cents, r.merchantNet.cents))
        .reduce(math.max);
    final slot = size.width / results.length;
    final barWidth = slot * 0.35;

    for (final (index, result) in results.indexed) {
      final left = index * slot;
      if (result.input.installments == selectedInstallments) {
        canvas.drawRect(
          Rect.fromLTWH(left, 0, slot, chartHeight),
          Paint()..color = highlight,
        );
      }
      _bar(
        canvas,
        left + slot * 0.12,
        barWidth,
        chartHeight,
        result.buyerTotal.cents / maxCents,
        buyerColor,
      );
      _bar(
        canvas,
        left + slot * 0.12 + barWidth,
        barWidth,
        chartHeight,
        result.merchantNet.cents / maxCents,
        merchantColor,
      );

      final label = TextPainter(
        text: TextSpan(text: '${result.input.installments}', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slot);
      label.paint(
        canvas,
        Offset(left + (slot - label.width) / 2, chartHeight + 2),
      );
    }
  }

  void _bar(
    Canvas canvas,
    double left,
    double width,
    double chartHeight,
    double ratio,
    Color color,
  ) {
    final height = chartHeight * ratio.clamp(0, 1);
    canvas.drawRect(
      Rect.fromLTWH(left, chartHeight - height, width, height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.results != results ||
      old.selectedInstallments != selectedInstallments ||
      old.buyerColor != buyerColor ||
      old.merchantColor != merchantColor;
}
