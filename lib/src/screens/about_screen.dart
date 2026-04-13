import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_translations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _github = 'https://github.com/Sera3829';
  static const _githubRepo = 'https://github.com/Sera3829/Hacker-News-app';
  static const _linkedin = 'https://www.linkedin.com/in/s%C3%A9raphin-kabore-010b41291/?lipi=urn%3Ali%3Apage%3Ad_flagship3_profile_view_base_contact_details%3BWl1cnoyUQHGsryufHwepGQ%3D%3D';
  static const _email = '70382983b@gmail.com';
  static const _apk = 'http://bit.ly/3NZkdbr';

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _email));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Email copié dans le presse-papier ✓'),
          backgroundColor: const Color(0xFFFF6600),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final t = localeProvider.t;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0D1117) : const Color(0xFFF6F8FA);
    final cardBg = isDark ? const Color(0xFF161B22) : Colors.white;
    final border = isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE);
    final textPrimary = isDark ? const Color(0xFFF0F6FC) : const Color(0xFF1F2328);
    final textMuted = isDark ? const Color(0xFF8B949E) : const Color(0xFF57606A);
    const orange = Color(0xFFFF6600);
    const blue = Color(0xFF58A6FF);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(t.get('about_title')),
        backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar + Nom
          Center(
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6600), Color(0xFFFF9500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: orange.withOpacity(0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'S',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  t.get('about_name'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.get('about_role'),
                  style: TextStyle(fontSize: 14, color: textMuted),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: orange.withOpacity(0.4)),
                  ),
                  child: Text(
                    t.get('about_location'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // À propos
          _SectionCard(
            isDark: isDark,
            cardBg: cardBg,
            border: border,
            title: t.get('about_section_title'),
            child: Text(
              t.get('about_description'),
              style: TextStyle(fontSize: 14, color: textMuted, height: 1.6),
            ),
          ),

          const SizedBox(height: 16),

          // Stack technique
          _SectionCard(
            isDark: isDark,
            cardBg: cardBg,
            border: border,
            title: t.get('about_tech_stack'),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Tag('Flutter', const Color(0xFF54C5F8)),
                _Tag('Dart', const Color(0xFF00B4AB)),
                _Tag('Node.js', const Color(0xFF7EE787)),
                _Tag('PostgreSQL', const Color(0xFF58A6FF)),
                _Tag('BLoC / RxDart', const Color(0xFFD2A8FF)),
                _Tag('SQLite', const Color(0xFFFFA657)),
                _Tag('REST API', const Color(0xFFFF7B72)),
                _Tag('Vercel', Colors.white70),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _SectionCard(
            isDark: isDark,
            cardBg: cardBg,
            border: border,
            title: t.get('about_project'),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.download_rounded,
                  label: t.get('about_download_apk'),
                  color: orange,
                  onTap: () => _launch(_apk),
                ),
                _Divider(color: border),
                _InfoRow(
                  icon: Icons.code,
                  label: t.get('about_source_code'),
                  color: blue,
                  onTap: () => _launch(_githubRepo),
                ),
                _Divider(color: border),
                _InfoRow(
                  icon: Icons.balance,
                  label: t.get('about_license'),
                  color: const Color(0xFF7EE787),
                  onTap: () => _launch(_githubRepo),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Contact
          _SectionCard(
            isDark: isDark,
            cardBg: cardBg,
            border: border,
            title: t.get('about_contact'),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: _email,
                  color: orange,
                  onTap: () => _copyEmail(context),
                  trailing: Icon(Icons.copy, size: 16, color: textMuted),
                ),
                _Divider(color: border),
                _InfoRow(
                  icon: Icons.work_outline,
                  label: 'LinkedIn',
                  color: const Color(0xFF0A66C2),
                  onTap: () => _launch(_linkedin),
                ),
                _Divider(color: border),
                _InfoRow(
                  icon: Icons.hub_outlined,
                  label: t.get('about_github'),
                  color: isDark ? Colors.white70 : Colors.black87,
                  onTap: () => _launch(_github),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Footer
          Center(
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite, size: 14, color: Color(0xFFFF7B72)),
                    const SizedBox(width: 6),
                    Text(
                      t.get('about_footer'),
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'v1.0.0',
                  style: TextStyle(fontSize: 11, color: textMuted.withOpacity(0.6)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final bool isDark;
  final Color cardBg, border;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.isDark,
    required this.cardBg,
    required this.border,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? const Color(0xFFF0F6FC) : const Color(0xFF1F2328);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing ?? Icon(Icons.arrow_forward_ios, size: 14, color: color.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final Color color;
  const _Divider({required this.color});

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: color, thickness: 1);
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}