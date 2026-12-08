import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import 'sensor_view_model.dart';

class SensorScreen extends StatelessWidget {
  const SensorScreen({super.key});

  static Future<void> open(BuildContext context, String sensorId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ChangeNotifierProvider(
          create: (context) => SensorViewModel(context.read(), sensorId),
          child: const SensorScreen(),
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context) async {
    final viewModel = context.read<SensorViewModel>();
    final controller = TextEditingController(text: viewModel.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename sensor'),
        content: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) await viewModel.rename(name);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SensorViewModel>();
    final sensor = viewModel.sensor;
    final record = sensor.record!;
    final text = Theme.of(context).textTheme;
    final gap = sensor.averageGapSeconds;
    const colors = [
      AppColors.accent,
      AppColors.accent,
      AppColors.idle,
      AppColors.hot,
      AppColors.hot,
      AppColors.hot,
      AppColors.live,
      AppColors.idle,
    ];
    Widget row(String label, String value, [Color? dot]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          if (dot != null) ...[
            Icon(Icons.circle, size: 10, color: dot),
            const SizedBox(width: 6),
          ],
          Text(label, style: text.bodySmall),
          const Spacer(),
          Text(value, style: text.titleSmall),
        ],
      ),
    );
    final temp = formatTemp(record.tempC, fahrenheit: viewModel.fahrenheit);
    final unit = unitLabel(fahrenheit: viewModel.fahrenheit);
    return Scaffold(
      appBar: AppBar(
        title: Text(viewModel.name),
        actions: [
          IconButton(
            tooltip: 'Rename',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _rename(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ReadingCard(
            sensor: sensor,
            name: viewModel.name,
            fahrenheit: viewModel.fahrenheit,
            detail: true,
          ),
          const SizedBox(height: 24),
          Text('What the sensor broadcasts', style: text.titleLarge),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                row('Local name', sensor.name),
                row(
                  'Packet type',
                  sensor.connectable ? 'Connectable' : 'Broadcast only',
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final (i, byte) in record.bytes.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors[i],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          byte.toRadixString(16).padLeft(2, '0').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                row('Govee company ID', '0xEC88', AppColors.accent),
                row(
                  'Temperature + humidity',
                  '${record.packed} = $temp$unit, ${record.humidity}%',
                  AppColors.hot,
                ),
                if (record.battery != null)
                  row('Battery', '${record.battery}%', AppColors.live),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Radio', style: text.titleLarge),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                row('Packets heard', '${sensor.packets}'),
                row(
                  'Average gap',
                  gap == null ? '–' : '${gap.toStringAsFixed(1)} s',
                ),
                row('Signal', '${sensor.rssi} dBm'),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: LineChart(
                    duration: Duration.zero,
                    LineChartData(
                      titlesData: const FlTitlesData(show: false),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      lineTouchData: const LineTouchData(enabled: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (final (i, v) in sensor.rssiHistory.indexed)
                              FlSpot(i.toDouble(), v),
                          ],
                          color: AppColors.accent,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => ChangeNotifierProvider.value(
                  value: viewModel,
                  child: const FindScreen(),
                ),
              ),
            ),
            icon: const Icon(Icons.radar),
            label: const Text('Find this sensor'),
          ),
        ],
      ),
    );
  }
}

class FindScreen extends StatelessWidget {
  const FindScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SensorViewModel>();
    final sensor = viewModel.sensor;
    final level = viewModel.findLevel;
    return Scaffold(
      appBar: AppBar(title: Text('Find ${viewModel.name}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 600),
                            width: 90 + 210 * level,
                            height: 90 + 210 * level,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.accent.withValues(
                                alpha: 0.08 + 0.22 * level,
                              ),
                              border: Border.all(
                                color: AppColors.accent,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: PacketPulse(
                                count: sensor.packets,
                                active: sensor.isLive,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        viewModel.findLabel,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text('${sensor.smoothRssi?.round()} dBm'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
