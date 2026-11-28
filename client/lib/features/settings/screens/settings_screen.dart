import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/constants/app_constants.dart';
import 'package:client/core/widgets/app_card.dart';
import 'package:client/features/settings/providers/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings screen: theme, notifications, help, legal, and app information.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    });
  }

  Future<void> _saveNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    if (mounted) setState(() => _notificationsEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              'Make the app yours',
              style: AppTextStyles.headlineSmall(context)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose how Todo looks and works for you.',
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            const _SettingsSectionTitle(title: 'Preferences'),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: _SettingsIconBadge(
                      icon: FontAwesomeIcons.circleHalfStroke,
                    ),
                    title: const Text('Theme mode'),
                    subtitle: Text(
                      'Choose light, dark, or system',
                      style: AppTextStyles.bodySmall(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    trailing: PopupMenuButton<ThemeMode>(
                      tooltip: 'Choose theme mode',
                      initialValue: themeProvider.themeMode,
                      onSelected: themeProvider.setThemeMode,
                      itemBuilder: (context) => [
                        for (final mode in ThemeMode.values)
                          PopupMenuItem(
                            value: mode,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: mode == themeProvider.themeMode
                                      ? FaIcon(
                                          FontAwesomeIcons.check,
                                          size: 14,
                                          color: colorScheme.primary,
                                        )
                                      : null,
                                ),
                                Text(_themeLabel(mode)),
                              ],
                            ),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _themeLabel(themeProvider.themeMode),
                              style: AppTextStyles.labelMedium(context)
                                  .copyWith(color: colorScheme.onSurface),
                            ),
                            const SizedBox(width: 8),
                            FaIcon(
                              FontAwesomeIcons.chevronDown,
                              size: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _SettingsDivider(color: colorScheme.outlineVariant),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: _SettingsIconBadge(icon: FontAwesomeIcons.bell),
                    title: const Text('Notifications'),
                    subtitle: Text(
                      'Receive task reminders',
                      style: AppTextStyles.bodySmall(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    trailing: Switch.adaptive(
                      value: _notificationsEnabled,
                      onChanged: _saveNotifications,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const _SettingsSectionTitle(title: 'Privacy & legal'),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  _SettingsActionTile(
                    icon: FontAwesomeIcons.shieldHalved,
                    title: 'Privacy policy',
                    subtitle: 'Learn how your data is handled',
                    onTap: () => _showLegal(context, 'Privacy Policy'),
                  ),
                  _SettingsDivider(color: colorScheme.outlineVariant),
                  _SettingsActionTile(
                    icon: FontAwesomeIcons.fileLines,
                    title: 'Terms and conditions',
                    subtitle: 'Review the terms of use',
                    onTap: () => _showLegal(context, 'Terms & Conditions'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const _SettingsSectionTitle(title: 'Frequently asked questions'),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  _FaqTile(
                    question: 'How do I create a task?',
                    answer: 'Tap the plus button on Home or open Tasks and choose Add task. You can add a title, notes, priority, and due date.',
                  ),
                  _SettingsDivider(color: colorScheme.outlineVariant),
                  _FaqTile(
                    question: 'How can I change the app theme?',
                    answer: 'Open Preferences and choose Light, Dark, or System from the theme menu. System follows your device setting.',
                  ),
                  _SettingsDivider(color: colorScheme.outlineVariant),
                  _FaqTile(
                    question: 'What can the AI Agent help with?',
                    answer: 'Ask the AI Agent questions about your tasks, priorities, and plans to get help organizing your work.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: _SettingsIconBadge(
                      icon: FontAwesomeIcons.circleInfo,
                    ),
                    title: const Text('App version'),
                    subtitle: const Text('Version information'),
                    trailing: Text(
                      AppConstants.version,
                      style: AppTextStyles.labelMedium(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  void _showLegal(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: const Text(
          'This document will be provided by the backend team. '
          'Placeholder for the AI-Powered Todo application.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.labelLarge(context).copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _SettingsIconBadge extends StatelessWidget {
  const _SettingsIconBadge({required this.icon});

  final FaIconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = colorScheme.primary;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(13),
      ),
      alignment: Alignment.center,
      child: FaIcon(icon, size: 17, color: foreground),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    indent: 68,
    endIndent: 16,
    color: color.withValues(alpha: 0.55),
  );
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final FaIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _SettingsIconBadge(icon: icon),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge(context)
            .copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall(context)
            .copyWith(color: colorScheme.onSurfaceVariant),
      ),
      trailing: FaIcon(
        FontAwesomeIcons.chevronRight,
        size: 14,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      childrenPadding: const EdgeInsets.fromLTRB(72, 0, 20, 18),
      leading: _SettingsIconBadge(icon: FontAwesomeIcons.circleQuestion),
      title: Text(
        question,
        style: AppTextStyles.bodyMedium(context)
            .copyWith(fontWeight: FontWeight.w600),
      ),
      iconColor: colorScheme.primary,
      collapsedIconColor: colorScheme.onSurfaceVariant,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            answer,
            style: AppTextStyles.bodySmall(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
