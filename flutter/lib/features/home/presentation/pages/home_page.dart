import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../week_anchors/presentation/providers/week_anchors_provider.dart';
import '../../../psyche_thermometer/presentation/widgets/psyche_thermometer_widget.dart';
import '../../../week_anchors/presentation/widgets/anchor_card.dart';
import '../../../magic_block/presentation/widgets/magic_block_fab.dart';
import '../../../home/presentation/widgets/daily_pill_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/empty_state.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
              ),
              sliver: SliverList.list(
                children: const [
                  DailyPillCard(),
                  SizedBox(height: AppSpacing.xl),
                  _AnchorsSection(),
                  SizedBox(height: AppSpacing.xl),
                  PsycheThermometerWidget(),
                  SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: const MagicBlockFab(),
    );
  }
}

class _AnchorsSection extends ConsumerWidget {
  const _AnchorsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anchorsAsync = ref.watch(weekAnchorsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Âncoras da Semana',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        anchorsAsync.when(
          loading: () => const _AnchorsShimmer(),
          error: (error, _) => ErrorView(
            message: error.toString(),
            onRetry: () => ref.invalidate(weekAnchorsProvider),
          ),
          data: (anchors) => anchors.isEmpty
              ? const EmptyState(
                  icon: Icons.anchor_outlined,
                  message:
                      'Nenhuma âncora esta semana.\nVá ao Baú e defina suas âncoras.',
                )
              : ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: anchors.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) => AnchorCard(
                    key: ValueKey(anchors[index].id),
                    anchor: anchors[index],
                  ),
                ),
        ),
      ],
    );
  }
}

class _AnchorsShimmer extends StatelessWidget {
  const _AnchorsShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
      ),
    );
  }
}
