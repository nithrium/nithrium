import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'brand_icons.dart';
import 'portfolio_widgets.dart';

/// Architectural split dossier contact panel over a clean procedural drafting grid
/// with hairline-divided direct channel ledger, copy/compose email action,
/// location specification block, and sharp-bordered inquiry form.
class ContactSection extends StatelessWidget {
  final ProfileSettings profile;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController subjectCtrl;
  final TextEditingController messageCtrl;
  final bool sending;
  final double scrollOffset;
  final VoidCallback onSubmit;

  const ContactSection({
    super.key,
    required this.profile,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.subjectCtrl,
    required this.messageCtrl,
    required this.sending,
    this.scrollOffset = 0,
    required this.onSubmit,
  });

  String _linkedInHandle(String url) {
    final trimmed = url.trim();
    final marker = '/in/';
    final idx = trimmed.indexOf(marker);
    if (idx != -1) {
      final tail = trimmed.substring(idx + marker.length).split('/').first;
      final clean = tail.split('?').first.trim();
      if (clean.isNotEmpty) return clean;
    }
    return 'nitin-mahadev';
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 960;
    final borderColor = AppColors.borderOf(context);

    return DraftingCanvas(
      scrollOffset: scrollOffset,
      showGrid: true,
      showDots: false,
      showCrosshairs: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionRule(
            maxWidth: 1320,
            padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 22),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48 : 22,
              vertical: isWide ? 96 : 64,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BlueprintHeader(
                      eyebrow: 'Contact & Inquiries',
                      indexLabel: '06',
                      title: "Let's build something extraordinary.",
                      subtitle:
                          'Open to engineering internships, AI collaborations, full-stack product builds, and security research.',
                    ),
                    const SizedBox(height: 40),
                    StaggerReveal(
                      child: SheetCard(
                        borderRadius: 12,
                        elevated: true,
                        showCornerTicks: true,
                        padding: EdgeInsets.zero,
                        child: isWide
                            ? IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: _buildDossierPane(
                                        context,
                                        isWide: true,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      color: borderColor,
                                    ),
                                    Expanded(
                                      flex: 6,
                                      child: _buildFormPane(
                                        context,
                                        isWide: true,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildDossierPane(context, isWide: false),
                                  Container(
                                    height: 1,
                                    width: double.infinity,
                                    color: borderColor,
                                  ),
                                  _buildFormPane(context, isWide: false),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDossierPane(BuildContext context, {required bool isWide}) {
    final borderColor = AppColors.borderOf(context);
    final textPrimary = AppColors.textPrimaryOf(context);
    final textSecondary = AppColors.textSecondaryOf(context);
    final textMuted = AppColors.textMutedOf(context);

    return Padding(
      padding: EdgeInsets.all(isWide ? 36 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    const SpecTag(
                      label: 'OPEN FOR INTERNSHIPS & ROLES',
                      showDot: true,
                      color: AppColors.success,
                    ),
                    Text(
                      'DOSSIER // 06-A',
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        color: textMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Start a conversation',
                style: AppTheme.heading(
                  fontSize: isWide ? 28 : 24,
                  letterSpacing: -0.7,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Reach out directly through the channels below or dispatch a brief message using the inquiry sheet.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
              // Hairline-divided Direct Channels Ledger
              Row(
                children: [
                  Text(
                    'DIRECT CHANNELS',
                    style: AppTheme.mono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: textMuted,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Container(height: 1, color: borderColor)),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bgOf(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ChannelLedgerRow(
                      index: '01',
                      icon: Icons.mail_outline_rounded,
                      accent: AppColors.primary,
                      label: 'EMAIL',
                      value: profile.email,
                      onTap: () => launchExternalUrl(
                        'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                      ),
                      trailing: Tooltip(
                        message: 'Copy email address',
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: profile.email),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Email copied!',
                                    style: TextStyle(
                                      color: Color(0xFFFFFFFF),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceOf(context),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: borderColor),
                              ),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 14.5,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(height: 1, color: borderColor),
                    _ChannelLedgerRow(
                      index: '02',
                      icon: Icons.public_rounded,
                      accent: AppColors.secondary,
                      label: 'WEBSITE',
                      value: profile.websiteUrl
                          .replaceFirst(RegExp(r'^https?://'), '')
                          .replaceAll(RegExp(r'/$'), ''),
                      onTap: () => launchExternalUrl(profile.websiteUrl),
                    ),
                    Container(height: 1, color: borderColor),
                    _ChannelLedgerRow(
                      index: '03',
                      iconWidget: GitHubIcon(
                        size: 16,
                        color: textPrimary,
                      ),
                      accent: AppColors.primary,
                      label: 'GITHUB',
                      value: 'github.com/${profile.handle}',
                      onTap: () => launchExternalUrl(profile.githubUrl),
                    ),
                    Container(height: 1, color: borderColor),
                    _ChannelLedgerRow(
                      index: '04',
                      iconWidget: const LinkedInIcon(size: 16),
                      accent: AppColors.secondary,
                      label: 'LINKEDIN',
                      value: _linkedInHandle(profile.linkedinUrl),
                      onTap: () => launchExternalUrl(profile.linkedinUrl),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Tactile Location Spec Block
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.recessedOf(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BASE LOCATION',
                        style: AppTheme.mono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.location,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'IST (UTC +05:30) • Remote & On-Site',
                        style: AppTheme.mono(
                          fontSize: 11,
                          color: textSecondary,
                          letterSpacing: 0.1,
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
        ],
      ),
    );
  }

  Widget _buildFormPane(BuildContext context, {required bool isWide}) {
    final textPrimary = AppColors.textPrimaryOf(context);
    final textSecondary = AppColors.textSecondaryOf(context);
    final textMuted = AppColors.textMutedOf(context);
    final borderColor = AppColors.borderOf(context);

    return Padding(
      padding: EdgeInsets.all(isWide ? 36 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'FORM // 06-B',
                style: AppTheme.mono(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: textMuted,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 1, color: borderColor)),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Send a Message',
            style: AppTheme.heading(
              fontSize: isWide ? 24 : 21,
              letterSpacing: -0.5,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Messages go straight to my private inbox.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: textSecondary,
                ),
          ),
          const SizedBox(height: 24),
          if (isWide)
            Row(
              children: [
                Expanded(
                  child: _ArchitecturalField(
                    controller: nameCtrl,
                    label: 'Your Name',
                    hint: 'Jane Doe',
                    icon: Icons.person_outline_rounded,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _ArchitecturalField(
                    controller: emailCtrl,
                    label: 'Your Email',
                    hint: 'jane@example.com',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ],
            )
          else ...[
            _ArchitecturalField(
              controller: nameCtrl,
              label: 'Your Name',
              hint: 'Jane Doe',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            _ArchitecturalField(
              controller: emailCtrl,
              label: 'Your Email',
              hint: 'jane@example.com',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
          const SizedBox(height: 14),
          _ArchitecturalField(
            controller: subjectCtrl,
            label: 'Subject',
            hint: 'Internship / Collaboration / Inquiry',
            icon: Icons.subject_rounded,
          ),
          const SizedBox(height: 14),
          _ArchitecturalField(
            controller: messageCtrl,
            label: 'Message',
            hint: 'Tell me about your project or role...',
            icon: Icons.chat_bubble_outline_rounded,
            maxLines: 5,
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: borderColor),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              TacticalButton(
                label: sending ? 'Sending...' : 'Send Message',
                iconWidget: sending
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFFFFFF),
                        ),
                      )
                    : null,
                icon: Icons.send_rounded,
                onPressed: sending ? null : onSubmit,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'AVG RESPONSE < 24H',
                    style: AppTheme.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: textMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChannelLedgerRow extends StatefulWidget {
  final String index;
  final IconData? icon;
  final Widget? iconWidget;
  final Color accent;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  const _ChannelLedgerRow({
    required this.index,
    this.icon,
    this.iconWidget,
    required this.accent,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  @override
  State<_ChannelLedgerRow> createState() => _ChannelLedgerRowState();
}

class _ChannelLedgerRowState extends State<_ChannelLedgerRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppColors.textPrimaryOf(context);
    final textMuted = AppColors.textMutedOf(context);
    final borderColor = AppColors.borderOf(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: _hovered
            ? AppColors.recessedOf(context)
            : AppColors.bgOf(context),
        child: InkWell(
          onTap: widget.onTap,
          splashColor: widget.accent.withValues(alpha: 0.08),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Text(
                  widget.index,
                  style: AppTheme.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: _hovered ? widget.accent : textMuted,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _hovered
                          ? widget.accent.withValues(alpha: 0.65)
                          : borderColor,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: widget.iconWidget ??
                        Icon(
                          widget.icon,
                          size: 16,
                          color: _hovered ? widget.accent : textPrimary,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: AppTheme.mono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: textMuted,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        widget.value,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (widget.trailing != null)
                  widget.trailing!
                else
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 15.5,
                    color: _hovered ? widget.accent : textMuted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArchitecturalField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const _ArchitecturalField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  State<_ArchitecturalField> createState() => _ArchitecturalFieldState();
}

class _ArchitecturalFieldState extends State<_ArchitecturalField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = AppColors.borderOf(context);
    final textPrimary = AppColors.textPrimaryOf(context);
    final textSecondary = AppColors.textSecondaryOf(context);
    final textMuted = AppColors.textMutedOf(context);
    final isMultiline = widget.maxLines > 1;

    final fillColor = _focused
        ? AppColors.surfaceOf(context)
        : AppColors.bgOf(context);

    return TextField(
      focusNode: _focusNode,
      controller: widget.controller,
      maxLines: widget.maxLines,
      keyboardType: widget.keyboardType,
      cursorColor: AppColors.primary,
      style: TextStyle(
        color: textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        alignLabelWithHint: isMultiline,
        filled: true,
        fillColor: fillColor,
        labelStyle: TextStyle(
          color: textMuted,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        floatingLabelStyle: AppTheme.mono(
          color: _focused ? AppColors.primary : textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        hintStyle: TextStyle(
          color: textMuted.withValues(alpha: 0.78),
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: isMultiline
            ? null
            : Icon(
                widget.icon,
                size: 17.5,
                color: _focused ? AppColors.primary : textMuted,
              ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: isMultiline ? 16 : 14,
          vertical: isMultiline ? 15 : 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Architectural technical colophon footer with crisp top hairline,
/// Signal Orange registration tick, plain wordmark lockup, hairline-bordered
/// social buttons, and Back-to-Top tactile action.
class PortfolioFooter extends StatelessWidget {
  final ProfileSettings profile;
  final double scrollOffset;
  final VoidCallback onBackToTop;
  final VoidCallback onAdminTap;

  const PortfolioFooter({
    super.key,
    required this.profile,
    this.scrollOffset = 0,
    required this.onBackToTop,
    required this.onAdminTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 820;
    final borderColor = AppColors.borderOf(context);
    final textPrimary = AppColors.textPrimaryOf(context);
    final textSecondary = AppColors.textSecondaryOf(context);
    final textMuted = AppColors.textMutedOf(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top 1px structural hairline + Signal Orange micro registration tick
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                height: 1,
                width: double.infinity,
                color: borderColor,
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 48 : 22,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 44,
                        height: 3,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              isWide ? 48 : 22,
              isWide ? 36 : 28,
              isWide ? 48 : 22,
              isWide ? 32 : 26,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 24,
                        runSpacing: 20,
                        children: [
                          // Plain nithrium brand lockup
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(7),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    width: 38,
                                    height: 38,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile.handle,
                                      style: AppTheme.display(
                                        fontSize: 20,
                                        letterSpacing: -0.5,
                                        color: textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '3rd Sem CSE • ${profile.location}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontSize: 12,
                                            color: textSecondary,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // Hairline social buttons & Back to Top
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 10,
                            children: [
                              _ColophonIconButton(
                                tooltip: 'GitHub',
                                onTap: () => launchExternalUrl(
                                  profile.githubUrl,
                                ),
                                child: GitHubIcon(
                                  size: 17,
                                  color: textPrimary,
                                ),
                              ),
                              _ColophonIconButton(
                                tooltip: 'LinkedIn',
                                onTap: () => launchExternalUrl(
                                  profile.linkedinUrl,
                                ),
                                child: const LinkedInIcon(size: 17),
                              ),
                              _ColophonIconButton(
                                tooltip: 'Email',
                                onTap: () => launchExternalUrl(
                                  'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                                ),
                                child: Icon(
                                  Icons.mail_outline_rounded,
                                  size: 17,
                                  color: textPrimary,
                                ),
                              ),
                              _ColophonIconButton(
                                tooltip: 'Admin Portal',
                                onTap: onAdminTap,
                                child: Icon(
                                  Icons.lock_outline_rounded,
                                  size: 16.5,
                                  color: textSecondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              TacticalButton(
                                label: 'Back to Top',
                                icon: Icons.arrow_upward_rounded,
                                secondary: true,
                                compact: true,
                                onPressed: onBackToTop,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      height: 1,
                      width: double.infinity,
                      color: borderColor,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          Text(
                            '© ${DateTime.now().year} ${profile.fullName}. All rights reserved.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 12.5,
                                  color: textMuted,
                                ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'nithrium.duckdns.org',
                                style: AppTheme.mono(
                                  fontSize: 11.5,
                                  color: textMuted,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColophonIconButton extends StatefulWidget {
  final String tooltip;
  final Widget child;
  final VoidCallback onTap;

  const _ColophonIconButton({
    required this.tooltip,
    required this.child,
    required this.onTap,
  });

  @override
  State<_ColophonIconButton> createState() => _ColophonIconButtonState();
}

class _ColophonIconButtonState extends State<_ColophonIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = AppColors.borderOf(context);
    final strongBorder = AppColors.strongBorderOf(context);

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: _hovered
              ? AppColors.recessedOf(context)
              : AppColors.bgOf(context),
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(8),
            splashColor: AppColors.primary.withValues(alpha: 0.08),
            highlightColor: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _hovered ? strongBorder : borderColor,
                  width: 1,
                ),
              ),
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
