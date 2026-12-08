import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: stateless search input styled from AppColors without business logic.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: colors.garis),
    );

    return Semantics(
      label: 'Kolom cari nama obat atau merek',
      textField: true,
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        style: textTheme.bodyLarge?.copyWith(color: colors.teks),
        cursorColor: colors.hijau,
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: colors.permukaan2,
          hintText: 'Nama obat atau merek',
          hintStyle: textTheme.bodyLarge?.copyWith(color: colors.teks2),
          prefixIcon: Icon(Icons.search, size: 24, color: colors.teks2),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: onClear,
                  tooltip: 'Hapus pencarian',
                  icon: Icon(Icons.close, size: 24, color: colors.teks2),
                ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: baseBorder,
          enabledBorder: baseBorder,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.hijau, width: 2),
          ),
        ),
      ),
    );
  }
}
