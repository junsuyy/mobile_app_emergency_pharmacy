/// Abstraction: defines a clock contract for time-dependent business rules.
abstract class AppClock {
  DateTime now();
}

/// Polymorphism: provides the device's current local system time.
class SystemClock implements AppClock {
  @override
  DateTime now() => DateTime.now();
}

/// Polymorphism: allows overriding current time for demo scenarios without altering callers.
class SimulatedClock implements AppClock {
  SimulatedClock({DateTime? initialTime}) : _overrideTime = initialTime;

  DateTime? _overrideTime;

  bool get isSimulated => _overrideTime != null;
  DateTime? get overrideTime => _overrideTime;

  void setTime(DateTime time) {
    _overrideTime = time;
  }

  /// Sets the simulated clock to the next occurrence of [hour]:[minute]
  /// so relative stock freshness (>24h) stays monotonic relative to startup.
  void setHourMinute(int hour, int minute, {DateTime? relativeTo}) {
    final DateTime base = relativeTo ?? DateTime.now();
    DateTime candidate = DateTime(
      base.year,
      base.month,
      base.day,
      hour,
      minute,
    );
    if (candidate.isBefore(base)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    _overrideTime = candidate;
  }

  void useSystemTime() {
    _overrideTime = null;
  }

  @override
  DateTime now() => _overrideTime ?? DateTime.now();
}
