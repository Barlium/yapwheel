import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'composition.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Older Android versions leave black bars otherwise.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final services = AppServices.device();
  await services.settings.load();
  await services.session.sounds.load();
  runApp(YapwheelApp(services: services));
}
