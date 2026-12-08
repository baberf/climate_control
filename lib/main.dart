import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/bluetooth_service.dart';
import 'data/database_service.dart';
import 'data/sensor_repository.dart';
import 'ui/core/theme.dart';
import 'ui/home/home_screen.dart';
import 'ui/home/home_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await DatabaseService.open();
  final settings = await database.loadSettings();
  runApp(
    ChangeNotifierProvider(
      create: (_) => SensorRepository(BluetoothService(), database, settings),
      child: MaterialApp(
        title: 'Climate Control',
        theme: AppTheme.light,
        home: ChangeNotifierProvider(
          create: (context) => HomeViewModel(context.read()),
          child: const HomeScreen(),
        ),
      ),
    ),
  );
}
