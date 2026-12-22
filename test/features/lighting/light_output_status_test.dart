import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/application/status/light_output_delivery.dart';
import 'package:lumivent/features/lighting/application/status/light_output_state.dart';
import 'package:lumivent/features/lighting/application/status/light_output_status.dart';

void main() {
  test('statuses with the same fields and args are equal', () {
    const a = LightOutputStatus(
      LightOutputState.unavailable,
      issue: LightOutputIssue.blocked,
      args: ['busy', 'retry'],
      delivery: LightOutputDelivery.sent,
    );
    final b = LightOutputStatus(
      LightOutputState.unavailable,
      issue: LightOutputIssue.blocked,
      args: ['busy', 'retry'],
      delivery: LightOutputDelivery.sent,
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('statuses differ by state, issue, delivery, or args', () {
    const base = LightOutputStatus(
      LightOutputState.unavailable,
      issue: LightOutputIssue.blocked,
      args: ['a'],
    );

    expect(base, isNot(const LightOutputStatus(LightOutputState.ok)));
    expect(
      base,
      isNot(
        const LightOutputStatus(
          LightOutputState.unavailable,
          issue: LightOutputIssue.ite,
          args: ['a'],
        ),
      ),
    );
    expect(
      base,
      isNot(
        const LightOutputStatus(
          LightOutputState.unavailable,
          issue: LightOutputIssue.blocked,
          args: ['a'],
          delivery: LightOutputDelivery.sent,
        ),
      ),
    );
    expect(
      base,
      isNot(
        const LightOutputStatus(
          LightOutputState.unavailable,
          issue: LightOutputIssue.blocked,
          args: ['b'],
        ),
      ),
    );
  });
}
