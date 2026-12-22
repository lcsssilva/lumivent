import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/status_tone.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_dot.dart';
import '../../domain/device.dart';
import '../device_status_ui.dart';
import '../../domain/device_snapshot.dart';
import '../../../../core/ui/we_sizes.dart';

/// Compact device status (sidebar footer).
class DeviceSummary extends StatelessWidget {
  const DeviceSummary({
    super.key,
    required this.snapshot,
    this.lostDevices = const {},
  });

  /// Last detection, `null` while the first scan runs.
  final DeviceSnapshot? snapshot;

  /// Ids of the devices that disappeared during this session.
  final Set<String> lostDevices;

  @override
  Widget build(BuildContext context) {
    final snap = snapshot;
    final strings = context.strings;
    final s = strings.devices;
    final rows = <(String, DeviceStatus?, bool)>[];
    if (snap == null) {
      rows.add((strings.shell.detecting, null, false));
    } else {
      for (final kind in DeviceKind.values) {
        final list = snap.ofKind(kind).toList();
        if (list.isEmpty) continue;
        final worst = worstDevice(list, lostDevices);
        rows.add((_kindLabel(kind, list.length), worst.status, worst.lost));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WeSizes.unit * 1.5,
            0,
            WeSizes.unit * 1.5,
            WeSizes.unit,
          ),
          child: Text(
            s.devicesHeader,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: context.colors.muted,
              fontWeight: FontWeight.w600,
              letterSpacing: .8,
            ),
          ),
        ),
        for (final (label, status, lost) in rows)
          _row(context, label, status, lost),
      ],
    );
  }

  /// A device that is fine shows a dot; a problem adds the icon of its tone,
  /// so color is never the only signal.
  Widget _row(
    BuildContext context,
    String label,
    DeviceStatus? status,
    bool lost,
  ) {
    final strings = context.strings;
    final colors = context.colors;
    final tone = status?.tone(lost: lost);
    final color = tone?.color(colors) ?? colors.muted;
    final state = status?.label(strings, lost: lost);
    return Semantics(
      label: state == null ? label : '$label: $state',
      excludeSemantics: true,
      child: Tooltip(
        message: state ?? '',
        waitDuration: const Duration(milliseconds: 400),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: WeSizes.unit * 1.5,
            vertical: WeSizes.unit / 2,
          ),
          child: Row(
            children: [
              SizedBox(
                width: WeSizes.iconSmall,
                child: Center(
                  child: tone == null || tone == StatusTone.ok
                      ? StatusDot(color)
                      : Icon(tone.icon, size: WeSizes.iconSmall, color: color),
                ),
              ),
              const SizedBox(width: WeSizes.unit / 2),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _kindLabel(DeviceKind kind, int count) => switch (kind) {
    DeviceKind.fans => 'AL V2',
    DeviceKind.motherboard => 'ITE 5702',
    DeviceKind.memory => count > 1 ? 'RAM ×$count' : 'RAM',
    DeviceKind.gpu => 'GPU',
  };
}
