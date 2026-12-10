import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _assignmentReminders = true;
  bool _weeklySummary = false;
  bool _darkModePreview = false;

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.12),
                          child: Icon(
                            Icons.person_outline,
                            size: 34,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Student Profile',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              const Text('CampusFlow student account'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeading(title: 'Notifications'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text('Assignment reminders'),
                        subtitle: const Text(
                          'Show reminder UI for upcoming work',
                        ),
                        value: _assignmentReminders,
                        onChanged: (value) {
                          setState(() {
                            _assignmentReminders = value;
                          });
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(
                          Icons.calendar_view_week_outlined,
                        ),
                        title: const Text('Weekly summary'),
                        subtitle: const Text(
                          'Display a weekly progress summary',
                        ),
                        value: _weeklySummary,
                        onChanged: (value) {
                          setState(() {
                            _weeklySummary = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeading(title: 'Appearance'),
                const SizedBox(height: 8),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark mode preview'),
                    subtitle: const Text(
                      'Visual setting only for Assignment 2',
                    ),
                    value: _darkModePreview,
                    onChanged: (value) {
                      setState(() {
                        _darkModePreview = value;
                      });

                      _showDemoMessage(
                        'Theme preference changed for this UI demo.',
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeading(title: 'Application'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        minTileHeight: 56,
                        leading: const Icon(Icons.info_outline),
                        title: const Text('About CampusFlow'),
                        subtitle: const Text('Version 1.0.0'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: 'CampusFlow',
                            applicationVersion: '1.0.0',
                            applicationLegalese:
                                'Assignment 2 UI demonstration',
                            children: const [
                              SizedBox(height: 12),
                              Text(
                                'CampusFlow is a study planner '
                                'frontend built with Flutter.',
                              ),
                            ],
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        minTileHeight: 56,
                        leading: const Icon(Icons.help_outline),
                        title: const Text('Help'),
                        subtitle: const Text('View basic guidance'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          _showDemoMessage(
                            'Help content is static in Assignment 2.',
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        minTileHeight: 56,
                        leading: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        title: const Text(
                          'Clear demo data',
                          style: TextStyle(color: Colors.red),
                        ),
                        subtitle: const Text(
                          'No data will actually be deleted',
                        ),
                        onTap: () {
                          _showDemoMessage(
                            'Static demo data cannot be deleted.',
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}
