import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WhatsAppColorPicker extends StatelessWidget {
  final Color selectedColor;
  final ValueChanged<Color> onSelect;

  const WhatsAppColorPicker({
    super.key,
    required this.selectedColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: AppColors.whatsappStoryColors.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final color = AppColors.whatsappStoryColors[index];
          final isSelected = color.toARGB32() == selectedColor.toARGB32();
          return GestureDetector(
            onTap: () => onSelect(color),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isSelected ? 42 : 36,
              height: isSelected ? 42 : 36,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.black26,
                  width: isSelected ? 3 : 1.5,
                ),
              ),
              child: isSelected
                  ? Icon(
                Icons.check,
                size: 18,
                color: AppColors.readableTextColor(color),
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}