import 'package:flutter/material.dart';
import 'animated_button.dart';

class PrimaryButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.title,
    required this.onTap,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedButton(
      title: title,
      onTap: onTap,
      isLoading: isLoading,
      backgroundColor: backgroundColor,
      textColor: textColor,
      icon: icon,
    );
  }
}
