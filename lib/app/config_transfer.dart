// Export/import of the whole configuration (plan §4.2, item 5).
//
// The file is the `config.json` itself: every module section plus `version`.
// Import keeps only the module sections it knows, writes them in one go after
// a backup of the current file, and the caller reloads the modules so the
// change applies without restarting the app.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n/app_strings.dart';
import '../core/persistence/config_store.dart';
import '../features/alerts/alerts.dart';
import '../features/fans/fans.dart';
import '../features/lighting/lighting.dart';
import '../features/profiles/profiles.dart';
import '../features/preferences/preferences.dart';

/// Module sections an import may replace.
const transferableSections = [
  'preferences',
  'lighting',
  'fans',
  'alerts',
  'profiles',
];

/// Suffix of the copy of `config.json` taken before an import.
const importBackupSuffix = 'before-import';

/// Default name of an exported file.
const exportFileName = 'lumivent-config.json';

/// Largest file an import reads. A real configuration is a few kilobytes;
/// the cap stops a wrong pick from being loaded whole into memory.
const maxImportMegabytes = 16;
const maxImportBytes = maxImportMegabytes * 1024 * 1024;

/// Reads an import file from [bytes] as UTF-8, stopping as soon as it exceeds
/// [maxImportBytes].
///
/// Throws [FormatException] (message in [strings]) when the file is too large
/// or is not valid UTF-8, the same way [importableSections] reports bad JSON.
Future<String> readImportText(
  Stream<List<int>> bytes, {
  AppStrings strings = AppStrings.en,
}) async {
  final buffer = BytesBuilder(copy: false);
  await for (final chunk in bytes) {
    if (buffer.length + chunk.length > maxImportBytes) {
      throw FormatException(strings.shell.fileTooLarge(maxImportMegabytes));
    }
    buffer.add(chunk);
  }
  try {
    return utf8.decode(buffer.takeBytes());
  } on FormatException {
    throw FormatException(strings.shell.invalidJson);
  }
}

/// The configuration as exported (pretty JSON).
String exportConfig(ConfigStore store) =>
    const JsonEncoder.withIndent('  ').convert(store.snapshot());

/// Module sections of an exported file.
///
/// Throws [FormatException] (message in [strings]) when [text] is not a JSON
/// object, comes from a newer schema, or carries no known section.
JsonMap importableSections(String text, {AppStrings strings = AppStrings.en}) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    throw FormatException(strings.shell.invalidJson);
  }
  if (json is! JsonMap) {
    throw FormatException(strings.shell.notAppConfig);
  }
  final version = json['version'];
  if (version is num && version > ConfigStore.schemaVersion) {
    throw FormatException(strings.shell.newerVersion);
  }
  final sections = <String, Object?>{
    for (final name in transferableSections)
      if (json[name] is JsonMap) name: json[name],
  };
  if (sections.isEmpty) {
    throw FormatException(strings.shell.noKnownSections);
  }
  return sections;
}

/// Imports [text] into [store] (backup first). Returns the imported section
/// names; the caller reloads those modules.
Future<List<String>> importConfig(
  ConfigStore store,
  String text, {
  AppStrings strings = AppStrings.en,
}) async {
  final sections = importableSections(text, strings: strings);
  await store.replaceSections(sections, backupSuffix: importBackupSuffix);
  return sections.keys.toList();
}

/// Applies an imported configuration and reloads the modules whose section it
/// replaced. The widget layer only picks the file and reports the result.
class ConfigTransfer {
  ConfigTransfer(this._ref);

  final Ref _ref;

  /// Path of the copy taken before the last import (shown to the user).
  String get backupPath =>
      '${_ref.read(configStoreProvider).file.path}.$importBackupSuffix';

  /// Imports [text] and returns the module sections it replaced.
  ///
  /// Reloading a module resends its configuration to the engine, so an import
  /// applies without restarting the app.
  Future<List<String>> importText(
    String text, {
    AppStrings strings = AppStrings.en,
  }) async {
    final sections = await importConfig(
      _ref.read(configStoreProvider),
      text,
      strings: strings,
    );
    if (sections.contains('preferences')) {
      _ref.read(preferencesProvider.notifier).reload();
    }
    if (sections.contains('lighting')) {
      _ref.read(lightingProvider.notifier).reload();
    }
    if (sections.contains('fans')) {
      _ref.read(fansProvider.notifier).reload();
    }
    if (sections.contains('alerts')) {
      _ref.read(alertsProvider.notifier).reload();
    }
    if (sections.contains('profiles')) {
      _ref.read(profilesProvider.notifier).reload();
    }
    return sections;
  }
}

final configTransferProvider = Provider<ConfigTransfer>(ConfigTransfer.new);
