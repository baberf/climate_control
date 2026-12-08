import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/widgets.dart';
import '../sensor/sensor_screen.dart';
import 'devices_view_model.dart';

class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key, required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DevicesViewModel>();
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const PageTitle(
            'Your devices',
            subtitle: 'Tap a sensor for what it broadcasts.',
          ),
          for (final s in viewModel.sensors)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: () {
                  onSelect(s.id);
                  SensorScreen.open(context, s.id);
                },
                child: Row(
                  children: [
                    SensorAvatar(live: s.isLive),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(viewModel.nameOf(s), style: text.titleSmall),
                          Text('H5075, ID ${s.shortId}', style: text.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      [
                        '${s.rssi} dBm',
                        if (s.record?.battery != null) '${s.record!.battery}%',
                      ].join('   '),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          StatusLine(live: viewModel.liveCount, nearby: viewModel.nearbyCount),
        ],
      ),
    );
  }
}
