import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/alerts/domain/desktop_notification.dart';
import 'package:lumivent/features/alerts/domain/notification_urgency.dart';
import 'package:lumivent/features/alerts/infrastructure/dbus_desktop_notifier.dart';

import 'fake_notification_bus.dart';
import 'throwing_close_bus.dart';

void main() {
  const notification = DesktopNotification(
    title: 'CPU temperature high',
    body: 'The CPU is at 97 °C (limit 95 °C).',
    urgency: NotificationUrgency.critical,
  );

  test('sends summary, body, and urgency mapped to the spec values', () async {
    final bus = FakeNotificationBus(['body-markup', 'body']);
    final notifier = DBusDesktopNotifier(bus, log: (_) {});
    await notifier.notify(notification);
    expect(bus.calls.single.summary, 'CPU temperature high');
    expect(bus.calls.single.body, notification.body);
    expect(bus.calls.single.urgency, 2);

    await notifier.notify(
      const DesktopNotification(
        title: 'Low',
        body: 'Body',
        urgency: NotificationUrgency.low,
      ),
    );
    await notifier.notify(
      const DesktopNotification(title: 'Normal', body: 'Body'),
    );
    expect(bus.calls.map((c) => c.urgency), [2, 0, 1]);
  });

  test('escapes markup only when the server renders it', () async {
    final markupBus = FakeNotificationBus(['body-markup']);
    final escaped = DBusDesktopNotifier(markupBus, log: (_) {});
    await escaped.notify(
      const DesktopNotification(
        title: 'Drive <x>',
        body: 'A&B "quoted" \'name\' <b>hot</b>',
      ),
    );
    expect(markupBus.calls.single.body, isNot(contains('<b>')));
    expect(markupBus.calls.single.body, contains('&lt;b&gt;'));
    expect(markupBus.calls.single.body, contains('&amp;'));
    expect(markupBus.calls.single.body, contains('&quot;'));
    expect(markupBus.calls.single.body, contains('&apos;'));

    final plainBus = FakeNotificationBus(['body']);
    final plain = DBusDesktopNotifier(plainBus, log: (_) {});
    await plain.notify(
      const DesktopNotification(title: 'T', body: 'A&B <b>hot</b>'),
    );
    expect(plainBus.calls.single.body, 'A&B <b>hot</b>');
  });

  test(
    'a failure is logged once until a later notification succeeds',
    () async {
      final logs = <String>[];
      final bus = FakeNotificationBus([
        'body-markup',
      ], failFor: StateError('no daemon'));
      final notifier = DBusDesktopNotifier(bus, log: logs.add);

      await notifier.notify(notification);
      await notifier.notify(notification);
      expect(logs, hasLength(1));
      expect(logs.single, contains('desktop notifications unavailable'));

      bus.failFor = null;
      await notifier.notify(notification);
      expect(bus.calls, hasLength(1));

      bus.failFor = StateError('daemon crashed');
      await notifier.notify(notification);
      expect(logs, hasLength(2));
    },
  );

  test('capabilities are cached and a slow daemon times out', () async {
    final bus = FakeNotificationBus(['body-markup']);
    final notifier = DBusDesktopNotifier(
      bus,
      log: (_) {},
      timeout: const Duration(milliseconds: 10),
    );
    await notifier.notify(notification);
    await notifier.notify(notification);
    expect(bus.capabilitiesCalls, 1);

    final slowLogs = <String>[];
    final slowBus = FakeNotificationBus(['body-markup'])
      ..delay = const Duration(milliseconds: 100);
    final slow = DBusDesktopNotifier(
      slowBus,
      log: slowLogs.add,
      timeout: const Duration(milliseconds: 5),
    );
    await slow.notify(notification);
    expect(slowBus.calls, isEmpty);
    expect(slowLogs.single, contains('unavailable'));
  });

  test('close closes the bus and logs a failure', () async {
    final logs = <String>[];
    final bus = FakeNotificationBus(const []);
    final notifier = DBusDesktopNotifier(bus, log: logs.add);
    await notifier.close();
    expect(bus.closeCalls, 1);

    final failingLogs = <String>[];
    await DBusDesktopNotifier(ThrowingCloseBus(), log: failingLogs.add).close();
    expect(failingLogs.single, contains('closing the notification bus'));
  });
}
