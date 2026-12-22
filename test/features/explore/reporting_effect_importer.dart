import 'package:lumivent/features/lighting/domain/effect_import/effect_importer.dart';
import 'package:lumivent/features/lighting/domain/effect_import/import_report.dart';

/// Every import succeeds with [report] and records what was asked.
class ReportingEffectImporter implements EffectImporter {
  ReportingEffectImporter(this.report);

  final ImportReport report;
  final requested = <String>[];

  @override
  Future<ImportReport> importPaths(List<String> paths) async {
    requested.addAll(paths);
    return report;
  }

  @override
  Future<ImportReport> importWindowsCache(String folder) async {
    requested.add(folder);
    return report;
  }
}
