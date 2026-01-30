import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nota/services/local_notif_service.dart';
import 'package:audioplayers/audioplayers.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool notificationsEnabled = true;
  String? selectedSound;
  final player = AudioPlayer();

  final List<String> sounds = [
    'nota',
    'bell_fx',
    'call_to_attention',
    'new_notification',
    'level_up',
    'cinematic_piano',
    'error_02',
    'error_010',
    'error_011',
    'notification_power',
    'scale',
    'system_notification',
    'system_notification_04',
  ];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    selectedSound = prefs.getString('notification_sound') ?? 'nota';
    setState(() {});
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    setState(() => notificationsEnabled = value);
  }

  Future<void> _selectSound(String sound) async {
    await NotificationService.setSelectedSound(sound);
    setState(() => selectedSound = sound);
  }

  Future<void> _playSound(String sound) async {
    await player.play(AssetSource('sounds/$sound.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr("not_settings")),
          actions: [
            Switch(
              value: notificationsEnabled,
              onChanged: _toggleNotifications,
            ),
          ],
        ),
        body: ListView.builder(
          itemCount: sounds.length,
          itemBuilder: (context, index) {
            final sound = sounds[index];
            return ListTile(
              title: Text(sound),
              leading: IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: () => _playSound(sound),
              ),
              trailing: IconButton(
                icon: Icon(
                  selectedSound == sound
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: selectedSound == sound ? Colors.green : Colors.grey,
                ),
                onPressed: () async {
                  await _selectSound(sound);
                  await NotificationService.cancelDailyNotification();
                  await NotificationService.scheduleDailyReminder();
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
