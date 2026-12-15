import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NavSectionItem {
  final String id;
  final String label;

  const NavSectionItem({required this.id, required this.label});
}

class FloatingNavbar extends StatelessWidget {
  final String handle;
  final List<NavSectionItem> items;
  final String activeSection;
  final double scrollProgress;
  final bool isScrolled;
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
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onSelectSection,
    required this.onAdminTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 960;

    return SafeArea(
      bottom: false,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: double.infinity,
            decoration: BoxDecoration(
              color: (isDarkMode
                      ? AppColors.background
                      : AppColors.lightSurface)
                  .withValues(alpha: isScrolled ? 0.88 : 0.68),
              border: Border(
                bottom: BorderSide(
                  color: isDarkMode
                      ? AppColors.glassBorder
                      : AppColors.lightBorder,
                  width: 1,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedPadding(
                  duration: const Duration(milliseconds: 220),
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 36 : 18,
                    vertical: isScrolled ? 8 : 13,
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
                              ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  width: isScrolled ? 40 : 46,
                                  height: isScrolled ? 40 : 46,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                handle,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: isDarkMode
                                      ? AppColors.textPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (isWide) ...[
                        ...items.map(
                          (item) => _NavLink(
                            label: item.label,
                            isActive: activeSection == item.id,
                            isDarkMode: isDarkMode,
                            onTap: () => onSelectSection(item.id),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: isDarkMode
                              ? 'Switch to Light Theme'
                              : 'Switch to Dark Theme',
                          onPressed: onToggleTheme,
                          icon: Icon(
                            isDarkMode
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            size: 20,
                            color: isDarkMode
                                ? AppColors.sky
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _AdminButton(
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
                            size: 20,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Open Navigation Menu',
                          icon: Icon(
                            Icons.menu_rounded,
                            color: isDarkMode
                                ? AppColors.textPrimary
                                : AppColors.lightTextPrimary,
                          ),
                          onPressed: () => _openMobileMenu(context),
                        ),
                      ],
                    ],
                  ),
                ),
                LinearProgressIndicator(
                  value: scrollProgress.clamp(0.0, 1.0),
                  minHeight: 2.5,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: (isDarkMode ? AppColors.card : AppColors.lightSurface)
                  .withValues(alpha: 0.94),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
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
                    Icons.admin_panel_settings_outlined,
                    color: AppColors.secondary,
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

class _NavLink extends StatefulWidget {
  final String label;
  final bool isActive;
  final bool isDarkMode;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.isActive,
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.isActive || _hovered;
    final activeText =
        widget.isDarkMode ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedText =
        widget.isDarkMode ? AppColors.textMuted : AppColors.lightTextMuted;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  color: highlighted ? activeText : mutedText,
                  fontWeight:
                      widget.isActive ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 2,
                width: widget.isActive ? 22 : (_hovered ? 14 : 0),
                decoration: BoxDecoration(
                  gradient: AppGradients.button,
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

class _AdminButton extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onTap;

  const _AdminButton({
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  State<_AdminButton> createState() => _AdminButtonState();
}

class _AdminButtonState extends State<_AdminButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textColor = _hovered || widget.isDarkMode
        ? Colors.white
        : AppColors.lightTextPrimary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            gradient: _hovered ? AppGradients.button : null,
            color: _hovered
                ? null
                : (widget.isDarkMode
                    ? AppColors.surface.withValues(alpha: 0.8)
                    : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered
                  ? AppColors.secondary
                  : (widget.isDarkMode
                      ? AppColors.glassBorder
                      : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 15, color: textColor),
              const SizedBox(width: 6),
              Text(
                'Admin',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
