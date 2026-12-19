import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/features/editor/presentation/component_palette.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, required this.remoteId});

  final String remoteId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _name = TextEditingController();
  bool _nameFilled = false;
  CellBox? _preview;
  bool _previewValid = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setPreview(CellBox? box, bool valid) {
    if (box == _preview && valid == _previewValid) return;
    setState(() {
      _preview = box;
      _previewValid = valid;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = editorControllerProvider(widget.remoteId);
    final async = ref.watch(provider);
    final draft = async.value;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (draft != null && !_nameFilled) {
      _nameFilled = true;
      _name.text = draft.name;
    }

    Widget body;
    if (draft == null) {
      body = Expanded(
        child: async.isLoading
            ? const SizedBox.shrink()
            : const Center(child: HelperText('Remote not found')),
      );
    } else {
      body = Expanded(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Name',
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _name,
                      style: theme.textTheme.headlineSmall,
                      textCapitalization: TextCapitalization.words,
                      onChanged: ref.read(provider.notifier).rename,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: RemoteView(
                    remote: draft,
                    mode: RemoteViewMode.edit,
                    maxScale: 0.72,
                    highlight: _preview,
                    highlightValid: _previewValid,
                    onDragOver: (t, px) {
                      final p = ref.read(provider.notifier).placementAt(t, px);
                      _setPreview(p?.box, p?.valid ?? false);
                    },
                    onDragExit: () => _setPreview(null, true),
                    onDrop: (t, px) {
                      ref.read(provider.notifier).addComponent(t, px);
                      _setPreview(null, true);
                    },
                  ),
                ),
              ),
            ),
            const ComponentPalette(),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: HelperText('Drag onto the grid to add'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Edit remote',
              leading: IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Back',
                onPressed: context.pop,
              ),
            ),
            body,
          ],
        ),
      ),
    );
  }
}
