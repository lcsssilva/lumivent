/// Composition-facing API of lighting: its module, the HTML effect worker
/// isolate entry, and the JSON codec of its configuration (shared with the
/// profiles feature). Imported only from other features' `infrastructure/`
/// and module files, from `lib/app/`, and from `lib/main.dart`; never from
/// `domain/`, `application/`, or `presentation/`.
library;

export 'lighting_module.dart';
export 'infrastructure/html_effects/effect_worker.dart'
    show runHtmlEffectWorker;
export 'infrastructure/lighting_codec.dart'
    show decodeLightingConfig, encodeLightingConfig;
