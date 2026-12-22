import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/alerts/domain/alert_threshold.dart';
import 'package:lumivent/features/alerts/domain/alerts_config.dart';
import 'package:lumivent/features/alerts/infrastructure/alerts_codec.dart';

void main() {
  test('defaults decode from an empty section', () {
    expect(decodeAlerts(const {}), const AlertsConfig());
  });

  test('a full settings object round-trips', () {
    const config = AlertsConfig(
      enabled: false,
      notifications: false,
      cpu: AlertThreshold(celsius: 88),
      gpu: AlertThreshold(enabled: false, celsius: 100),
      ssd: AlertThreshold(celsius: 70),
      fanAlerts: false,
      deviceAlerts: false,
      ssdHealthAlerts: true,
    );
    final encoded = encodeAlerts(config);
    expect(encoded['enabled'], false);
    expect(encoded['notifications'], false);
    expect(encoded['cpu'], {'enabled': true, 'celsius': 88.0});
    expect(encoded['gpu'], {'enabled': false, 'celsius': 100.0});
    expect(encoded['fanAlerts'], false);
    expect(decodeAlerts(encoded), config);
  });

  test('wrongly typed keys fall back field by field', () {
    final decoded = decodeAlerts(const {
      'enabled': 'no',
      'notifications': 3,
      'fanAlerts': null,
      'deviceAlerts': false,
      'ssdHealthAlerts': 'off',
      'cpu': 'hot',
      'gpu': {'enabled': 1, 'celsius': 'very'},
      'ssd': {'enabled': false, 'celsius': null},
      'unknown': {'ignored': true},
    });
    const defaults = AlertsConfig();
    expect(decoded.enabled, defaults.enabled);
    expect(decoded.notifications, defaults.notifications);
    expect(decoded.fanAlerts, defaults.fanAlerts);
    expect(decoded.deviceAlerts, isFalse);
    expect(decoded.ssdHealthAlerts, defaults.ssdHealthAlerts);
    expect(decoded.cpu, defaults.cpu);
    expect(decoded.gpu, defaults.gpu);
    expect(decoded.ssd.enabled, isFalse);
    expect(decoded.ssd.celsius, defaults.ssd.celsius);
  });

  test('thresholds outside the allowed range are clamped', () {
    final low = decodeAlerts(const {
      'cpu': {'celsius': 10},
      'gpu': {'celsius': 300},
      'ssd': {'celsius': -50},
    });
    expect(low.cpu.celsius, 60);
    expect(low.gpu.celsius, 125);
    expect(low.ssd.celsius, 50);

    final high = decodeAlerts(const {
      'cpu': {'celsius': 500},
      'gpu': {'celsius': 10},
      'ssd': {'celsius': 900},
    });
    expect(high.cpu.celsius, 110);
    expect(high.gpu.celsius, 70);
    expect(high.ssd.celsius, 90);
  });

  test('non-finite limits fall back to the default of the kind', () {
    final nan = decodeAlerts(const {
      'cpu': {'celsius': double.nan},
      'gpu': {'celsius': double.infinity},
      'ssd': {'celsius': double.negativeInfinity},
    });
    expect(nan, const AlertsConfig());
    expect(AlertsConfig.clampCelsius(AlertKind.cpuTemperature, double.nan), 95);
  });
}
