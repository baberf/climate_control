import 'dart:async';
import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import 'theme.dart';

double displayTemp(double celsius, {required bool fahrenheit}) =>
    fahrenheit ? celsius * 9 / 5 + 32 : celsius;

String formatTemp(double celsius, {required bool fahrenheit}) =>
    displayTemp(celsius, fahrenheit: fahrenheit).toStringAsFixed(1);

String unitLabel({required bool fahrenheit}) => fahrenheit ? '°F' : '°C';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.border,
    this.padding = 16,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? border;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: border == null
            ? BorderSide.none
            : BorderSide(color: border!, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    );
  }
}

class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.value,
    this.color = AppColors.ink,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    return AppCard(
      onTap: onTap,
      border: selected ? AppColors.accent : null,
      padding: 14,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: style?.copyWith(
                color: selected ? AppColors.accent : color,
              ),
            ),
          ),
          if (value != null) Text(value!),
          if (selected) ...[
            const SizedBox(width: 6),
            const Icon(Icons.check_circle, color: AppColors.accent, size: 20),
          ],
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: Theme.of(context).textTheme.headlineMedium),
          if (subtitle != null) Text(subtitle!),
        ],
      ),
    );
  }
}

class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.live, required this.nearby});

  final int live;
  final int nearby;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Reading $live ${live == 1 ? 'temp sensor' : 'temp sensors'}, '
      '$nearby ${nearby == 1 ? 'device' : 'devices'} nearby',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class PacketPulse extends StatefulWidget {
  const PacketPulse({
    super.key,
    required this.count,
    this.active = true,
    this.size = 10,
  });

  final int count;
  final bool active;
  final double size;

  @override
  State<PacketPulse> createState() => _PacketPulseState();
}

class _PacketPulseState extends State<PacketPulse>
    with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didUpdateWidget(PacketPulse old) {
    super.didUpdateWidget(old);
    if (widget.count != old.count && widget.active) _ring.forward(from: 0);
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.active ? AppColors.accent : AppColors.idle;
    return SizedBox.square(
      dimension: widget.size * 3,
      child: AnimatedBuilder(
        animation: _ring,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (_ring.isAnimating)
              Container(
                width: widget.size * (1 + 2 * _ring.value),
                height: widget.size * (1 + 2 * _ring.value),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: 1 - _ring.value),
                    width: 1.5,
                  ),
                ),
              ),
            CircleAvatar(radius: widget.size / 2, backgroundColor: color),
          ],
        ),
      ),
    );
  }
}

class SensorAvatar extends StatelessWidget {
  const SensorAvatar({super.key, required this.live, this.selected = false});

  final bool live;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Badge(
      alignment: Alignment.bottomRight,
      offset: const Offset(-8, -12),
      backgroundColor: live ? AppColors.live : AppColors.idle,
      label: const Icon(Icons.check, size: 10, color: Colors.white),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.hairline,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: const Icon(Icons.device_thermostat, color: AppColors.ink),
      ),
    );
  }
}

class AgoText extends StatefulWidget {
  const AgoText(this.prefix, this.time, {super.key});

  final String prefix;
  final DateTime time;

  @override
  State<AgoText> createState() => _AgoTextState();
}

class _AgoTextState extends State<AgoText> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = DateTime.now().difference(widget.time);
    final ago = d.inSeconds < 5
        ? 'just now'
        : d.inMinutes < 1
        ? '${d.inSeconds} s ago'
        : d.inHours < 1
        ? '${d.inMinutes} min ago'
        : '${d.inHours} h ago';
    return Text('${widget.prefix} $ago');
  }
}

class ReadingCard extends StatelessWidget {
  const ReadingCard({
    super.key,
    required this.sensor,
    required this.name,
    required this.fahrenheit,
    this.detail = false,
    this.onTap,
  });

