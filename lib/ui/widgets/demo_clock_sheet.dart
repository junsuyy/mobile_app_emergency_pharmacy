import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/app_colors.dart';
import '../../services/app_clock.dart';

String formatClockTime(DateTime time) {
  final String hh = time.hour.toString().padLeft(2, '0');
  final String mm = time.minute.toString().padLeft(2, '0');
  return '$hh.$mm';
}

Future<bool> showDemoClockSheet(BuildContext context) async {
  final AppClock clock = AppScope.of(context).clock;
  if (clock is! SimulatedClock) {
    return false;
  }

  final AppColors colors = AppColors.of(context);
  final TextTheme textTheme = Theme.of(context).textTheme;
  bool changed = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      final double maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.7;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Jam simulasi demo', style: textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                clock.isSimulated
                    ? 'Aktif: ${formatClockTime(clock.now())}'
                    : 'Aktif: Mengikuti jam HP',
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
              const SizedBox(height: 16),
              _ClockOptionRow(
                label: 'Pakai jam HP',
                selected: !clock.isSimulated,
                onTap: () {
                  clock.useSystemTime();
                  changed = true;
                  Navigator.of(sheetContext).pop();
                },
              ),
              const Divider(height: 1),
              _ClockOptionRow(
                label: 'Set 01.00 (demo malam)',
                selected:
                    clock.isSimulated &&
                    clock.now().hour == 1 &&
                    clock.now().minute == 0,
                onTap: () {
                  clock.setHourMinute(1, 0);
                  changed = true;
                  Navigator.of(sheetContext).pop();
                },
              ),
              const Divider(height: 1),
              _ClockOptionRow(
                label: 'Set 10.00 (demo siang)',
                selected:
                    clock.isSimulated &&
                    clock.now().hour == 10 &&
                    clock.now().minute == 0,
                onTap: () {
                  clock.setHourMinute(10, 0);
                  changed = true;
                  Navigator.of(sheetContext).pop();
                },
              ),
              const Divider(height: 1),
              _ClockOptionRow(
                label: 'Pilih jam lain...',
                selected: false,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(clock.now()),
                  );
                  if (picked != null) {
                    clock.setHourMinute(picked.hour, picked.minute);
                    changed = true;
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  );

  return changed;
}

/// Inheritance: selectable clock preset row inside the simulated demo time bottom sheet.
class _ClockOptionRow extends StatelessWidget {
  const _ClockOptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.bodyLarge?.copyWith(color: colors.teks),
                  ),
                ),
                if (selected) Icon(Icons.check, size: 24, color: colors.hijau),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
