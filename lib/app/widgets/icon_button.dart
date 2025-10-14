import 'package:flutter/material.dart';

class IconTextButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color; // Optional color parameter
  final double borderRadius;
  final double iconSize;

  const IconTextButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.color, // Can be null, will use theme's primary color as fallback
    this.borderRadius = 12,
    this.iconSize = 18, // Suitable size for a smaller button
  });

  @override
  Widget build(BuildContext context) {
    // Determine the color to use: passed color or fallback to theme's primary color
    final effectiveColor = color ?? Theme.of(context).primaryColor;

    return OutlinedButton.icon(
      icon: Icon(icon, size: iconSize,color: effectiveColor,),
      label: Text(text),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        // This is the key property to color both the icon and the text
        foregroundColor: effectiveColor,
        // Set the border color
        side: BorderSide(color: effectiveColor),
        // Use a smaller text style for a more compact look
        textStyle: Theme.of(context).textTheme.labelMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
