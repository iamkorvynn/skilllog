import 'package:timezone/timezone.dart' as tz;

/// Abstraction over local notification scheduling so services & UI are testable.
abstract class NotificationAdapter {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    String? payload,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}

/// In-memory no-op/recording [NotificationAdapter] for tests and unsupported hosts.
class FakeNotificationAdapter implements NotificationAdapter {
  bool initialized = false;
  bool permissionGranted = true;
  final Map<int, ScheduledNotificationRecord> scheduled =
      <int, ScheduledNotificationRecord>{};
  final List<int> cancelledIds = <int>[];
  int cancelAllCount = 0;
  int permissionRequestCount = 0;

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    permissionRequestCount++;
    return permissionGranted;
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    String? payload,
  }) async {
    scheduled[id] = ScheduledNotificationRecord(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    cancelAllCount++;
  }
}

class ScheduledNotificationRecord {
  const ScheduledNotificationRecord({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledDate,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final tz.TZDateTime scheduledDate;
  final String? payload;
}
