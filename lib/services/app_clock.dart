/// Abstraction: defines a clock contract for time-dependent business rules.
abstract class AppClock {
  DateTime now();
}

/// Polymorphism: provides the device's current local system time.
class SystemClock implements AppClock {
  @override
  DateTime now() => DateTime.now();
}
