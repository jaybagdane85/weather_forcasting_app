import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../home/controllers/home_controller.dart';
import '../../../widgets/page_header.dart';

class SettingsScreen extends GetView<HomeController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(
    () => ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        const PageHeader(
          title: 'Settings',
          subtitle: 'Make SkyCast feel like yours',
          icon: Icons.tune_rounded,
        ),
        const SizedBox(height: 20),
        _SettingsGroup(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark appearance'),
              subtitle: const Text('Use a darker interface'),
              value: controller.isDarkMode.value,
              onChanged: (_) => controller.toggleTheme(),
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: const Icon(Icons.my_location_rounded),
              title: const Text('Use current location'),
              subtitle: const Text('Update the dashboard using GPS'),
              trailing: const Icon(Icons.chevron_right),
              onTap: controller.loadCurrentLocation,
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: const Icon(Icons.refresh_rounded),
              title: const Text('Refresh weather'),
              subtitle: const Text('Fetch the latest conditions'),
              trailing: const Icon(Icons.chevron_right),
              onTap: controller.refreshWeather,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SettingsGroup(
          children: [
            const ListTile(
              leading: Icon(Icons.cloud_outlined),
              title: Text('Weather data'),
              subtitle: Text('Live conditions and forecasts by OpenWeatherMap'),
            ),
            const Divider(height: 1, indent: 60),
            const ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text('About SkyCast'),
              subtitle: Text('A clear view of what’s ahead.'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(children: children),
  );
}
