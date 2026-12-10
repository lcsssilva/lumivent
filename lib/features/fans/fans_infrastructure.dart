/// Composition-facing API of the fans feature: its module, which wires the
/// implementations. Imported only from `lib/app/`, `lib/main.dart`, and other
/// features' `infrastructure/` and module files; never from `domain/`,
/// `application/`, or `presentation/`.
library;

export 'fans_module.dart' show FansModule;
