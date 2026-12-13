import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

class CertificateItem {
  final String title;
  final String organization;
  final String date;
  final String summary;
  final IconData icon;
  final Color color;

  const CertificateItem({
    required this.title,
    required this.organization,
    required this.date,
    required this.summary,
    required this.icon,
    required this.color,
  });
}

class CertificatesSection extends StatelessWidget {
  const CertificatesSection({super.key});

  static const List<CertificateItem> _items = [
    CertificateItem(
      title: 'Ethical Hacking & Cyber Security Foundations',
      organization: 'Security & Penetration Testing Track',
      date: '2026',
      summary:
          'Hands-on foundations in reconnaissance, vulnerability assessment, phishing analysis, and Linux system hardening.',
      icon: Icons.verified_user_outlined,
      color: AppColors.success,
    ),
    CertificateItem(
      title: 'Flutter & Dart Cross-Platform Engineering',
      organization: 'Mobile & Web Architecture',
      date: '2025',
      summary:
          'Production Flutter UI/UX, state management, responsive web layouts, and Supabase Postgres/Auth integration.',
      icon: Icons.flutter_dash_rounded,
      color: AppColors.accent,
    ),
    CertificateItem(
      title: 'OpenEnv Hackathon — RL Agent Environment',
      organization: 'OpenEnv / Python AI',
      date: '2026',
      summary:
          'Designed and shipped snake-openenv in Python for reinforcement learning agent training and benchmarking.',
      icon: Icons.emoji_events_outlined,
      color: AppColors.secondary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cols = width >= 1020 ? 3 : (width >= 680 ? 2 : 1);

    return RevealSection(
      delayMs: 140,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: '05 // CERTIFICATIONS & CREDENTIALS',
                  title: 'Certificates & Recognition',
                  subtitle:
                      'Verified learning milestones across cybersecurity, Flutter engineering, and AI hackathons.',
                ),
                const SizedBox(height: 32),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    mainAxisExtent: 255,
                  ),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final cert = _items[index];
                    return GlassHoverCard(
                      glowColor: cert.color,
                      onTap: () => _showCertificatePopup(context, cert),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(11),
                                decoration: BoxDecoration(
                                  color: cert.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(cert.icon, color: cert.color),
                              ),
                              const Spacer(),
                              TechBadge(label: cert.date, color: cert.color),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            cert.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            cert.organization,
                            style: AppTheme.mono(
                              fontSize: 12,
                              color: cert.color,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Text(
                            'Click to preview credential →',
                            style: AppTheme.mono(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCertificatePopup(BuildContext context, CertificateItem cert) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Certificate Preview',
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (ctx, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: GlassHoverCard(
              glowColor: cert.color,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          cert.color.withValues(alpha: 0.25),
                          AppColors.surface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: cert.color.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Center(
                      child: Icon(cert.icon, size: 52, color: cert.color),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TechBadge(label: cert.date, color: cert.color),
                  const SizedBox(height: 10),
                  Text(
                    cert.title,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cert.organization,
                    style: AppTheme.mono(fontSize: 12.5, color: cert.color),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cert.summary,
                    style: Theme.of(ctx).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GradientButton(
                      label: 'Close',
                      icon: Icons.check_rounded,
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(anim),
          child: child,
        ),
      ),
    );
  }
}
