import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/magic_block_notes_provider.dart';

class MagicBlockFab extends StatelessWidget {
  const MagicBlockFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showMagicBlockSheet(context),
      tooltip: 'Bloco Mágico',
      child: const Icon(Icons.edit_outlined),
    );
  }

  void _showMagicBlockSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.bottomSheetRadius),
        ),
      ),
      builder: (_) => const _MagicBlockSheet(),
    );
  }
}

class _MagicBlockSheet extends ConsumerStatefulWidget {
  const _MagicBlockSheet();

  @override
  ConsumerState<_MagicBlockSheet> createState() => _MagicBlockSheetState();
}

class _MagicBlockSheetState extends ConsumerState<_MagicBlockSheet> {
  final _controller = TextEditingController();
  bool _isSaving = false;
  bool _saved = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
      child: _saved
          ? _SavedMessage()
          : _InputForm(
              controller: _controller,
              isSaving: _isSaving,
              onSave: _save,
            ),
    );
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSaving = true);

    final success =
        await ref.read(magicBlockNotesProvider.notifier).createNote(text);

    if (!mounted) return;

    if (success) {
      setState(() {
        _isSaving = false;
        _saved = true;
      });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context);
    } else {
      setState(() => _isSaving = false);
    }
  }
}

class _InputForm extends StatelessWidget {
  const _InputForm({
    required this.controller,
    required this.isSaving,
    required this.onSave,
  });

  final TextEditingController controller;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          autofocus: true,
          maxLines: null,
          minLines: 4,
          decoration: const InputDecoration(
            hintText: 'Jogue cá fora o que está na sua cabeça...',
            border: InputBorder.none,
          ),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          onPressed: isSaving ? null : onSave,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.textPrimary,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          ),
          child: isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Descarregar'),
        ),
      ],
    );
  }
}

class _SavedMessage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline,
              size: 48, color: AppColors.egoState),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Guardado. Sua mente pode descansar.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
