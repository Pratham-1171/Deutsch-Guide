import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/database_factory_setup.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDatabaseFactory();

  await dotenv.load(fileName: '.env.dev', isOptional: true);
  await SupabaseService.initialize();

  runApp(const ProviderScope(child: GermanLearningApp()));
}
