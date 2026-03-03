import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../magic_block/presentation/providers/magic_block_notes_provider.dart';
import '../../../week_anchors/presentation/providers/week_anchors_provider.dart';
import '../../../magic_block/domain/entities/magic_block_note.dart';
import '../../../week_anchors/domain/entities/week_anchor.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/empty_state.dart';

class UnconsciousPage extends ConsumerWidget {
  const UnconsciousPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(magicBlockNotesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Baú / Inconsciente'),
        backgroundColor: AppColors.background,
      ),
      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(magicBlockNotesProvider),
        ),
        data: (notes) => notes.isEmpty
            ? const EmptyState(
                icon: Icons.inbox_outlined,
                message:
                    'Seu baú está vazio.\nUse o botão + na tela inicial para\ndescarregar seus pensamentos.',
              )
            : _NotesList(notes: notes),
      ),
    );
  }
}

class _NotesList extends ConsumerWidget {
  const _NotesList({required this.notes});

  final List<MagicBlockNote> notes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _NoteItem(
        key: ValueKey(notes[index].id),
        note: notes[index],
        onPromote: () => _showDesireFilter(context, ref, notes[index]),
        onDelete: () => ref
            .read(magicBlockNotesProvider.notifier)
            .deleteNote(notes[index].id),
      ),
    );
  }

  Future<void> _showDesireFilter(
    BuildContext context,
    WidgetRef ref,
    MagicBlockNote note,
  ) async {
    final origin = await showModalBottomSheet<DesireOrigin>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.bottomSheetRadius),
        ),
      ),
      builder: (_) => const _DesireFilterSheet(),
    );

    if (origin != null) {
      await ref.read(weekAnchorsProvider.notifier).promoteNote(note.id, origin);
      // also refresh notes list
      ref.invalidate(magicBlockNotesProvider);
    }
  }
}

class _NoteItem extends StatelessWidget {
  const _NoteItem({
    super.key,
    required this.note,
    required this.onPromote,
    required this.onDelete,
  });

  final MagicBlockNote note;
  final VoidCallback onPromote;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          title: Text(
            note.text,
            style: Theme.of(context).textTheme.bodyLarge,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.anchor_outlined),
            color: AppColors.accent,
            tooltip: 'Promover a Âncora',
            onPressed: onPromote,
          ),
        ),
      ),
    );
  }
}

class _DesireFilterSheet extends StatelessWidget {
  const _DesireFilterSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Filtro do Desejo',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Isso atende a um desejo seu ou\na uma expectativa do Outro?',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => Navigator.pop(context, DesireOrigin.internal),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.egoState,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            child: const Text('Meu Desejo'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, DesireOrigin.external),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            child: const Text('Expectativa Externa'),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
