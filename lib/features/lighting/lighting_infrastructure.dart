/// Composition-facing API of lighting: its module and the HTML effect worker
/// isolate entry. Imported only from other features' `infrastructure/` and
/// and module files, from `lib/app/`, and from `lib/main.dart`; never from
/// `domain/`, `application/`, or `presentation/`.
library;

export 'lighting_module.dart';
export 'infrastructure/html_effects/effect_worker.dart'
    show runHtmlEffectWorker;
