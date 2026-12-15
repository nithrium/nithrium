import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';
import 'brand_icons.dart';

class ContactSection extends StatelessWidget {
  final ProfileSettings profile;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController subjectCtrl;
  final TextEditingController messageCtrl;
  final bool sending;
  final VoidCallback onSubmit;

  const ContactSection({
    super.key,
    required this.profile,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.subjectCtrl,
    required this.messageCtrl,
    required this.sending,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return RevealSection(
      delayMs: 140,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: 'CONNECT',
                  title: 'Contact & Inquiries',
                  subtitle:
                      'Open to internships, full-stack engineering, AI collaborations, and security research.',
                ),
                const SizedBox(height: 32),
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: isWide ? 4 : 0,
                      child: Column(
                        children: [
                          GlassHoverCard(
                            glowColor: AppColors.accent,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Direct Channels',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 16),
                                _ContactChannel(
                                  icon: Icons.mail_outline_rounded,
                                  label: 'Email (tap to compose or copy)',
                                  value: profile.email,
                                  onTap: () => launchExternalUrl(
                                    'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Copy email',
                                    icon: const Icon(Icons.copy_rounded, size: 16),
                                    onPressed: () {
                                      Clipboard.setData(
                                          ClipboardData(text: profile.email));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Email copied!'),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                _ContactChannel(
                                  icon: Icons.public_rounded,
                                  label: 'Website',
                                  value: profile.websiteUrl,
                                  onTap: () =>
                                      launchExternalUrl(profile.websiteUrl),
                                ),
                                _ContactChannel(
                                  iconWidget: GitHubIcon(
                                    size: 17,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.white
                                        : AppColors.lightTextPrimary,
                                  ),
                                  label: 'GitHub',
                                  value: 'github.com/${profile.handle}',
                                  onTap: () =>
                                      launchExternalUrl(profile.githubUrl),
                                ),
                                _ContactChannel(
                                  iconWidget: const LinkedInIcon(size: 17),
                                  label: 'LinkedIn',
                                  value: 'nitin-mahadev',
                                  onTap: () =>
                                      launchExternalUrl(profile.linkedinUrl),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          GlassHoverCard(
                            glowColor: AppColors.sky,
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.button,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.location,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(fontSize: 16),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'IST (UTC +05:30) • Remote & On-Site Ready',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isWide)
                      const SizedBox(width: 24)
                    else
                      const SizedBox(height: 24),
                    Expanded(
                      flex: isWide ? 6 : 0,
                      child: GlassHoverCard(
                        glowColor: AppColors.primary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Send a Message',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: nameCtrl,
                              decoration:
                                  const InputDecoration(labelText: 'Your Name'),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Your Email',
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: subjectCtrl,
                              decoration:
                                  const InputDecoration(labelText: 'Subject'),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: messageCtrl,
                              maxLines: 4,
                              decoration:
                                  const InputDecoration(labelText: 'Message'),
                            ),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: GradientButton(
                                label: sending ? 'Sending...' : 'Send Message',
                                icon: Icons.send_rounded,
                                onPressed: sending ? () {} : onSubmit,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactChannel extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  const _ContactChannel({
    this.icon,
    this.iconWidget,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: iconWidget ?? Icon(icon, size: 17, color: AppColors.sky),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTheme.mono(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class PortfolioFooter extends StatefulWidget {
  final ProfileSettings profile;
  final VoidCallback onBackToTop;
  final VoidCallback onAdminTap;

  const PortfolioFooter({
    super.key,
    required this.profile,
    required this.onBackToTop,
    required this.onAdminTap,
  });

  @override
  State<PortfolioFooter> createState() => _PortfolioFooterState();
}

class _PortfolioFooterState extends State<PortfolioFooter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        SizedBox(
          height: 36,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _waveCtrl,
            builder: (_, __) => CustomPaint(
              painter: _WaveDividerPainter(progress: _waveCtrl.value),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          color: (isDark ? AppColors.surface : AppColors.lightSurface)
              .withValues(alpha: 0.78),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 20,
                runSpacing: 14,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 34,
                          height: 34,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.profile.handle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '© ${DateTime.now().year} ${widget.profile.fullName}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'GitHub',
                        onPressed: () =>
                            launchExternalUrl(widget.profile.githubUrl),
                        icon: GitHubIcon(
                          size: 19,
                          color: isDark
                              ? Colors.white
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'LinkedIn',
                        onPressed: () =>
                            launchExternalUrl(widget.profile.linkedinUrl),
                        icon: const LinkedInIcon(size: 19),
                      ),
                      TextButton.icon(
                        onPressed: widget.onAdminTap,
                        icon: const Icon(Icons.lock_outline_rounded, size: 15),
                        label: const Text('Admin'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: widget.onBackToTop,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.glassBorder),
                        ),
                        icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                        label: const Text('Top'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WaveDividerPainter extends CustomPainter {
  final double progress;

  const _WaveDividerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 12) {
      final y = size.height * 0.5 +
          math.sin((x / size.width * 3 * math.pi) + progress * 2 * math.pi) *
              10;
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x332563EB),
          Color(0x338B5CF6),
          Color(0x3306B6D4),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaveDividerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
