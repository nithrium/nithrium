import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NavSectionItem {
  final String id;
  final String label;

  const NavSectionItem({required this.id, required this.label});
}

/// Transparent floating glass navbar that hides while scrolling down, reveals on scroll up,
/// morphs the logo scale subtly, and displays a hairline progress bar.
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
    final isWide = MediaQuery.of(context).size.width >= 960;
    final fg = isDarkMode ? AppColors.textPrimary : AppColors.lightTextPrimary;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      offset: isVisible ? Offset.zero : const Offset(0, -1.1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 240),
        opacity: isVisible ? 1.0 : 0.0,
        child: SafeArea(
          bottom: false,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: isScrolled ? 22 : 12,
                sigmaY: isScrolled ? 22 : 12,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: (isDarkMode
                          ? AppColors.background
                          : AppColors.lightSurface)
                      .withValues(alpha: isScrolled ? 0.72 : 0.28),
                  border: Border(
                    bottom: BorderSide(
                      color: isScrolled
                          ? (isDarkMode
                              ? AppColors.glassBorder
                              : AppColors.lightBorder)
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedPadding(
                      duration: const Duration(milliseconds: 240),
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 40 : 18,
                        vertical: isScrolled ? 10 : 16,
                      ),
                      child: Row(
                        children: [
                          Semantics(
                            label: 'Portfolio Home',
                            child: InkWell(
                              onTap: () => onSelectSection('hero'),
                              borderRadius: BorderRadius.circular(12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedScale(
                                    scale: isScrolled ? 0.88 : 1.0,
                                    duration: const Duration(milliseconds: 260),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(11),
                                      child: Image.asset(
                                        'assets/images/logo.png',
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    handle,
                                    style: AppTheme.display(
                                      fontSize: isScrolled ? 19 : 21,
                                      fontWeight: FontWeight.w700,
                                      color: fg,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (isWide) ...[
                            ...items.map(
                              (item) => _MagneticNavLink(
                                label: item.label,
                                isActive: activeSection == item.id,
                                isDarkMode: isDarkMode,
                                onTap: () => onSelectSection(item.id),
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              tooltip: isDarkMode
                                  ? 'Switch to Light Theme'
                                  : 'Switch to Dark Theme',
                              onPressed: onToggleTheme,
                              icon: Icon(
                                isDarkMode
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                size: 19,
                                color: isDarkMode
                                    ? AppColors.accent
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _AdminPill(
                              isDarkMode: isDarkMode,
                              onTap: onAdminTap,
                            ),
                          ] else ...[
                            IconButton(
                              tooltip: isDarkMode
                                  ? 'Switch to Light Theme'
                                  : 'Switch to Dark Theme',
                              onPressed: onToggleTheme,
                              icon: Icon(
                                isDarkMode
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                size: 19,
                                color: fg,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Open Menu',
                              icon: Icon(Icons.menu_rounded, color: fg),
                              onPressed: () => _openMobileSheet(context),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Hairline animated progress bar
                    SizedBox(
                      height: 2,
                      width: double.infinity,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: scrollProgress.clamp(0.0, 1.0),
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: AppGradients.brand,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openMobileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
            decoration: BoxDecoration(
              color: (isDarkMode ? AppColors.surface : AppColors.lightSurface)
                  .withValues(alpha: 0.94),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(
                  color: isDarkMode
                      ? AppColors.glassBorder
                      : AppColors.lightBorder,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                ...items.map(
                  (item) => ListTile(
                    title: Text(
                      item.label,
                      style: TextStyle(
                        color: activeSection == item.id
                            ? AppColors.accent
                            : (isDarkMode
                                ? AppColors.textPrimary
                                : AppColors.lightTextPrimary),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: activeSection == item.id
                        ? const Icon(Icons.circle,
                            size: 8, color: AppColors.accent)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelectSection(item.id);
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Admin Portal'),
                  onTap: () {
                    Navigator.pop(ctx);
                    onAdminTap();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MagneticNavLink extends StatefulWidget {
  final String label;
  final bool isActive;
  final bool isDarkMode;
  final VoidCallback onTap;

  const _MagneticNavLink({
    required this.label,
    required this.isActive,
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  State<_MagneticNavLink> createState() => _MagneticNavLinkState();
}

class _MagneticNavLinkState extends State<_MagneticNavLink> {
  bool _hovered = false;
  Offset _pull = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final activeColor =
        widget.isDarkMode ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor =
        widget.isDarkMode ? AppColors.textSecondary : AppColors.lightTextMuted;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pull = Offset.zero;
      }),
      onHover: (e) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.size.width > 0) {
          setState(() {
            _pull = Offset(
              (e.localPosition.dx / box.size.width - 0.5) * 4,
              (e.localPosition.dy / box.size.height - 0.5) * 2,
            );
          });
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          transform: Matrix4.translationValues(_pull.dx, _pull.dy, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.isActive || _hovered ? activeColor : mutedColor,
                  fontSize: 13.5,
                  fontWeight:
                      widget.isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 2,
                width: widget.isActive ? 20 : (_hovered ? 12 : 0),
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminPill extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onTap;

  const _AdminPill({required this.isDarkMode, required this.onTap});

  @override
  State<_AdminPill> createState() => _AdminPillState();
}

class _AdminPillState extends State<_AdminPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            gradient: _hovered ? AppGradients.button : null,
            color: _hovered
                ? null
                : (widget.isDarkMode
                    ? AppColors.surface.withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.9)),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.65)
                  : (widget.isDarkMode
                      ? AppColors.glassHighlight
                      : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: _hovered || widget.isDarkMode
                    ? AppColors.textPrimary
                    : AppColors.lightTextPrimary,
              ),
              const SizedBox(width: 7),
              Text(
                'Admin',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _hovered || widget.isDarkMode
                      ? AppColors.textPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
