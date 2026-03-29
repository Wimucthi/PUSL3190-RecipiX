import 'package:flutter/material.dart';
import '../../food_saving/food_saving_screen.dart';
import '../../seasonalicious/seasonalicious_screen.dart';
import '../../localize/localize_screen.dart';
import 'section_title.dart';

class PopularProducts extends StatelessWidget {
  const PopularProducts({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            title: "Sustainable Consumption",
            press: () {
            },
          ),
        ),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const SizedBox(width: 20),
              _buildFeatureBox(
                context,
                "Food Saving",
                "Tips and techniques to reduce food waste",
                Icons.eco,
                () => Navigator.pushNamed(context, FoodSavingScreen.routeName),
                Colors.green,
              ),
              const SizedBox(width: 20),
              _buildFeatureBox(
                context,
                "Seasonalicious",
                "Discover seasonal recipes and ingredients",
                Icons.calendar_today,
                () => Navigator.pushNamed(context, SeasonaliciousScreen.routeName),
                Colors.orange,
              ),
              const SizedBox(width: 20),
              _buildFeatureBox(
                context,
                "Localize",
                "Find local food sources and markets",
                Icons.location_on,
                () => Navigator.pushNamed(context, LocalizeScreen.routeName),
                Colors.blue,
              ),
              const SizedBox(width: 20),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildFeatureBox(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
    Color iconColor,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 10),
              blurRadius: 50,
              color: Colors.black.withOpacity(0.1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 40,
              color: iconColor,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
