/// Profiles module: named snapshots of the fans and lighting configuration,
/// applied without touching the physical setup. Public API: other modules
/// import only this file.
library;

export 'application/profile.dart' show Profile;
export 'application/profiles_notifier.dart'
    show
        ProfilesNotifier,
        profilesClockProvider,
        profilesProvider,
        profilesRepositoryProvider;
export 'application/profiles_repository.dart' show ProfilesRepository;
export 'domain/profile_issue.dart' show ProfileIssue;
export 'domain/profile_name.dart'
    show maxProfileNameLength, maxProfiles, checkProfileName;
export 'presentation/views/profiles_view.dart' show ProfilesView;
