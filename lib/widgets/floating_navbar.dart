import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NavSectionItem {
  final String id;
  final String label;

  const NavSectionItem({required this.id, required this.label});
}

/// Crisp architectural top rail that auto-hides on scroll down, reveals on
/// scroll up, displays a 2px Signal Orange scroll-progress rule, and adapts
/// cleanly across Light (drafting paper) and Dark (matte obsidian) themes.
class FloatingNavbar extends StatelessWidget {
  final String handle;
  final List<NavSectionItem> items;
  final String activeSection;
  final double scrollProgress;
  final bool isScrolled;
  final bool isVisible;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<String> onSelectSection;
  final VoidCallback onAdminTap;

  const FloatingNavbar({
    super.key,
    required this.handle,
    required this.items,
    required this.activeSection,
    required this.scrollProgress,
    required this.isScrolled,
    required this.isVisible,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onSelectSection,
    required this.onAdminTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 960;
    final isSpacious = screenWidth >= 1160;
    final isDark = AppColors.isDark(context);
    final surface = AppColors.surfaceOf(context);
    final border = AppColors.borderOf(context);
    final fg = AppColors.textPrimaryOf(context);
    final cleanHandle = handle.replaceAll(RegExp(r'^[<\s]+|[\s/>]+$'), '');
    final progress = scrollProgress.clamp(0.0, 1.0);

    return IgnorePointer(
      ignoring: !isVisible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        offset: isVisible ? Offset.zero : const Offset(0, -1.08),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 190),
          opacity: isVisible ? 1.0 : 0.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            decoration: BoxDecoration(
              color: surface.withValues(alpha: isScrolled ? 0.98 : 0.96),
              boxShadow: isScrolled
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.28 : 0.045,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : const [],
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1400),
                      child: AnimatedPadding(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: isSpacious
                              ? 40
                              : isDesktop
                                  ? 24
                                  : 18,
                          vertical: isScrolled ? 10 : 12,
                        ),
                        child: Row(
                          children: [
                            // Brand mark + plain wordmark (no <.../> brackets)
                            Semantics(
                              label: 'Portfolio Home',
                              button: true,
                              child: InkWell(
                                onTap: () => onSelectSection('hero'),
                                borderRadius: BorderRadius.circular(8),
                                splashColor:
                                    AppColors.primary.withValues(alpha: 0.08),
                                highlightColor: Colors.transparent,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedScale(
                                        scale: isScrolled ? 0.92 : 1.0,
                                        duration:
                                            const Duration(milliseconds: 200),
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            border: Border.all(
                                              color: border,
                                              width: 1,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: Image.asset(
                                              'assets/images/logo.png',
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  ColoredBox(
                                                color: AppColors.recessedOf(
                                                    context),
                                                child: const Center(
                                                  child: Text(
                                                    'N',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        cleanHandle.isEmpty
                                            ? 'nithrium'
                                            : cleanHandle,
                                        style: AppTheme.display(
                                          fontSize: isScrolled ? 17.5 : 18.5,
                                          fontWeight: FontWeight.w700,
                                          color: fg,
                                          letterSpacing: -0.6,
                                          height: 1.0,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.only(top: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(1),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (isDesktop) ...[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final item in items)
                                    _RailNavLink(
                                      label: item.label,
                                      isActive: activeSection == item.id,
                                      compact: !isSpacious,
                                      onTap: () => onSelectSection(item.id),
                                    ),
                                ],
                              ),
                              SizedBox(width: isSpacious ? 16 : 10),
                              Container(
                                width: 1,
                                height: 20,
                                color: border,
                              ),
                              SizedBox(width: isSpacious ? 14 : 10),
                              _RailIconButton(
                                tooltip: isDarkMode
                                    ? 'Switch to Light Mode'
                                    : 'Switch to Dark Mode',
                                icon: isDarkMode
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                onPressed: onToggleTheme,
                              ),
                              const SizedBox(width: 8),
                              _AdminRailButton(onTap: onAdminTap),
                            ] else ...[
                              _RailIconButton(
                                tooltip: isDarkMode
                                    ? 'Switch to Light Mode'
                                    : 'Switch to Dark Mode',
                                icon: isDarkMode
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                onPressed: onToggleTheme,
                              ),
                              const SizedBox(width: 8),
                              _RailIconButton(
                                tooltip: 'Open Menu',
                                icon: Icons.menu_rounded,
                                onPressed: () => _openMobileSheet(context),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Structural 1px bottom hairline + 2px Signal Orange scroll-progress rule
                  SizedBox(
                    height: 2,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(height: 1, color: border),
                        ),
                        if (progress > 0.001)
                          Positioned.fill(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  height: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openMobileSheet(BuildContext context) {
    final surface = AppColors.surfaceOf(context);
    final border = AppColors.borderOf(context);
    final primaryText = AppColors.textPrimaryOf(context);
    final mutedText = AppColors.textMutedOf(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          border: Border(
            top: BorderSide(color: border, width: 1),
            left: BorderSide(color: border, width: 1),
            right: BorderSide(color: border, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.strongBorderOf(ctx),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'NAVIGATION',
                        style: AppTheme.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: mutedText,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const Spacer(),
                      _RailIconButton(
                        tooltip: 'Close Menu',
                        icon: Icons.close_rounded,
                        size: 32,
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                Container(height: 1, color: border),
                for (int i = 0; i < items.length; i++) ...[
                  _MobileSheetRow(
                    indexLabel: (i + 1).toString().padLeft(2, '0'),
                    label: items[i].label,
                    isActive: activeSection == items[i].id,
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelectSection(items[i].id);
                    },
                  ),
                  Container(height: 1, color: border),
                ],
                const SizedBox(height: 14),
                Material(
                  color: AppColors.recessedOf(ctx),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      Navigator.pop(ctx);
                      onAdminTap();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: border, width: 1),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: primaryText,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Admin Portal',
                            style: AppTheme.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_outward_rounded,
                            size: 15,
                            color: mutedText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailNavLink extends StatefulWidget {
  final String label;
  final bool isActive;
  final bool compact;
  final VoidCallback onTap;

  const _RailNavLink({
    required this.label,
    required this.isActive,
    required this.compact,
    required this.onTap,
  });

  @override
  State<_RailNavLink> createState() => _RailNavLinkState();
}

class _RailNavLinkState extends State<_RailNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeFg = AppColors.textPrimaryOf(context);
    final inactiveFg = AppColors.textSecondaryOf(context);
    final recessed = AppColors.recessedOf(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: widget.compact ? 1 : 2),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 9 : 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: _hovered
                ? recessed.withValues(alpha: 0.85)
                : widget.isActive
                    ? recessed.withValues(alpha: 0.45)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: widget.isActive ? 4.5 : 0,
                    height: widget.isActive ? 4.5 : 0,
                    margin: EdgeInsets.only(right: widget.isActive ? 6 : 0),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                  Text(
                    widget.label,
                    style: AppTheme.mono(
                      fontSize: widget.compact ? 11.5 : 12,
                      fontWeight: widget.isActive
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: (widget.isActive || _hovered)
                          ? activeFg
                          : inactiveFg,
                      letterSpacing: 0.15,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 170),
                curve: Curves.easeOutCubic,
                height: 1.5,
                width: widget.isActive ? 18 : (_hovered ? 10 : 0),
                color: widget.isActive
                    ? AppColors.primary
                    : AppColors.strongBorderOf(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailIconButton extends StatefulWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final double size;

  const _RailIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.size = 34,
  });

  @override
  State<_RailIconButton> createState() => _RailIconButtonState();
}

class _RailIconButtonState extends State<_RailIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final border = _hovered
        ? AppColors.strongBorderOf(context)
        : AppColors.borderOf(context);
    final bg = _hovered
        ? AppColors.recessedOf(context)
        : AppColors.surfaceOf(context);

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: 1),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(7),
              child: Center(
                child: Icon(
                  widget.icon,
                  size: 17,
                  color: _hovered
                      ? AppColors.primary
                      : AppColors.textPrimaryOf(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminRailButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AdminRailButton({required this.onTap});

  @override
  State<_AdminRailButton> createState() => _AdminRailButtonState();
}

class _AdminRailButtonState extends State<_AdminRailButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.textPrimaryOf(context);
    final border =
        _hovered ? AppColors.primary : AppColors.borderOf(context);
    final bg = _hovered
        ? AppColors.recessedOf(context)
        : AppColors.surfaceOf(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 34,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(7),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 13.5,
                    color: _hovered ? AppColors.primary : fg,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Admin',
                    style: AppTheme.mono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _hovered ? AppColors.primary : fg,
                      letterSpacing: 0.2,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileSheetRow extends StatelessWidget {
  final String indexLabel;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _MobileSheetRow({
    required this.indexLabel,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeFg = AppColors.textPrimaryOf(context);
    final secondaryFg = AppColors.textSecondaryOf(context);
    final mutedFg = AppColors.textMutedOf(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 16,
              margin: const EdgeInsets.only(right: 12),
              color: isActive ? AppColors.primary : Colors.transparent,
            ),
            Text(
              indexLabel,
              style: AppTheme.mono(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.primary : mutedFg,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: AppTheme.heading(
                fontSize: 17,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeFg : secondaryFg,
                letterSpacing: -0.3,
                height: 1.1,
              ),
            ),
            const Spacer(),
            if (isActive)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: mutedFg,
              ),
          ],
        ),
      ),
    );
  }
}
