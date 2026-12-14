import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: '06 // CONNECT',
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
                      child: GlassHoverCard(
                        glowColor: AppColors.accent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Direct Channels',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 18),
                            _ContactChannel(
                              icon: Icons.mail_outline_rounded,
                              label: 'Email',
                              value: profile.email,
                              onTap: () => launchExternalUrl(
                                'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                              ),
                            ),
                            _ContactChannel(
                              icon: Icons.public_rounded,
                              label: 'Website',
                              value: profile.websiteUrl,
                              onTap: () => launchExternalUrl(profile.websiteUrl),
                            ),
                            _ContactChannel(
                              icon: Icons.code_rounded,
                              label: 'GitHub',
                              value: 'github.com/${profile.handle}',
                              onTap: () => launchExternalUrl(profile.githubUrl),
                            ),
                            _ContactChannel(
                              icon: Icons.work_outline_rounded,
                              label: 'LinkedIn',
                              value: 'nitin-mahadev',
                              onTap: () =>
                                  launchExternalUrl(profile.linkedinUrl),
                            ),
                            _ContactChannel(
                              icon: Icons.location_on_outlined,
                              label: 'Location',
                              value: profile.location,
                              onTap: () {},
                            ),
                          ],
                        ),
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
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactChannel({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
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
              child: Icon(icon, size: 17, color: AppColors.accent),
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
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class PortfolioFooter extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 1.5,
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppGradients.primary),
        ),
        Container(
          width: double.infinity,
          color: AppColors.surface.withValues(alpha: 0.65),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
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
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 26,
                          height: 26,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppGradients.primary.createShader(b),
                        child: Text(
                          '<${profile.handle}/>',
                          style: AppTheme.mono(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '© ${DateTime.now().year} ${profile.fullName} • Flutter + Supabase',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'GitHub',
                        onPressed: () => launchExternalUrl(profile.githubUrl),
                        icon: const Icon(Icons.code_rounded, size: 19),
                      ),
                      IconButton(
                        tooltip: 'LinkedIn',
                        onPressed: () => launchExternalUrl(profile.linkedinUrl),
                        icon: const Icon(Icons.work_outline_rounded, size: 19),
                      ),
                      TextButton.icon(
                        onPressed: onAdminTap,
                        icon: const Icon(Icons.lock_outline_rounded, size: 15),
                        label: const Text('Admin'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: onBackToTop,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.glassBorder),
                          foregroundColor: AppColors.textPrimary,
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
