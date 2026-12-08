/// Encapsulation: validates opening schedule and computes open state across midnight.
class OpeningHours {
  OpeningHours({
    required this.is24h,
    String? open,
    String? close,
  }) : _openMinutes = is24h ? null : _parseMinutes(open, 'open'),
       _closeMinutes = is24h ? null : _parseMinutes(close, 'close') {
    if (!is24h && _openMinutes == _closeMinutes) {
      throw ArgumentError('Open and close times cannot be identical unless 24h.');
    }
  }

  final bool is24h;
  final int? _openMinutes;
  final int? _closeMinutes;

  bool isOpenAt(DateTime time) {
    if (is24h) {
      return true;
    }
    final int current = time.hour * 60 + time.minute;
    final int open = _openMinutes!;
    final int close = _closeMinutes!;
    if (open < close) {
      return current >= open && current < close;
    }
    // Crosses midnight (e.g. 18:00 to 02:00).
    return current >= open || current < close;
  }

  String closingLabel() {
    if (is24h) {
      return 'Buka 24 jam';
    }
    return 'Buka sampai ${_formatDotTime(_closeMinutes!)}';
  }

  static int _parseMinutes(String? hhmm, String fieldName) {
    if (hhmm == null) {
      throw ArgumentError.notNull(fieldName);
    }
    final List<String> parts = hhmm.split(':');
    if (parts.length != 2) {
      throw FormatException('Invalid time format for $fieldName: $hhmm');
    }
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw RangeError('Invalid HH:MM time for $fieldName: $hhmm');
    }
    return hour * 60 + minute;
  }

  static String _formatDotTime(int totalMinutes) {
    final String hh = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final String mm = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$hh.$mm';
  }
}
