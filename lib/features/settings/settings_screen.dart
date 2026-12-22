import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/services/phasis_store.dart';
import '../onboarding/onboarding_flow.dart';

class SettingsScreen extends StatelessWidget {
  final PhasisStore store;
  const SettingsScreen({super.key, required this.store});

  Future<void> _handleAppLockToggle(BuildContext context, bool enable) async {
    if (!enable) {
      store.setAppLock(false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App Lock disabled.')),
        );
      }
      return;
    }
    String pin = '';
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set 4-digit App Lock PIN'),
        content: TextField(
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          autofocus: true,
          onChanged: (v) => pin = v,
          decoration: const InputDecoration(
            hintText: 'Enter 4 digits',
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (pin.trim().length == 4) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Enable Lock'),
          ),
        ],
      ),
    );
    if (saved == true) {
      store.setAppLock(true, pin: pin.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App Lock enabled with your PIN.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final softDivider = Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: PhasisColors.berry.withValues(alpha: 0.12),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, isWide ? 32 : 104),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontFamily: PhasisTheme.displayFont,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text(
                        'Upcoming period reminder',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('“A gentle reminder from Phasis.”'),
                      value: store.periodReminder,
                      onChanged: store.setPeriodReminder,
                    ),
                    softDivider,
                    SwitchListTile(
                      title: const Text(
                        'Daily logging reminder',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Discreet local check-in alert'),
                      value: store.dailyReminder,
                      onChanged: store.setDailyReminder,
                    ),
                    softDivider,
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: const Icon(
                        Icons.schedule_rounded,
                        color: PhasisColors.berry,
                      ),
                      title: const Text(
                        'Reminder time',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: PhasisColors.berry.withValues(alpha: 0.12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              store.reminderTime.format(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PhasisColors.berry,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.edit_rounded,
                              size: 14,
                              color: PhasisColors.berry,
                            ),
                          ],
                        ),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: store.reminderTime,
                        );
                        if (picked != null) store.setReminderTime(picked);
                      },
                    ),
                    softDivider,
                    ListTile(
                      leading: const Icon(
                        Icons.notifications_active_outlined,
                        color: PhasisColors.berry,
                      ),
                      title: const Text(
                        'Send test notification',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Preview how Phasis alerts appear on your phone',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(
                        Icons.send_rounded,
                        size: 18,
                        color: PhasisColors.berry,
                      ),
                      onTap: () async {
                        final presets = [
                          'A gentle check-in from Phasis — how are you feeling?',
                          'Sip check — take a calm glass of water.',
                          'Time to pause, breathe, and care for yourself.',
                          'Your cycle log is ready whenever you are.',
                        ];
                        String customMsg = presets.first;
                        final send = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => StatefulBuilder(
                            builder: (ctx, setLocal) => AlertDialog(
                              title: const Text('Test Notification'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Choose a calm preset or type your own message:',
                                    style: TextStyle(fontSize: 12.5),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    maxLines: 2,
                                    decoration: InputDecoration(
                                      hintText: customMsg,
                                    ),
                                    onChanged: (v) {
                                      if (v.trim().isNotEmpty) {
                                        customMsg = v.trim();
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: presets.map((p) {
                                      return ActionChip(
                                        label: Text(
                                          p.split('—').first.trim(),
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                        onPressed: () =>
                                            setLocal(() => customMsg = p),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Send now'),
                                ),
                              ],
                            ),
                          ),
                        );
                        if (send != true) return;
                        if (kIsWeb) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text(
                                  'Preview: “$customMsg” (Real status-bar alerts fire on Android/iOS.)',
                                ),
                              ),
                            );
                          }
                          return;
                        }
                        final granted = await NotificationService.instance
                            .requestPermission();
                        if (granted) {
                          await NotificationService.instance
                              .showDiscreetReminder(
                            id: 99,
                            title: 'Phasis',
                            body: customMsg,
                          );
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                granted
                                    ? 'Sent to your status bar!'
                                    : 'Notification permission was denied in phone settings.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text(
                        'Ovulation & fertile window',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Show an estimated fertile window arc on your cycle ring',
                      ),
                      value: store.showOvulation,
                      onChanged: store.setShowOvulation,
                    ),
                    softDivider,
                    SwitchListTile(
                      title: const Text(
                        'App Lock',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        store.appLock
                            ? 'Protected with a 4-digit PIN'
                            : 'Tap to set a 4-digit PIN lock',
                      ),
                      value: store.appLock,
                      onChanged: (v) => _handleAppLockToggle(context, v),
                    ),
                    softDivider,
                    ListTile(
                      leading: const Icon(
                        Icons.privacy_tip_outlined,
                        color: PhasisColors.berry,
                      ),
                      title: const Text('Privacy Policy'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showPolicyDialog(context, isPrivacy: true),
                    ),
                    softDivider,
                    ListTile(
                      leading: const Icon(
                        Icons.description_outlined,
                        color: PhasisColors.berry,
                      ),
                      title: const Text('Terms of Use'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showPolicyDialog(context, isPrivacy: false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Your Data Control',
                      style: TextStyle(
                        fontFamily: PhasisTheme.displayFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        final json = store.exportJson();
                        showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Export Preview'),
                            content: SingleChildScrollView(
                              child: SelectableText(
                                json,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Export Data (JSON)'),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete all local data?'),
                            content: const Text(
                              'This removes all period records, logs, reminders, and consent status.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete All'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) store.deleteAllData();
                      },
                      icon: const Icon(Icons.delete_forever_outlined),
                      label: const Text('Delete All Data'),
                    ),
                    const SizedBox(height: 14),
                    Divider(
                      height: 1,
                      color: PhasisColors.berry.withValues(alpha: 0.12),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Phasis v1.0.0 · No accounts · No analytics · No cloud backend',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: PhasisColors.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
