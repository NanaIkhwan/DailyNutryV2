import 'package:flutter/material.dart';

class NutritionInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const NutritionInput({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LABEL
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),

        // TEXT FIELD
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,

          // ✅ WARNA TEKS INPUT
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),

          cursorColor: theme.colorScheme.primary,

          decoration: InputDecoration(
            filled: true,

            // ✅ BACKGROUND FIELD
            fillColor: isDark
                ? Colors.white.withOpacity(0.08)
                : const Color(0xFFF1F1F1),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}