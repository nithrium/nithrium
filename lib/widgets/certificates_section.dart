import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

class CertificateItem {
  final String title;
  final String organization;
  final String date;
  final String credentialType;
  final String summary;
  final List<String> skills;
  final IconData icon;
  final Color color;

  const CertificateItem({
    required this.title,
    required this.organization,
    required this.date,
    required this.credentialType,
    required this.summary,
    required this.skills,
    required this.icon,
    required this.color,
  });
}

/// Architectural Engineering Lab Credentials & Specification Ledger:
/// - Horizontal milestone ledger track on desktop (`>= 980px`).
/// - Crisp vertical spine track on tablet/mobile (zero `Spacer()` inside `IntrinsicHeight`).
/// - Viewport-safe Credential Folio Preview modal with pinned header/footer.
class CertificatesSection extends StatefulWidget {
  final double scrollOffset;

  const CertificatesSection({
    super.key,
    this.scrollOffset = 0,
  });

  @override
  State<CertificatesSection> createState() => _CertificatesSectionState();
}

class _CertificatesSectionState extends State<CertificatesSection> {
  static const List<CertificateItem> _items = [
    CertificateItem(
      title: 'Flutter & Dart Cross-Platform Engineering',
      organization: 'Mobile & Web Architecture',
      date: '2025',
      credentialType: 'Specialization',
      summary:
          'Production Flutter UI/UX, responsive web architecture, state management, custom canvas animations, and cloud database & auth integration.',
      skills: ['Flutter', 'Dart', 'Responsive Web', 'Cloud Auth'],
      icon: Icons.flutter_dash_rounded,
      color: AppColors.primary,
    ),
    CertificateItem(
      title: 'OpenEnv Hackathon — RL Agent Environment',
      organization: 'OpenEnv / Python AI',
      date: '2026',
      credentialType: 'Hackathon Build',
      summary:
          'Engineered and shipped snake-openenv in Python for reinforcement learning agent evaluation, reward shaping, and benchmark loops.',
      skills: ['Python', 'RL Agents', 'Simulation', 'Benchmarks'],
      icon: Icons.emoji_events_outlined,
      color: AppColors.secondary,
    ),
    CertificateItem(
      title: 'Ethical Hacking & Cyber Security Foundations',
      organization: 'Security & Penetration Testing Track',
      date: '2026',
      credentialType: 'Security Track',
      summary:
          'Hands-on foundations in reconnaissance, vulnerability assessment, phishing analysis, network defense, and Kali Linux hardening.',
      skills: ['Kali Linux', 'Recon', 'Phishing Defense', 'Hardening'],
      icon: Icons.verified_user_outlined,
      color: AppColors.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 980;
    final hPad = isWide ? 48.0 : 20.0;

    return DraftingCanvas(
      scrollOffset: widget.scrollOffset,
      showGrid: false,
      showDots: true,
      showCrosshairs: false,
      child: Column(
        children: [
          SectionRule(
            label: 'Credentials',
            maxWidth: 1360,
            padding: EdgeInsets.symmetric(horizontal: hPad),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              isWide ? 84 : 56,
              hPad,
              isWide ? 104 : 68,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlueprintHeader(
                      eyebrow: 'Credentials',
                      indexLabel: '05',
                      title:
                          'Verified milestones across security, AI, and engineering.',
                      subtitle:
                          'Select any credential folio to inspect skills covered, track focus, and issue metadata.',
                      trailing: SpecTag(
                        label:
                            '${_items.length.toString().padLeft(2, '0')} VERIFIED TRACKS',
                        color: AppColors.success,
                        showDot: true,
                        uppercase: true,
                      ),
                    ),
                    SizedBox(height: isWide ? 48 : 32),
                    if (isWide)
                      _buildHorizontalLedger(context)
                    else
                      _buildVerticalSpine(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalLedger(BuildContext context) {
    final border = AppColors.borderOf(context);
    final bg = AppColors.bgOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Crisp architectural milestone rail with year markers and stem ticks
        SizedBox(
          height: 52,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 26,
                child: Container(height: 1, color: border),
              ),
              Row(
                children: [
                  for (int i = 0; i < _items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 22),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '0${i + 1} · ${_items[i].date}',
                            style: AppTheme.mono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMutedOf(context),
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _items[i].color,
                              borderRadius: BorderRadius.circular(2.5),
                              border: Border.all(color: bg, width: 2),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              width: 1,
                              color: border,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < _items.length; i++) ...[
                if (i > 0) const SizedBox(width: 22),
                Expanded(
                  child: StaggerReveal(
                    delayMs: i * 90,
                    child: _CertificateLedgerCard(
                      cert: _items[i],
                      indexNumber: i + 1,
                      stretchHeight: true,
                      onTap: () =>
                          _showCertificatePopup(context, _items[i], i + 1),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalSpine(BuildContext context) {
    final border = AppColors.borderOf(context);
    final bg = AppColors.bgOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < _items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      // Continuous spine segment (uses Positioned, no Expanded inside IntrinsicHeight)
                      Positioned(
                        top: i == 0 ? 30 : 0,
                        bottom: i == _items.length - 1 ? null : 0,
                        height: i == _items.length - 1 ? 30 : null,
                        child: Container(width: 1, color: border),
                      ),
                      Positioned(
                        top: 24,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _items[i].color,
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: bg, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < _items.length - 1 ? 18 : 0,
                    ),
                    child: StaggerReveal(
                      delayMs: i * 80,
                      child: _CertificateLedgerCard(
                        cert: _items[i],
                        indexNumber: i + 1,
                        stretchHeight: false,
                        onTap: () =>
                            _showCertificatePopup(context, _items[i], i + 1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showCertificatePopup(
    BuildContext context,
    CertificateItem cert,
    int indexNumber,
  ) {
    final idxLabel = indexNumber.toString().padLeft(2, '0');

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Certificate Preview',
      barrierColor: Colors.black.withValues(
        alpha: AppColors.isDark(context) ? 0.74 : 0.45,
      ),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, _) {
        final screenWidth = MediaQuery.of(ctx).size.width;
        final screenHeight = MediaQuery.of(ctx).size.height;
        final isCompactModal = screenWidth < 500;
        final surface = AppColors.surfaceOf(ctx);
        final recessed = AppColors.recessedOf(ctx);
        final border = AppColors.borderOf(ctx);
        final strongBorder = AppColors.strongBorderOf(ctx);
        final accentInk = _certAccentInkOf(ctx, cert.color);

        final bannerContent = isCompactModal
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CertEmblem(cert: cert, size: 54, iconSize: 26),
                  const SizedBox(height: 14),
                  SpecTag(
                    label: cert.credentialType,
                    color: cert.color,
                    uppercase: true,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Issued ${cert.date}',
                    style: AppTheme.mono(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryOf(ctx),
                    ),
                  ),
                  Text(
                    'Nitin Mahadev · nithrium',
                    style: AppTheme.mono(
                      fontSize: 11,
                      color: AppColors.textMutedOf(ctx),
                    ),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _CertEmblem(cert: cert, size: 64, iconSize: 30),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SpecTag(
                          label: cert.credentialType,
                          color: cert.color,
                          uppercase: true,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Issued ${cert.date}',
                          style: AppTheme.mono(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryOf(ctx),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Nitin Mahadev · nithrium',
                          style: AppTheme.mono(
                            fontSize: 11.5,
                            color: AppColors.textMutedOf(ctx),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 600,
                    maxHeight: screenHeight * 0.86,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: strongBorder, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: AppColors.isDark(ctx) ? 0.55 : 0.16,
                          ),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Pinned folio header
                          Container(
                            padding: EdgeInsets.fromLTRB(
                              isCompactModal ? 18 : 24,
                              14,
                              14,
                              14,
                            ),
                            decoration: BoxDecoration(
                              color: surface,
                              border: Border(
                                bottom: BorderSide(color: border, width: 1),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: cert.color,
                                        borderRadius:
                                            BorderRadius.circular(1.5),
                                      ),
                                    ),
                                    Text(
                                      'CREDENTIAL FOLIO // $idxLabel',
                                      style: AppTheme.mono(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMutedOf(ctx),
                                        letterSpacing: 0.9,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  width: 34,
                                  height: 34,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    tooltip: 'Close preview',
                                    style: IconButton.styleFrom(
                                      backgroundColor: recessed,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                          color: border,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    onPressed: () => Navigator.pop(ctx),
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: 17,
                                      color: AppColors.textPrimaryOf(ctx),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Scrollable body
                          Flexible(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.all(isCompactModal ? 18 : 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Architectural credential masthead
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: recessed,
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: border, width: 1),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: IntrinsicHeight(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Container(
                                              width: 4,
                                              color: cert.color,
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(18),
                                                child: bannerContent,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    cert.title,
                                    style: AppTheme.heading(
                                      fontSize: isCompactModal ? 20 : 23,
                                      color: AppColors.textPrimaryOf(ctx),
                                      letterSpacing: -0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    cert.organization,
                                    style: AppTheme.mono(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: accentInk,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Divider(height: 1, color: border),
                                  const SizedBox(height: 16),
                                  Text(
                                    'TRACK SUMMARY',
                                    style: AppTheme.mono(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMutedOf(ctx),
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cert.summary,
                                    style: Theme.of(ctx)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          color: AppColors.textSecondaryOf(ctx),
                                        ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'COMPETENCIES COVERED',
                                    style: AppTheme.mono(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMutedOf(ctx),
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: cert.skills
                                        .map(
                                          (skill) => SpecTag(
                                            label: skill,
                                            color: cert.color,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Pinned bottom action bar
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompactModal ? 18 : 24,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: recessed,
                              border: Border(
                                top: BorderSide(color: border, width: 1),
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: TacticalButton(
                                label: 'Close Preview',
                                icon: Icons.check_rounded,
                                compact: true,
                                onPressed: () => Navigator.pop(ctx),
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
          ),
        );
      },
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      ),
    );
  }
}

Color _certAccentInkOf(BuildContext context, Color accent) {
  return AppColors.isDark(context)
      ? Color.lerp(accent, const Color(0xFFFFFFFF), 0.22)!
      : Color.lerp(accent, AppColors.lightTextPrimary, 0.14)!;
}

class _CertEmblem extends StatelessWidget {
  final CertificateItem cert;
  final double size;
  final double iconSize;

  const _CertEmblem({
    required this.cert,
    required this.size,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cert.color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: cert.color.withValues(alpha: isDark ? 0.42 : 0.3),
          width: 1,
        ),
      ),
      child: Icon(
        cert.icon,
        color: _certAccentInkOf(context, cert.color),
        size: iconSize,
      ),
    );
  }
}

class _CertificateLedgerCard extends StatefulWidget {
  final CertificateItem cert;
  final int indexNumber;
  final bool stretchHeight;
  final VoidCallback onTap;

  const _CertificateLedgerCard({
    required this.cert,
    required this.indexNumber,
    required this.stretchHeight,
    required this.onTap,
  });

  @override
  State<_CertificateLedgerCard> createState() => _CertificateLedgerCardState();
}

class _CertificateLedgerCardState extends State<_CertificateLedgerCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cert = widget.cert;
    final border = AppColors.borderOf(context);
    final accentInk = _certAccentInkOf(context, cert.color);
    final idxLabel = widget.indexNumber.toString().padLeft(2, '0');

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SheetCard(
        accentColor: cert.color,
        showTopAccentBar: false,
        showCornerTicks: true,
        padding: const EdgeInsets.all(24),
        onTap: widget.onTap,
        child: Column(
          mainAxisSize:
              widget.stretchHeight ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CertEmblem(cert: cert, size: 46, iconSize: 22),
                    SpecTag(
                      label: cert.date,
                      color: cert.color,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '$idxLabel // ${cert.credentialType.toUpperCase()}',
                  style: AppTheme.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: accentInk,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cert.title,
                  style: AppTheme.display(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.45,
                    height: 1.18,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  cert.organization,
                  style: AppTheme.mono(
                    fontSize: 11.5,
                    color: AppColors.textMutedOf(context),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  cert.summary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondaryOf(context),
                      ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: cert.skills
                        .map((s) => SpecTag(label: s, color: cert.color))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: border),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Inspect Folio',
                        style: AppTheme.mono(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _hovered
                              ? accentInk
                              : AppColors.textPrimaryOf(context),
                        ),
                      ),
                      Icon(
                        Icons.arrow_outward_rounded,
                        size: 15,
                        color: _hovered
                            ? accentInk
                            : AppColors.textMutedOf(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
