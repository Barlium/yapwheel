import 'package:flutter/widgets.dart';

import 'app.dart';
import 'composition.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = AppServices.device();
  await services.settings.load();
  runApp(YapwheelApp(services: services));
}
