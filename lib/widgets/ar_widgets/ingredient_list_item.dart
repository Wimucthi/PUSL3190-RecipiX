import 'package:flutter/material.dart';
import '../../models/ar_models.dart';

class IngredientListItem extends StatefulWidget {
  final ARIngredient ingredient;

  const IngredientListItem({
    Key? key,
    required this.ingredient,
  }) : super(key: key);

  @override
  State<IngredientListItem> createState() => _IngredientListItemState();
}

class _IngredientListItemState extends State<IngredientListItem> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.ingredient.isChecked = !widget.ingredient.isChecked;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.ingredient.isChecked
              ? const Color(0xFF2EC4B6).withOpacity(0.1)
              : const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: widget.ingredient.isChecked
                ? const Color(0xFF2EC4B6)
                : const Color(0xFF2EC4B6).withOpacity(0.3),
            width: widget.ingredient.isChecked ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Checkbox
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: widget.ingredient.isChecked
                    ? const Color(0xFF2EC4B6)
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.ingredient.isChecked
                      ? const Color(0xFF2EC4B6)
                      : Colors.white38,
                  width: 2,
                ),
              ),
              child: widget.ingredient.isChecked
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            // Emoji
            Text(
              widget.ingredient.emoji,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 16),
            // Name and Amount
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.ingredient.name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: widget.ingredient.isChecked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.ingredient.amount,
                    style: TextStyle(
                      color: widget.ingredient.isChecked
                          ? const Color(0xFF2EC4B6)
                          : Colors.white60,
                      fontSize: 14,
                      decoration: widget.ingredient.isChecked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
