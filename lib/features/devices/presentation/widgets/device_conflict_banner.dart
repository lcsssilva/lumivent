import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

class DeviceConflictBanner extends StatelessWidget {
  const DeviceConflictBanner(this.programs, {super.key});
  final List<String> programs;

  @override
  Widget build(BuildContext context) {
    final s = context.strings.devices;
    return Container(
      margin: const EdgeInsets.only(bottom: WeSizes.unit * 1.5),
      padding: const EdgeInsets.all(WeSizes.unit * 1.5),
      decoration: BoxDecoration(
        color: context.colors.warn.withValues(alpha: .1),
        border: Border.all(color: context.colors.warn.withValues(alpha: .4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: context.colors.warn,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              s.conflicts(
                programs.join(s.joinedBy),
                plural: programs.length > 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
