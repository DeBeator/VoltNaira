import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class FusionTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool readOnly;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const FusionTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.readOnly = false,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      onChanged: onChanged,
      validator: validator,
      style: FusionTypography.body(colors),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: colors.textSecondary, size: 20)
            : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class FusionDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T)? itemLabel;
  final ValueChanged<T?> onChanged;
  final IconData? prefixIcon;

  const FusionDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabel,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return DropdownButtonFormField<T>(
      initialValue: items.contains(value) ? value : items.first,
      dropdownColor: colors.surfaceElevated,
      style: FusionTypography.body(colors),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: colors.textSecondary, size: 20)
            : null,
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(
            itemLabel != null ? itemLabel!(item) : item.toString(),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}

class FusionDatePicker extends StatelessWidget {
  final String label;
  final DateTime selectedDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onDateSelected;

  const FusionDatePicker({
    super.key,
    required this.label,
    required this.selectedDate,
    this.firstDate,
    this.lastDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: firstDate ?? DateTime(2020),
          lastDate: lastDate ?? DateTime(2032),
        );
        if (picked != null) onDateSelected(picked);
      },
      borderRadius: FusionRadius.mdBorder,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            Icons.calendar_today_rounded,
            color: colors.textSecondary,
            size: 18,
          ),
        ),
        child: Text(
          DateFormat('MMM d, yy').format(selectedDate),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FusionTypography.body(colors),
        ),
      ),
    );
  }
}

class FusionTimePicker extends StatelessWidget {
  final String label;
  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeSelected;

  const FusionTimePicker({
    super.key,
    required this.label,
    required this.selectedTime,
    required this.onTimeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: selectedTime,
        );
        if (picked != null) onTimeSelected(picked);
      },
      borderRadius: FusionRadius.mdBorder,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            Icons.schedule_rounded,
            color: colors.textSecondary,
            size: 18,
          ),
        ),
        child: Text(
          selectedTime.format(context),
          style: FusionTypography.body(colors),
        ),
      ),
    );
  }
}

class FusionSlider extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  const FusionSlider({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: FusionTypography.label(colors)),
            Text(
              valueLabel,
              style: FusionTypography.metric(colors, size: 15).copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: colors.primary,
            inactiveTrackColor: colors.border,
            thumbColor: colors.primary,
            overlayColor: colors.primary.withValues(alpha: 0.14),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class FusionSwitch extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  const FusionSwitch({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: colors.primary,
      secondary: icon != null
          ? Icon(icon, color: value ? colors.primary : colors.textSecondary)
          : null,
      title: Text(title, style: FusionTypography.h3(colors).copyWith(fontSize: 14)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: FusionTypography.caption(colors))
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: FusionSpacing.s12),
    );
  }
}

class FusionCheckbox extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const FusionCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      activeColor: colors.primary,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: FusionTypography.body(colors)),
    );
  }
}

class FusionRadioGroup<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T) labelBuilder;
  final String Function(T)? subtitleBuilder;
  final ValueChanged<T> onChanged;

  const FusionRadioGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    this.subtitleBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return RadioGroup<T>(
      groupValue: selected,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      child: Column(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Container(
            margin: const EdgeInsets.only(bottom: FusionSpacing.s8),
            decoration: BoxDecoration(
              color: isSelected ? colors.softAccent : colors.surface,
              borderRadius: FusionRadius.mdBorder,
              border: Border.all(
                color: isSelected ? colors.primary : colors.border,
              ),
            ),
            child: RadioListTile<T>(
              value: opt,
              activeColor: colors.primary,
              title: Text(
                labelBuilder(opt),
                style: FusionTypography.h3(colors).copyWith(fontSize: 14),
              ),
              subtitle: subtitleBuilder != null
                  ? Text(
                      subtitleBuilder!(opt),
                      style: FusionTypography.caption(colors),
                    )
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class FusionPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  const FusionPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onPrimary,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(label, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
      ),
    );
  }
}

class FusionSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? foregroundColor;

  const FusionSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final fg = foregroundColor ?? colors.primary;
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          side: BorderSide(
            color: foregroundColor != null
                ? foregroundColor!.withValues(alpha: 0.45)
                : colors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
