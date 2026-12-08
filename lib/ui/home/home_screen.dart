import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../devices/devices_screen.dart';
import '../devices/devices_view_model.dart';
import '../history/history_screen.dart';
import '../history/history_view_model.dart';
import '../sensor/sensor_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/settings_view_model.dart';
import 'home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _destinations = [
    (Icons.home_rounded, 'Home'),
    (Icons.bar_chart_rounded, 'History'),
    (Icons.sensors, 'Devices'),
    (Icons.settings, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: switch (viewModel.tab) {
          0 => const _DashboardTab(),
          1 => ChangeNotifierProvider(
            key: ValueKey(viewModel.selected?.id),
            create: (context) =>
                HistoryViewModel(context.read(), viewModel.selected),
            child: const HistoryScreen(),
          ),
          2 => ChangeNotifierProvider(
            create: (context) => DevicesViewModel(context.read()),
            child: DevicesScreen(onSelect: viewModel.select),
          ),
          _ => ChangeNotifierProvider(
            create: (context) => SettingsViewModel(context.read()),
            child: const SettingsScreen(),
          ),
        },
        bottomNavigationBar: NavigationBar(
          height: 64,
          backgroundColor: Colors.white,
          indicatorColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: viewModel.tab,
          onDestinationSelected: viewModel.selectTab,
          destinations: [
            for (final (icon, label) in _destinations)
              NavigationDestination(
                icon: Icon(icon, color: AppColors.idle, size: 27),
                selectedIcon: Icon(icon, color: AppColors.ink, size: 27),
                label: label,
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final selected = viewModel.selected;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 12,
            16,
            12,
          ),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.device_thermostat,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Text('climate control', style: text.titleLarge),
            ],
          ),
        ),
        if (viewModel.problem != null) const _ProblemBanner(),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                sliver: SliverList.list(
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      children: [
                        for (final s in viewModel.sensors)
                          GestureDetector(
                            onTap: () => viewModel.select(s.id),
                            child: SensorAvatar(
                              live: s.isLive,
                              selected:
                                  viewModel.sensors.length > 1 && s == selected,
                            ),
                          ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: StatusLine(
                        live: viewModel.liveCount,
                        nearby: viewModel.nearbyCount,
                      ),
                    ),
                    if (selected == null)
                      AppCard(
                        child: Column(
                          children: [
                            if (viewModel.listening)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: CircularProgressIndicator(),
                              ),
                            Text(
                              viewModel.listening
                                  ? 'Listening for temperature sensors'
                                  : 'Not listening',
                              style: text.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    else
                      ReadingCard(
                        sensor: selected,
                        name: viewModel.nameOf(selected),
                        fahrenheit: viewModel.fahrenheit,
                        onTap: () => SensorScreen.open(context, selected.id),
                      ),
                  ],
                ),
              ),
              if (selected != null)
                SliverLayoutBuilder(
                  builder: (context, constraints) => SliverToBoxAdapter(
                    child: SizedBox(
                      height: max(
                        constraints.viewportMainAxisExtent -
                            constraints.precedingScrollExtent,
                        300,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: AppCard(
                          onTap: () => viewModel.selectTab(1),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Last 3 hours', style: text.titleSmall),
                              const SizedBox(height: 10),
                              Expanded(
                                child: IgnorePointer(
                                  child: ReadingChart(
                                    readings: viewModel.recent,
                                    window: const Duration(hours: 3),
                                    fahrenheit: viewModel.fahrenheit,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProblemBanner extends StatelessWidget {
  const _ProblemBanner();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    return Container(
      color: AppColors.ink,
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              viewModel.problem!.message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: viewModel.fixProblem,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.hot,
              minimumSize: const Size(64, 36),
            ),
            child: Text(viewModel.problemOpensSettings ? 'Settings' : 'Retry'),
          ),
        ],
      ),
    );
  }
}
