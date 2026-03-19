import 'package:flutter/widgets.dart';
import 'package:recipex/screens/auth/email_verification_screen.dart';
import 'package:recipex/screens/food_saving/food_saving_screen.dart';
import 'package:recipex/screens/localize/localize_screen.dart';
import 'package:recipex/screens/seasonalicious/seasonalicious_screen.dart';
import 'package:recipex/screens/seasonal_recipes/seasonal_recipes_screen.dart';
import 'package:recipex/screens/categories/categories_overview_screen.dart';
import 'package:recipex/screens/categories/category_recipes_screen.dart';
import 'package:recipex/screens/profile/dietary_restrictions_screen.dart';
import 'package:recipex/screens/profile/favorite_cuisines_screen.dart';
import 'package:recipex/screens/profile/allergy_information_screen.dart';
import 'package:recipex/screens/profile/favorite_recipes_screen.dart';
import 'package:recipex/screens/profile/cooking_history_screen.dart';
import 'screens/complete_profile/complete_profile_screen.dart';
import 'screens/forgot_password/forgot_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/init_screen.dart';
import 'screens/login_success/login_success_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/sign_in/sign_in_screen.dart';
import 'screens/sign_up/sign_up_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'widgets/auth_wrapper.dart';
import 'screens/profile/my_account_screen.dart';
import 'package:recipex/screens/ingresnap/ingresnap_screen.dart';
import 'package:recipex/screens/ingrecog/ingrecog_screen.dart';
import 'package:recipex/screens/recipify/recipify_screen.dart';
import 'package:recipex/screens/recipanl/recipanl_screen.dart';
import 'package:recipex/screens/nutrifacts/nutrifacts_screen.dart';
import 'package:recipex/screens/ar_cooking/ar_splash_screen.dart';
import 'package:recipex/screens/ar_cooking/ar_home_screen.dart';
import 'package:recipex/screens/ar_cooking/ar_cooking_screen.dart';
import 'package:recipex/screens/ar_cooking/ingredient_scanner_screen.dart';
import 'package:recipex/screens/ar_cooking/recipe_detail_screen.dart';

// Define all routes in one place
final Map<String, WidgetBuilder> routes = {
  AuthWrapper.routeName: (context) => const AuthWrapper(),
  InitScreen.routeName: (context) => const InitScreen(),
  SplashScreen.routeName: (context) => const SplashScreen(),
  SignInScreen.routeName: (context) => const SignInScreen(),
  ForgotPasswordScreen.routeName: (context) => const ForgotPasswordScreen(),
  LoginSuccessScreen.routeName: (context) => const LoginSuccessScreen(),
  SignUpScreen.routeName: (context) => const SignUpScreen(),
  CompleteProfileScreen.routeName: (context) => const CompleteProfileScreen(),
  HomeScreen.routeName: (context) => const HomeScreen(),
  ProfileScreen.routeName: (context) => const ProfileScreen(),
  FoodSavingScreen.routeName: (context) => const FoodSavingScreen(),
  SeasonaliciousScreen.routeName: (context) => const SeasonaliciousScreen(),
  LocalizeScreen.routeName: (context) => const LocalizeScreen(),
  SettingsScreen.routeName: (context) => const SettingsScreen(),
  EmailVerificationScreen.routeName: (context) => const EmailVerificationScreen(),
  MyAccountScreen.routeName: (context) => const MyAccountScreen(),
  IngreSnapScreen.routeName: (context) => const IngreSnapScreen(),
  IngrecogScreen.routeName: (context) => const IngrecogScreen(),
  RecipifyScreen.routeName: (context) => const RecipifyScreen(),
  RecipanlScreen.routeName: (context) => const RecipanlScreen(),
  NutrifactsScreen.routeName: (context) => const NutrifactsScreen(),
  SeasonalRecipesScreen.routeName: (context) => const SeasonalRecipesScreen(),
  CategoriesOverviewScreen.routeName: (context) => const CategoriesOverviewScreen(),
  CategoryRecipesScreen.routeName: (context) => const CategoryRecipesScreen(),
  DietaryRestrictionsScreen.routeName: (context) => const DietaryRestrictionsScreen(),
  FavoriteCuisinesScreen.routeName: (context) => const FavoriteCuisinesScreen(),
  AllergyInformationScreen.routeName: (context) => const AllergyInformationScreen(),
  FavoriteRecipesScreen.routeName: (context) => const FavoriteRecipesScreen(),
  CookingHistoryScreen.routeName: (context) => const CookingHistoryScreen(),
  ARSplashScreen.routeName: (context) => const ARSplashScreen(),
  ARHomeScreen.routeName: (context) => const ARHomeScreen(),
  ARCookingScreen.routeName: (context) => const ARCookingScreen(),
  IngredientScannerScreen.routeName: (context) => const IngredientScannerScreen(),
  RecipeDetailScreen.routeName: (context) => const RecipeDetailScreen(),
};