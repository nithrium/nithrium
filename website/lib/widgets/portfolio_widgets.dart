import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

Future<void> launchExternalUrl(String url) async {
  if (url.trim().isEmpty) return;
  final uri = Uri.tryParse(url.trim());
  if (uri != null) {
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}

class SectionHeader extends StatelessWidget {
  final String tag;
  final String title;
  final String? subtitle;

  const SectionHeader({
    super.key,
    required this.tag,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            tag,
            style: AppTheme.mono(fontSize: 12, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 14),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ],
    );
  }
}

class TechBadge extends StatelessWidget {
  final String label;
  final Color color;

  const TechBadge({
    super.key,
    required this.label,
    this.color = AppColors.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: AppTheme.mono(fontSize: 12, color: color),
      ),
    );
  }
}

class HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    this.borderColor,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeBorder = widget.borderColor ?? AppColors.primary;
    return MouseRegion(
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _hovered
                  ? activeBorder.withValues(alpha: 0.65)
                  : AppColors.cardBorder,
              width: 1.2,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: activeBorder.withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class TerminalTypingText extends StatefulWidget {
  final List<String> lines;
  final TextStyle style;

  const TerminalTypingText({
    super.key,
    required this.lines,
    required this.style,
  });

  @override
  State<TerminalTypingText> createState() => _TerminalTypingTextState();
}

class _TerminalTypingTextState extends State<TerminalTypingText> {
  int _lineIndex = 0;
  int _charIndex = 0;
  bool _deleting = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 70), _tick);
  }

  void _tick(Timer timer) {
    if (!mounted || widget.lines.isEmpty) return;
    final current = widget.lines[_lineIndex];
    setState(() {
      if (!_deleting) {
        if (_charIndex < current.length) {
          _charIndex++;
        } else {
          Future.delayed(const Duration(milliseconds: 1100), () {
            if (mounted) {
              setState(() => _deleting = true);
            }
          });
        }
      } else {
        if (_charIndex > 0) {
          _charIndex--;
        } else {
          _deleting = false;
          _lineIndex = (_lineIndex + 1) % widget.lines.length;
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.lines[_lineIndex].substring(0, _charIndex);
    return Text(
      '${text}_',
      style: widget.style,
    );
  }
}
