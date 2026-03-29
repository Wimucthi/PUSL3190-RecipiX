import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../screens/ar_cooking/ar_splash_screen.dart';
import '../../../screens/ar_cooking/ar_cooking_screen.dart';
import '../../../screens/ingresnap/ingresnap_screen.dart';
import '../../../providers/recipe_provider.dart';
import '../../../services/ar_service.dart';
import '../../../helper/recipe_converter.dart';

class ARCookingInterfaceButton extends StatelessWidget {
  const ARCookingInterfaceButton({Key? key}) : super(key: key);

  void _handleARCookingTap(BuildContext context) async {
    final recipeProvider = context.read<RecipeProvider>();
    
    // Check if there's a last generated recipe
    if (recipeProvider.hasRecipe && recipeProvider.lastGeneratedRecipe != null) {
      try {
        // Convert Recipe to ARRecipe
        final arRecipe = RecipeConverter.convertToARRecipe(recipeProvider.lastGeneratedRecipe!);
        
        // Start AR mode with the converted recipe
        final arService = context.read<ARService>();
        await arService.startARMode(arRecipe);
        
        // Navigate to AR Cooking Screen
        Navigator.pushNamed(context, ARCookingScreen.routeName);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting AR mode: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      // No recipe available, show options dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No Recipe Available'),
          content: const Text(
            'You need to generate a recipe first to use AR Cooking. Would you like to:',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pushNamed(context, ARSplashScreen.routeName); // Go to AR recipe browser
              },
              child: const Text('Browse AR Recipes'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pushNamed(context, IngreSnapScreen.routeName); // Go to ingredient capture
              },
              child: const Text('Generate Recipe'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleARCookingTap(context),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2EC4B6),
                  Color(0xFF1A9B8F),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2EC4B6).withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: 2,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🍳 AR Cooking Interface',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cook with AR Guidance',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow Icon
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
