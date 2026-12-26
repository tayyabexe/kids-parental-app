import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Light, large headline with exactly one accent phrase (Theme B / C).
class AccentHeadline extends StatelessWidget {
  const AccentHeadline({
    super.key,
    required this.lead,
    required this.accent,
    this.tail = '',
    this.style,
    this.textAlign = TextAlign.start,
  });

  final String lead;
  final String accent;
  final String tail;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final base = style ?? hub.text.display;
    final accentColor = hub.isGlow ? HubPalette.glowLilac : hub.accent;
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(text: lead),
            TextSpan(
              text: accent,
              style: TextStyle(
                color: accentColor,
                fontWeight: hub.isGlow ? FontWeight.w400 : null,
              ),
            ),
            TextSpan(text: tail),
          ],
        ),
        textAlign: textAlign,
      ),
    );
  }
}

/// Small nav-style label (the poster/glow "eyebrow").
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Text(
      text.toUpperCase(),
      style: hub.text.micro.copyWith(letterSpacing: 1.4),
    );
  }
}
