import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/week_anchor.dart';

class AnchorCard extends StatelessWidget {
  const AnchorCard({
    super.key,
    required this.anchor,
  });

  final WeekAnchor anchor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => _showDetail(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              _DesireOriginIndicator(origin: anchor.desireOrigin),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  anchor.text,
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.bottomSheetRadius),
        ),
      ),
      builder: (_) => _AnchorDetailSheet(anchor: anchor),
    );
  }
}

class _DesireOriginIndicator extends StatelessWidget {
  const _DesireOriginIndicator({required this.origin});

  final DesireOrigin origin;

  @override
  Widget build(BuildContext context) {
    final color = origin == DesireOrigin.internal
        ? AppColors.egoState
        : AppColors.superegoState;

    return Container(
      width: 4,
      height: 40,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
    );
  }
}

class _AnchorDetailSheet extends StatelessWidget {
  const _AnchorDetailSheet({required this.anchor});

  final WeekAnchor anchor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            anchor.text,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            anchor.desireOrigin == DesireOrigin.internal
                ? '✦ Seu próprio desejo'
                : '◈ Expectativa externa',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
