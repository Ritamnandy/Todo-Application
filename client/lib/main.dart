import 'package:client/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:client/providers/app_providers.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  // Ensure SharedPreferences is initialized before providers are created.
  await SharedPreferences.getInstance();

  runApp(applyProviders(child: const MyApp()));
}
