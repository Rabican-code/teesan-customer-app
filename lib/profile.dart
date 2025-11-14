import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  final Color orange = const Color.fromARGB(255, 221, 87, 9);

  final List<_ProfileSection> sections = const [
    _ProfileSection(
      title: 'General Information',
      items: [
        _ProfileItem(Icons.person, 'Profile Information'),
      ],
    ),
    _ProfileSection(
      title: 'Social',
      items: [
        _ProfileItem(Icons.person_add_alt_1, 'Refer a Friend'),
        _ProfileItem(Icons.share, 'Share app'),
        _ProfileItem(Icons.star_rate, 'Rate the app'),
      ],
    ),
    _ProfileSection(
      title: 'Legal',
      items: [
        _ProfileItem(Icons.privacy_tip, 'Privacy Policy'),
        _ProfileItem(Icons.article, 'Terms and Conditions'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('My Profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text(
                'Manage your personal information, preferences, and settings all in one place.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // 🧩 Profile sections
              Expanded(
                child: ListView(
                  children: [
                    for (final section in sections) ...[
                      Text(section.title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...section.items.map((item) => ListTile(
                            leading: Icon(item.icon, color: orange),
                            title: Text(item.label),
                            onTap: () {
                              // TODO: Navigate or show sheet
                            },
                          )),
                      const SizedBox(height: 20),
                    ],

                    // 🚪 Log out & delete account
                    const Divider(height: 32),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text('Log out'),
                      onTap: () {
                        // TODO: Handle logout
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete, color: Colors.red),
                      title: const Text('Delete Account'),
                      onTap: () {
                        // TODO: Confirm & delete
                      },
                    ),
                    const SizedBox(height: 24),

                    // 🔖 Version
                    const Center(
                      child:
                          Text('V: 7.3', style: TextStyle(color: Colors.grey)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: () {
          // TODO: Implement call action
        },
        child: const Icon(Icons.phone),
      ),
    );
  }
}

class _ProfileSection {
  final String title;
  final List<_ProfileItem> items;
  const _ProfileSection({required this.title, required this.items});
}

class _ProfileItem {
  final IconData icon;
  final String label;
  const _ProfileItem(this.icon, this.label);
}
