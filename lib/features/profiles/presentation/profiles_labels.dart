// Text of the profile name issues.

import '../../../core/i18n/app_strings.dart';
import '../domain/profile_issue.dart';
import '../domain/profile_name.dart';

String profileIssueLabel(ProfileIssue issue, AppStrings strings) =>
    switch (issue) {
      ProfileIssue.empty => strings.profiles.nameEmpty,
      ProfileIssue.tooLong => strings.profiles.nameTooLong(
        maxProfileNameLength,
      ),
      ProfileIssue.duplicate => strings.profiles.nameDuplicate,
      ProfileIssue.limitReached => strings.profiles.limitReached(maxProfiles),
    };
