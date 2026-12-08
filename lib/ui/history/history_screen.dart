import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/widgets.dart';
import 'history_view_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HistoryViewModel>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          PageTitle('History', subtitle: viewModel.name),
          if (viewModel.sensor == null)
            const AppCard(
              child: Text('Readings appear here once a sensor is heard.'),
            )
          else ...[
            Row(
              spacing: 8,
              children: [
                for (final humidity in [false, true])
                  Expanded(
                    child: ChoiceTile(
                      label: humidity ? 'Humidity' : 'Temperature',
                      selected: viewModel.humidity == humidity,
                      onTap: () => viewModel.showHumidity(humidity),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              spacing: 8,
              children: [
                for (final MapEntry(key: label, value: window)
                    in HistoryViewModel.windows.entries)
                  Expanded(
                    child: ChoiceTile(
                      label: label,
                      selected: viewModel.window == window,
                      onTap: () => viewModel.selectWindow(window),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            AppCard(
              child: SizedBox(
                height: 320,
                child: ReadingChart(
                  readings: viewModel.readings,
                  window: viewModel.window,
                  fahrenheit: viewModel.fahrenheit,
                  humidity: viewModel.humidity,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
