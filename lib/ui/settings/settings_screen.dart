import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import 'settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context) async {
    final viewModel = context.read<SettingsViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete stored readings?'),
        content: const Text(
          'This removes the readings saved on this phone for the charts. '
          'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await viewModel.deleteReadings();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const PageTitle('Settings'),
          Text(
            'Temperature unit',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ChoiceTile(
            label: 'Celsius',
            value: '°C',
            selected: !viewModel.fahrenheit,
            onTap: () => viewModel.setFahrenheit(false),
          ),
          const SizedBox(height: 10),
          ChoiceTile(
            label: 'Fahrenheit',
            value: '°F',
            selected: viewModel.fahrenheit,
            onTap: () => viewModel.setFahrenheit(true),
          ),
          const SizedBox(height: 24),
          ChoiceTile(
            label: 'Delete stored readings',
            color: AppColors.hot,
            selected: false,
            onTap: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }
}
