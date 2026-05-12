import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:smart_byte/services/local_notification_service.dart';

import 'local_notification_service_test.mocks.dart';

@GenerateMocks([
  FlutterLocalNotificationsPlugin,
  AndroidFlutterLocalNotificationsPlugin,
])
void main() {
  late MockFlutterLocalNotificationsPlugin mockPlugin;
  late LocalNotificationService service;

  setUp(() {
    mockPlugin = MockFlutterLocalNotificationsPlugin();
    service = LocalNotificationService.withPlugin(mockPlugin);

    // Default stub: show() returns null (void)
    when(mockPlugin.show(any, any, any, any, payload: anyNamed('payload')))
        .thenAnswer((_) async {});
  });

  // ── N1 ─────────────────────────────────────────────────────────────────────
  test('N1 – showExpandedNotification calls plugin.show exactly once with correct args', () async {
    await service.showExpandedNotification(
      id: 42,
      title: 'Test Title',
      shortBody: 'Short body',
      expandedBody: 'Expanded body',
      summaryText: 'Summary',
      payload: 'expiring_food',
    );

    final captured = verify(mockPlugin.show(
      captureAny,  // id
      captureAny,  // title
      captureAny,  // body (shortBody)
      captureAny,  // notificationDetails
      payload: captureAnyNamed('payload'),
    )).captured;

    expect(captured[0], 42);
    expect(captured[1], 'Test Title');
    expect(captured[2], 'Short body');
  });

  // ── N2 ─────────────────────────────────────────────────────────────────────
  test('N2 – showExpandedNotification passes payload correctly', () async {
    await service.showExpandedNotification(
      id: 1001,
      title: 'Title',
      shortBody: 'Short',
      expandedBody: 'Expanded',
      payload: 'expiring_food',
    );

    final captured = verify(mockPlugin.show(
      captureAny,
      captureAny,
      captureAny,
      captureAny,
      payload: captureAnyNamed('payload'),
    )).captured;

    expect(captured[4], 'expiring_food');
  });

  // ── N3 ─────────────────────────────────────────────────────────────────────
  test('N3 – showNotification calls plugin.show with correct title and body', () async {
    await service.showNotification(
      id: 7,
      title: 'Hello',
      body: 'World',
      payload: 'test_payload',
    );

    final captured = verify(mockPlugin.show(
      captureAny,
      captureAny,
      captureAny,
      captureAny,
      payload: captureAnyNamed('payload'),
    )).captured;

    expect(captured[0], 7);
    expect(captured[1], 'Hello');
    expect(captured[2], 'World');
    expect(captured[4], 'test_payload');
  });

  // ── N4 ─────────────────────────────────────────────────────────────────────
  test('N4 – askForPermissionAndShow returns false when Android impl returns null', () async {
    // resolvePlatformSpecificImplementation returns null (no Android impl)
    when(mockPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()).thenReturn(null);

    final result = await service.askForPermissionAndShow();

    expect(result, isFalse);
  });
}
