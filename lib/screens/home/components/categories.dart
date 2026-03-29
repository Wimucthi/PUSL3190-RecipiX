import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recipex/screens/ingresnap/ingresnap_screen.dart';
import 'package:recipex/screens/ingrecog/ingrecog_screen.dart';
import 'package:recipex/screens/recipify/recipify_screen.dart';
import 'package:recipex/screens/recipanl/recipanl_screen.dart';
import 'package:recipex/screens/nutrifacts/nutrifacts_screen.dart';


class Categories extends StatelessWidget {
  const Categories({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> categories = [
      {"icon": "assets/icons/Camera Icon.svg", "text": "IngreSnap"},
      {"icon": "assets/icons/Search Icon.svg", "text": "Ingrecog"},
      {"icon": "assets/icons/Recipe Icon.svg", "text": "Recipify"},
      {"icon": "assets/icons/Book Icon.svg", "text": "Recipanl"},
      {"icon": "assets/icons/Heart Icon.svg", "text": "Nutrifacts"},
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          categories.length,
          (index) => CategoryCard(
            icon: categories[index]["icon"],
            text: categories[index]["text"],
            press: () {
              switch (categories[index]["text"]) {
                case "IngreSnap":
                  Navigator.pushNamed(context, IngreSnapScreen.routeName);
                  break;
                case "Ingrecog":
                  Navigator.pushNamed(context, IngrecogScreen.routeName);
                  break;
                case "Recipify":
                  Navigator.pushNamed(context, RecipifyScreen.routeName);
                  break;
                case "Recipanl":
                  Navigator.pushNamed(context, RecipanlScreen.routeName);
                  break;
                case "Nutrifacts":
                  Navigator.pushNamed(context, NutrifactsScreen.routeName);
                  break;
              }
            },
          ),
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    Key? key,
    required this.icon,
    required this.text,
    required this.press,
  }) : super(key: key);

  final String icon, text;
  final GestureTapCallback press;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFFECDF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SvgPicture.asset(icon),
          ),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center)
        ],
      ),
    );
  }
}
