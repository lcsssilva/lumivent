import '../../core/backend/lighting_telemetry.dart';
import '../../core/backend/rgb_device_status.dart';
import '../../core/backend/rgb_loop_stats.dart';
import '../../core/backend/rgb_output_family.dart';
import '../../features/lighting/lighting.dart';

// The only place where lighting telemetry (`core/backend`) and the lighting
// events meet. The enums exist on both sides (`core/` cannot import features);
// the exhaustive switches fail to compile when one side gains a value.

RgbOutputState rgbOutputStateOf(LightOutputState state) => switch (state) {
  LightOutputState.ok => RgbOutputState.ok,
  LightOutputState.unavailable => RgbOutputState.unavailable,
  LightOutputState.unsupported => RgbOutputState.unsupported,
};

LightOutputState lightOutputStateOf(RgbOutputState state) => switch (state) {
  RgbOutputState.ok => LightOutputState.ok,
  RgbOutputState.unavailable => LightOutputState.unavailable,
  RgbOutputState.unsupported => LightOutputState.unsupported,
};

RgbDelivery rgbDeliveryOf(LightOutputDelivery delivery) => switch (delivery) {
  LightOutputDelivery.pending => RgbDelivery.pending,
  LightOutputDelivery.sent => RgbDelivery.sent,
};

LightOutputDelivery lightOutputDeliveryOf(RgbDelivery delivery) =>
    switch (delivery) {
      RgbDelivery.pending => LightOutputDelivery.pending,
      RgbDelivery.sent => LightOutputDelivery.sent,
    };

RgbOutputIssue rgbOutputIssueOf(LightOutputIssue issue) => switch (issue) {
  LightOutputIssue.unsupported => RgbOutputIssue.unsupported,
  LightOutputIssue.hub => RgbOutputIssue.hub,
  LightOutputIssue.ite => RgbOutputIssue.ite,
  LightOutputIssue.gpu => RgbOutputIssue.gpu,
  LightOutputIssue.ram => RgbOutputIssue.ram,
  LightOutputIssue.blocked => RgbOutputIssue.blocked,
};

LightOutputIssue lightOutputIssueOf(RgbOutputIssue issue) => switch (issue) {
  RgbOutputIssue.unsupported => LightOutputIssue.unsupported,
  RgbOutputIssue.hub => LightOutputIssue.hub,
  RgbOutputIssue.ite => LightOutputIssue.ite,
  RgbOutputIssue.gpu => LightOutputIssue.gpu,
  RgbOutputIssue.ram => LightOutputIssue.ram,
  RgbOutputIssue.blocked => LightOutputIssue.blocked,
};

RgbOutputFamily rgbOutputFamilyOf(OutputFamily family) => switch (family) {
  OutputFamily.fans => RgbOutputFamily.fans,
  OutputFamily.ite => RgbOutputFamily.ite,
  OutputFamily.ram => RgbOutputFamily.ram,
  OutputFamily.gpu => RgbOutputFamily.gpu,
};

OutputFamily outputFamilyOf(RgbOutputFamily family) => switch (family) {
  RgbOutputFamily.fans => OutputFamily.fans,
  RgbOutputFamily.ite => OutputFamily.ite,
  RgbOutputFamily.ram => OutputFamily.ram,
  RgbOutputFamily.gpu => OutputFamily.gpu,
};

/// The `LightingStatus` event for [telemetry].
///
/// A device id this build does not know is skipped: the UI has no row for it.
LightingStatus lightingStatusFrom(LightingTelemetry telemetry) {
  final devices = <LightDeviceId, LightOutputStatus>{};
  for (final status in telemetry.devices) {
    final id = LightDeviceId.values
        .where((d) => d.name == status.device)
        .firstOrNull;
    if (id == null) continue;
    final issue = status.issue;
    devices[id] = LightOutputStatus(
      lightOutputStateOf(status.state),
      issue: issue == null ? null : lightOutputIssueOf(issue),
      args: status.args,
      delivery: lightOutputDeliveryOf(status.delivery),
    );
  }
  return LightingStatus(
    devices,
    fps: telemetry.fps,
    loops: {
      for (final loop in telemetry.loops)
        outputFamilyOf(loop.family): LoopStats(
          fps: loop.fps,
          sendMs: loop.sendMs,
        ),
    },
  );
}

/// The transport telemetry of a `LightingStatus` event.
LightingTelemetry lightingTelemetryOf(LightingStatus status) =>
    LightingTelemetry(
      fps: status.fps,
      devices: [
        for (final MapEntry(:key, :value) in status.devices.entries)
          RgbDeviceStatus(
            device: key.name,
            state: rgbOutputStateOf(value.state),
            issue: value.issue == null ? null : rgbOutputIssueOf(value.issue!),
            args: value.args,
            delivery: rgbDeliveryOf(value.delivery),
          ),
      ],
      loops: [
        for (final MapEntry(:key, :value) in status.loops.entries)
          RgbLoopStats(
            family: rgbOutputFamilyOf(key),
            fps: value.fps,
            sendMs: value.sendMs,
          ),
      ],
    );
