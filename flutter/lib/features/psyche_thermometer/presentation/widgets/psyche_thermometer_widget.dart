import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/psyche_record.dart';
import '../providers/psyche_record_provider.dart';

class PsycheThermometerWidget extends ConsumerWidget {
  const PsycheThermometerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Como você está agora?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: PsycheState.values
              .map(
                (state) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: _PsycheButton(state: state),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _PsycheButton extends ConsumerWidget {
  const _PsycheButton({required this.state});

  final PsycheState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => _onTap(context, ref),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          children: [
            Text(state.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _shortLabel(state),
              style: Theme.of(context).textTheme.labelSmall,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  String _shortLabel(PsycheState state) => switch (state) {
        PsycheState.idState => 'O Impulso',
        PsycheState.egoState => 'O Centro',
        PsycheState.superegoState => 'O Juiz',
      };

  Color _stateColor(PsycheState state) => switch (state) {
        PsycheState.idState => AppColors.idState,
        PsycheState.egoState => AppColors.egoState,
        PsycheState.superegoState => AppColors.superegoState,
      };

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    final result =
        await ref.read(psycheRecordProvider.notifier).createRecord(state);

    if (result != null && context.mounted) {
      _showMicroActionCard(context, result.microAction ?? '', state);
    }
  }

  void _showMicroActionCard(
    BuildContext context,
    String microAction,
    PsycheState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.bottomSheetRadius),
        ),
      ),
      builder: (_) => _MicroActionSheet(
        microAction: microAction,
        state: state,
        color: _stateColor(state),
      ),
    );
  }
}

class _MicroActionSheet extends StatelessWidget {
  const _MicroActionSheet({
    required this.microAction,
    required this.state,
    required this.color,
  });

  final String microAction;
  final PsycheState state;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(state.emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: AppSpacing.md),
          Text(
            state.label,
            style:
                Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            microAction,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
