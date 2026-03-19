import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recipex/routes.dart';
import 'package:recipex/providers/auth_provider.dart';
import 'package:recipex/providers/recipe_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'theme.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'widgets/auth_wrapper.dart';
import 'services/ar_recipe_service.dart';
import 'services/ar_service.dart';
import 'services/ingredient_detection_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => RecipeProvider()),
      ChangeNotifierProvider(create: (_) => ARRecipeService()),
      ChangeNotifierProvider(create: (_) => ARService()),
      ChangeNotifierProvider(create: (_) => IngredientDetectionService()),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RecipeX - Mobile App',
      theme: AppTheme.lightTheme(context),
      initialRoute: AuthWrapper.routeName,
      routes: routes,
    );
  }
}