import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/we_sizes.dart';

/// Speed of the fixed preset (0–100 %, step 1), the keyboard and pointer
/// control beside the chart.
class FanFixedSpeedSlider extends StatelessWidget {
  const FanFixedSpeedSlider({
    super.key,
    required this.label,
    required this.percent,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double percent;

  /// `null` turns the slider off.
  final ValueChanged<double>? onChanged;
  final VoidCallback onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final value = '${percent.round()} %';
    return Row(
      children: [
        Text(label, style: style),
        const SizedBox(width: WeSizes.unit),
        Expanded(
          child: SliderTheme(
            // One division per percent would draw a hundred tick marks.
            data: SliderTheme.of(context)
                .copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
            child: Slider(
              value: percent.clamp(0, 100),
              max: 100,
              divisions: 100,
              label: value,
              semanticFormatterCallback: (v) => '$label: ${v.round()} %',
              onChanged: onChanged,
              onChangeEnd: (_) => onChangeEnd(),
            ),
          ),
        ),
        const SizedBox(width: WeSizes.unit),
        Text(
          value,
          style: style?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
