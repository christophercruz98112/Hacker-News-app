import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/user_model.dart';
import '../resources/news_api_provider.dart';

class UserProfileScreen extends StatelessWidget {
  final String username;

  const UserProfileScreen({required this.username});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(username)),
      body: FutureBuilder<UserModel?>(
        future: NewsApiProvider.getUser(username),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Retry
                    },
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Utilisateur non trouvé'));
          }

          final user = snapshot.data!;
          final textColor = isDark
              ? const Color(0xFFC9D1D9)
              : const Color(0xFF1F2328);
          final accentColor = const Color(0xFFFF6600);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: accentColor,
                  child: Text(
                    user.id[0].toUpperCase(),
                    style: const TextStyle(fontSize: 40, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  user.id,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat('Karma', '${user.karma}', accentColor),
                      // Utilisation de submittedCount au lieu de submitted
                      _buildStat(
                        'Posts',
                        '${user.submittedCount}',
                        accentColor,
                      ),
                      _buildStat('Depuis', user.createdDate, accentColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (user.about.isNotEmpty) ...[
                Text(
                  'À propos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Html(
                      data: user.about,
                      style: {
                        "body": Style(color: textColor),
                        "a": Style(color: const Color(0xFF58A6FF)),
                      },
                      onLinkTap: (url, attributes, element) async {
                        if (url != null) {
                          await launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildStat(String label, String value, Color accent) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
