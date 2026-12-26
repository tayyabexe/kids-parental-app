import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'tone.dart';

/// Filled text field styled for the surrounding theme, with label above,
/// optional trailing action and a helper/error line.
class HubTextField extends StatelessWidget {
  const HubTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.trailing,
    this.leadingIcon,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.autofocus = false,
    this.focusNode,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? helper;
  final String? error;
  final Widget? trailing;
  final IconData? leadingIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLength;
  final bool autofocus;
  final FocusNode? focusNode;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final tone = BentoToneScope.maybeOf(context);
    final fill = tone == null
        ? (hub.isParent ? hub.surface : hub.surfaceAlt)
        : tone.iconBg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(label!, style: hub.text.label),
          ),
        TextField(
          key: fieldKey,
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLength: maxLength,
          style: hub.text.body,
          decoration: InputDecoration(
            hintText: hint,
            fillColor: fill,
            counterText: '',
            prefixIcon: leadingIcon == null
                ? null
                : Icon(leadingIcon, color: hub.inkMuted, size: 20),
            suffixIcon: trailing == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: trailing,
                  ),
            suffixIconConstraints: const BoxConstraints(
              minHeight: 48,
              minWidth: 48,
            ),
            errorText: null,
          ),
        ),
        if (error != null || helper != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 6),
            child: Semantics(
              liveRegion: error != null,
              child: Text(
                error ?? helper!,
                style: hub.text.label.copyWith(
                  color: error != null ? hub.alertInk : hub.inkMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One choice in a [FilterPills] row.
class PillOption<T> {
  const PillOption(this.value, this.label, {this.count, this.icon});
  final T value;
  final String label;
  final int? count;
  final IconData? icon;
}

/// FleetX filter pills: a row of pills with optional counts; the selected one
/// is filled with the accent. Also used for duration chips.
class FilterPills<T> extends StatelessWidget {
  const FilterPills({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.wrap = false,
    this.padding,
  });

  final List<PillOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final bool wrap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final pills = [
      for (final o in options)
        _Pill(
          label: o.label,
          count: o.count,
          icon: o.icon,
          selected: o.value == selected,
          onTap: () => onSelected(o.value),
        ),
    ];
    if (wrap) {
      return Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Wrap(
          spacing: HubSpace.xs,
          runSpacing: HubSpace.xs,
          children: pills,
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding ?? EdgeInsets.symmetric(horizontal: hub.edge),
      child: Row(
        children: [
          for (var i = 0; i < pills.length; i++) ...[
            if (i > 0) const SizedBox(width: HubSpace.xs),
            pills[i],
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final tone = BentoToneScope.maybeOf(context);
    final idleBg =
        tone?.iconBg ?? (hub.isParent ? hub.surface : hub.surfaceAlt);
    final bg = selected ? hub.accent : idleBg;
    final fg = selected ? hub.onAccent : hub.ink;
    final muted = selected ? hub.onAccent.withValues(alpha: 0.8) : hub.inkMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: hub.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: HubSpace.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Text(label, style: hub.text.label.copyWith(color: fg)),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: hub.text.micro.copyWith(color: muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings-style row: icon badge, title, optional subtitle, trailing widget
/// (switch, value text or chevron).
class HubListRow extends StatelessWidget {
  const HubListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.chevron = false,
    this.danger = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool chevron;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: hub.innerBorderRadius,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: hub.minTouch + 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: HubSpace.xs),
          child: Row(
            children: [
              if (icon != null) ...[
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: danger ? hub.alertSoft : c.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: danger ? hub.alertInk : c.fg,
                    ),
                  ),
                ),
                const SizedBox(width: HubSpace.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: hub.text.cardTitle.copyWith(
                        color: danger ? hub.alertInk : c.fg,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: hub.text.label.copyWith(color: c.fgMuted),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: HubSpace.xs),
                trailing!,
              ],
              if (chevron)
                Icon(Icons.chevron_right_rounded, color: c.fgMuted, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

/// A switch row (label + styled switch) with proper semantics.
class HubToggleRow extends StatelessWidget {
  const HubToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: HubListRow(
        title: title,
        subtitle: subtitle,
        icon: icon,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}
