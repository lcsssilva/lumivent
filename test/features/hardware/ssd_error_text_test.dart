import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/hardware/presentation/ssd_error_text.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  final en = AppStrings.en;
  final pt = AppStrings.pt;

  test('each error kind maps to its catalog sentence', () {
    expect(
      ssdErrorText(const SsdSmartError(SsdErrorKind.helperMissing), en),
      en.monitoring.ssdHelperMissing,
    );
    expect(
      ssdErrorText(
        const SsdSmartError(SsdErrorKind.helperFailed, message: 'boom'),
        en,
      ),
      en.monitoring.ssdHelperFailed('boom'),
    );
    expect(
      ssdErrorText(
        const SsdSmartError(
          SsdErrorKind.helperExit,
          exitCode: 7,
          stderr: 'denied',
        ),
        en,
      ),
      en.monitoring.ssdHelperExit(7, 'denied'),
    );
    expect(
      ssdErrorText(const SsdSmartError(SsdErrorKind.invalidResponse), en),
      en.monitoring.ssdInvalidResponse,
    );
    expect(
      ssdErrorText(
        const SsdSmartError(SsdErrorKind.device, message: 'no device'),
        en,
      ),
      'no device',
    );
    expect(ssdErrorText(const SsdSmartError(SsdErrorKind.device), en), '');
  });

  test('missing optional fields become empty defaults', () {
    expect(
      ssdErrorText(const SsdSmartError(SsdErrorKind.helperFailed), en),
      en.monitoring.ssdHelperFailed(''),
    );
    expect(
      ssdErrorText(const SsdSmartError(SsdErrorKind.helperExit), en),
      en.monitoring.ssdHelperExit(0, ''),
    );
  });

  test('the sentence follows the requested language', () {
    expect(
      ssdErrorText(const SsdSmartError(SsdErrorKind.helperMissing), pt),
      pt.monitoring.ssdHelperMissing,
    );
  });
}
