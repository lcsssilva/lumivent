import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/backend/command_result.dart';

void main() {
  test('ok carries an optional detail and stays ok when replaced', () {
    const ok = CommandResult.ok('setFansConfig');
    expect(ok.isOk, isTrue);
    expect(ok.error, isNull);
    expect(ok.message, isNull);
    expect(ok.detail, isNull);

    final withDetail = ok.withDetail('written');
    expect(withDetail.isOk, isTrue);
    expect(withDetail.command, 'setFansConfig');
    expect(withDetail.detail, 'written');
  });

  test('a failure keeps its error and message when detail is added', () {
    const failure = CommandResult.failure(
      'setLightingConfig',
      CommandError.rejected,
      message: 'range',
    );
    expect(failure.isOk, isFalse);
    final withDetail = failure.withDetail('min 10');
    expect(withDetail.isOk, isFalse);
    expect(withDetail.command, 'setLightingConfig');
    expect(withDetail.error, CommandError.rejected);
    expect(withDetail.message, 'range');
    expect(withDetail.detail, 'min 10');
  });
}
