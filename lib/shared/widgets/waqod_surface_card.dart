import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';

/// Clean minimalist surface container following Waqod design tokens.
class WaqodSurfaceCard extends StatelessWidget {
  const WaqodSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    final cardContent = Padding(
      padding: padding,
      child: child,
    );

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.largeBorder,
        side: BorderSide(color: semantic.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? cardContent
          : InkWell(
              onTap: onTap,
              child: cardContent,
            ),
    );
  }
}
