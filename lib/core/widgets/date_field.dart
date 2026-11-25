import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// Read-only field that opens the calendar on tap.
///
/// The chosen date is written to [controller] as `dd.MM.yyyy`, so the field
/// takes part in `Form` validation like any other text field. A screen reads
/// the value back with `parseDate(controller.text)`.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _pick(BuildContext context) async {
    final first = firstDate ?? DateTime(2020);
    final last = lastDate ?? DateTime(2035, 12, 31);

    var initial = parseDate(controller.text) ?? dateOnly(DateTime.now());
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) controller.text = formatDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      enabled: enabled,
      validator: validator,
      // The value changes through the calendar, so validate after the user
      // has interacted with the field.
      autovalidateMode: autovalidateMode == AutovalidateMode.disabled
          ? AutovalidateMode.onUserInteraction
          : autovalidateMode,
      onTap: enabled ? () => _pick(context) : null,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
      ),
    );
  }
}