  final Sensor sensor;
  final String name;
  final bool fahrenheit;
  final bool detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = sensor.record!;
    final rssi = sensor.rssi ?? -100;
    final badge = r.tempC < 20
        ? AppColors.cold
        : r.tempC <= 24
        ? AppColors.accent
        : r.tempC < 28
        ? AppColors.warm
        : AppColors.hot;
    final battery = r.battery;
    return AppCard(
      onTap: onTap,
      child: Opacity(
        opacity: sensor.isLive ? 1 : 0.5,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: text.titleMedium),
                      Text(
                        'H5075, ID ${sensor.shortId}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                PacketPulse(count: sensor.packets, active: sensor.isLive),
              ],
            ),
            FittedBox(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: badge,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.device_thermostat,
                      size: 28,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    formatTemp(r.tempC, fahrenheit: fahrenheit),
                    style: const TextStyle(
                      fontSize: 76,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                      letterSpacing: -2,
                    ),
                  ),
                  Text(
                    ' ${unitLabel(fahrenheit: fahrenheit)}',
                    style: text.titleLarge,
                  ),
                ],
              ),
            ),
            AgoText(sensor.isLive ? 'Updated' : 'Last heard', sensor.lastSeen),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                text: 'Humidity  ',
                children: [
                  TextSpan(
                    text: '${r.humidity.toStringAsFixed(1)}%',
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
            if (detail)
              Text(
                '${r.humidityFeel}. Dew point '
                '${formatTemp(r.dewPointC, fahrenheit: fahrenheit)}'
                '${unitLabel(fahrenheit: fahrenheit)}.',
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  rssi < -85
                      ? Icons.signal_cellular_alt_1_bar
                      : rssi < -70
                      ? Icons.signal_cellular_alt_2_bar
                      : Icons.signal_cellular_alt,
                  color: AppColors.live,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text('${sensor.rssi} dBm', style: text.bodySmall),
                const Spacer(),
                if (battery != null) ...[
                  Icon(
                    battery > 15 ? Icons.battery_full : Icons.battery_alert,
                    color: battery > 15 ? AppColors.live : AppColors.hot,
                    size: 18,
                  ),
                  Text('$battery%', style: text.bodySmall),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReadingChart extends StatelessWidget {
  const ReadingChart({
    super.key,
    required this.readings,
    required this.window,
    required this.fahrenheit,
    this.humidity = false,
  });

  final List<Reading> readings;
  final Duration window;
  final bool fahrenheit;
  final bool humidity;

  double _value(double celsius) => displayTemp(celsius, fahrenheit: fahrenheit);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (lo, hi) = humidity ? (40.0, 60.0) : (_value(20), _value(24));
    final range = humidity
        ? '${lo.round()}–${hi.round()}%'
        : '${lo.round()}–${hi.round()} ${unitLabel(fahrenheit: fahrenheit)}';
    final legend = Align(
      alignment: Alignment.centerLeft,
      child: Text('Green band: comfortable, $range', style: text.bodySmall),
    );
    if (readings.isEmpty) {
      return Column(
        children: [
          const Expanded(child: Center(child: Text('No readings yet'))),
          legend,
        ],
      );
    }
    final spots = [
      for (final r in readings)
        FlSpot(
          r.time.millisecondsSinceEpoch.toDouble(),
          humidity ? r.humidity : _value(r.tempC),
        ),
    ];
    final ys = [...spots.map((s) => s.y), lo, hi];
    final now = DateTime.now().millisecondsSinceEpoch.toDouble();
    final step = {1: 15, 3: 60, 24: 360}[window.inHours] ?? 1440;
    final axis = text.bodySmall?.copyWith(
      fontSize: 11,
      color: AppColors.ink,
      fontWeight: FontWeight.w600,
    );
    String timeLabel(double value) {
      final t = DateTime.fromMillisecondsSinceEpoch(value.toInt());
      if (step == 1440) {
        return const [
          'Mon',
          'Tue',
          'Wed',
          'Thu',
          'Fri',
          'Sat',
          'Sun',
        ][t.weekday - 1];
      }
      return MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(t),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
    }

    Widget title(double value, TitleMeta meta, String label) =>
        value == meta.min || value == meta.max
        ? const SizedBox.shrink()
        : SideTitleWidget(
            meta: meta,
            child: Text(label, style: axis),
          );

    return Column(
      children: [
        Expanded(
          child: LineChart(
            duration: Duration.zero,
            LineChartData(
              minX: now - window.inMilliseconds,
              maxX: now,
              minY: (ys.reduce(min) - 1).floorToDouble(),
              maxY: (ys.reduce(max) + 1).ceilToDouble(),
              lineTouchData: const LineTouchData(enabled: false),
              rangeAnnotations: RangeAnnotations(
                horizontalRangeAnnotations: [
                  HorizontalRangeAnnotation(
                    y1: lo,
                    y2: hi,
                    color: AppColors.band,
                  ),
                ],
              ),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  for (final y in [lo, hi])
                    HorizontalLine(
                      y: y,
                      color: AppColors.ink,
                      strokeWidth: 1.5,
                      dashArray: const [4, 4],
                    ),
                ],
              ),
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppColors.hairline, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                leftTitles: const AxisTitles(),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    getTitlesWidget: (v, m) =>
                        title(v, m, v.toStringAsFixed(0)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: step * 60000,
                    getTitlesWidget: (v, m) => title(v, m, timeLabel(v)),
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: AppColors.ink,
                  barWidth: 2.5,
                  dotData: FlDotData(
                    checkToShowDot: (spot, _) => spot == spots.last,
                    getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                      radius: 4.5,
                      color: Colors.white,
                      strokeWidth: 2.5,
                      strokeColor: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        legend,
      ],
    );
  }
}
