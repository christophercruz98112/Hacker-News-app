import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_translations.dart';
import '../theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _email = '70382983b@gmail.com';
  static const _github = 'https://github.com/Sera3829';
  static const _githubRepo = 'https://github.com/Sera3829/Hacker-News-app';
  static const _linkedin =
      'https://www.linkedin.com/in/s%C3%A9raphin-kabore-010b41291/';
  static const _apk =
      'https://github.com/Sera3829/Hacker-News-app/releases/download/v1.1/Hacker.News.apk';

  // --split-per-abi préfixe le versionCode par ABI (arm64-v8a → 2000 + n) :
  // on affiche le numéro de build d'origine, pas « 2007 ».
  String _formatVersion(PackageInfo info) {
    final raw = int.tryParse(info.buildNumber) ?? 0;
    final build = raw >= 1000 ? raw % 1000 : raw;
    return '${info.version} (build $build)';
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _copyEmail(BuildContext context, String msg) async {
    await Clipboard.setData(const ClipboardData(text: _email));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      appBar: AppBar(
        title: Text(t.get('about_title')),
        backgroundColor: AppColors.bg(isDark),
        foregroundColor: AppColors.textPrimary(isDark),
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 24),
          // Version lue depuis le package : la constante codée en dur
          // affichait « 1.1.0 » quel que soit l'APK réellement installé.
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) => _AppHeader(
              t: t,
              isDark: isDark,
              version: snapshot.hasData
                  ? _formatVersion(snapshot.data!)
                  : '…',
            ),
          ),
          const SizedBox(height: 28),

          _SectionLabel(text: t.get('about_section_app'), isDark: isDark),
          _SectionCard(isDark: isDark, children: [
            _Row(
              isDark: isDark,
              icon: Icons.system_update_alt,
              label: t.get('about_download_apk'),
              onTap: () => _launch(_apk),
            ),
            _Row(
              isDark: isDark,
              icon: Icons.code,
              label: t.get('about_source_code'),
              value: 'GitHub',
              onTap: () => _launch(_githubRepo),
            ),
            _Row(
              isDark: isDark,
              icon: Icons.description_outlined,
              label: t.get('about_license'),
              value: 'MIT',
              onTap: () => _launch(_githubRepo),
              isLast: true,
            ),
          ]),
          const SizedBox(height: 24),

          _SectionLabel(text: t.get('about_section_dev'), isDark: isDark),
          _SectionCard(isDark: isDark, children: [
            _DevRow(t: t, isDark: isDark),
            Builder(
              builder: (ctx) => _Row(
                isDark: isDark,
                icon: Icons.mail_outline,
                label: _email,
                trailing: Icon(Icons.copy_rounded,
                    size: 16, color: AppColors.textMuted(isDark)),
                onTap: () => _copyEmail(ctx, t.get('about_email_copied')),
              ),
            ),
            _Row(
              isDark: isDark,
              icon: Icons.code,
              label: 'GitHub',
              value: 'Sera3829',
              onTap: () => _launch(_github),
            ),
            _Row(
              isDark: isDark,
              icon: Icons.business_center_outlined,
              label: 'LinkedIn',
              onTap: () => _launch(_linkedin),
              isLast: true,
            ),
          ]),
          const SizedBox(height: 32),

          Center(
            child: Text(
              '${t.get('about_footer')} · © ${DateTime.now().year} ${t.get('about_name')}',
              style: TextStyle(
                  fontSize: 12, color: AppColors.textMuted(isDark)),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─── En-tête : icône, nom, version ─────────────────────────────────────────

class _AppHeader extends StatelessWidget {
  final Translations t;
  final bool isDark;
  final String version;
  const _AppHeader(
      {required this.t, required this.isDark, required this.version});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.orange,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text('Y',
              style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ),
      ),
      const SizedBox(height: 14),
      Text(t.get('app_title'),
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary(isDark))),
      const SizedBox(height: 4),
      Text('${t.get('about_version')} $version',
          style: TextStyle(
              fontSize: 13, color: AppColors.textMuted(isDark))),
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          t.get('about_description'),
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textMuted(isDark)),
        ),
      ),
    ]);
  }
}

// ─── Sections ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionLabel({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppColors.textMuted(isDark),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;
  const _SectionCard({required this.isDark, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

// ─── Ligne développeur (nom + rôle) ────────────────────────────────────────

class _DevRow extends StatelessWidget {
  final Translations t;
  final bool isDark;
  const _DevRow({required this.t, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(color: AppColors.border(isDark), width: 0.5)),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.orange.withValues(alpha: 0.15),
          child: Text(
            t.get('about_name').isNotEmpty
                ? t.get('about_name')[0].toUpperCase()
                : '?',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.orange),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.get('about_name'),
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary(isDark))),
            const SizedBox(height: 2),
            Text(t.get('about_role'),
                style: TextStyle(
                    fontSize: 12.5, color: AppColors.textMuted(isDark))),
          ]),
        ),
      ]),
    );
  }
}

// ─── Ligne standard ────────────────────────────────────────────────────────

class _Row extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool isLast;
  const _Row({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.trailing,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(
                    bottom: BorderSide(
                        color: AppColors.border(isDark), width: 0.5)),
          ),
          child: Row(children: [
            Icon(icon, size: 20, color: AppColors.textMuted(isDark)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary(isDark)),
                  overflow: TextOverflow.ellipsis),
            ),
            if (value != null) ...[
              Text(value!,
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textMuted(isDark))),
              const SizedBox(width: 8),
            ],
            trailing ??
                Icon(Icons.chevron_right,
                    size: 18, color: AppColors.textMuted(isDark)),
          ]),
        ),
      ),
    );
  }
}
