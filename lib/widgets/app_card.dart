import 'package:flutter/material.dart';
import 'animated_card.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Color? color;
  final double? elevation;
  final int index;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.elevation,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      child: child,
      padding: padding,
      onTap: onTap,
      color: color,
      elevation: elevation,
      index: index,
    );
  }
}
