import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/widgets/common/app_toast.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.documentId});

  final String? documentId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.documentId != null) {
      _loadExisting(widget.documentId!);
    } else {
      _loaded = true;
    }
  }

  Future<void> _loadExisting(String id) async {
    final result = await ref.read(getDocumentByIdUseCaseProvider)(id);
    result.fold((document) {
      if (document != null) {
        _titleController.text = document.title;
        _contentController.text = document.ocrText;
      }
    }, (_) => null);
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim().isEmpty ? 'Untitled note' : _titleController.text.trim();
    final content = _contentController.text;

    setState(() => _saving = true);

    final result = widget.documentId == null
        ? await ref.read(createNoteUseCaseProvider)(title: title, content: content)
        : await ref.read(updateNoteUseCaseProvider)(id: widget.documentId!, title: title, content: content);

    if (!mounted) return;
    setState(() => _saving = false);

    result.fold(
      (_) {
        invalidateDocumentProvidersFromWidget(ref);
        AppToast.show(context, 'Note saved.', type: AppToastType.success);
        context.pop();
      },
      (failure) => AppToast.show(context, failure.message, type: AppToastType.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.documentId == null ? 'New note' : 'Edit note'),
        actions: [
          IconButton(
            icon: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check_rounded),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleController,
                    style: Theme.of(context).textTheme.headlineSmall,
                    decoration: const InputDecoration(hintText: 'Title', border: InputBorder.none),
                  ),
                  const Divider(height: AppSpacing.lg),
                  Expanded(
                    child: TextField(
                      controller: _contentController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        hintText: 'Write your note…',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
