import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class PresetsPage extends StatelessWidget {
  const PresetsPage(this.store, {super.key});

  final Store store;

  void _edit(BuildContext context, [Preset? preset]) => showSheet<void>(
    context,
    title: preset == null ? 'New timer' : 'Edit timer',
    child: PresetForm(store, preset: preset),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Maintain timers')),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Add a saved timer',
      onPressed: () => _edit(context),
      child: const Icon(Icons.add),
    ),
    body: ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final presets = store.presets;
        final grey = Theme.of(context).colorScheme.onSurfaceVariant;
        if (presets.isEmpty) {
          return Center(
            child: Text('No saved timers. Tap + to add one.', style: TextStyle(fontSize: 16, color: grey)),
          );
        }
        return ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
          buildDefaultDragHandles: false,
          itemCount: presets.length,
          onReorderItem: store.movePreset,
          itemBuilder: (context, i) {
            final p = presets[i];
            return Padding(
              key: ValueKey(p.id),
              padding: const EdgeInsets.only(bottom: 8),
              child: TimerRow(
                color: p.color,
                children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: SizedBox(
                      width: 48,
                      height: 60,
                      child: Icon(Icons.drag_handle, color: grey, semanticLabel: 'Move ${p.name}'),
                    ),
                  ),
                  if (p.photo case final photo?) ...[Photo(photo, size: 44), const SizedBox(width: 10)],
                  Expanded(child: NameAndDetail(p.name, duration(p.minutes), lines: 2)),
                  CardButton(Icons.edit_outlined, 'Edit ${p.name}', onPressed: () => _edit(context, p)),
                  CardButton(
                    Icons.delete_outlined,
                    'Delete ${p.name}',
                    onPressed: () => showUndo(context, '${p.name} deleted', store.deletePreset(p)),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}

class PresetForm extends StatefulWidget {
  const PresetForm(this.store, {super.key, this.preset});

  final Store store;
  final Preset? preset;

  @override
  State<PresetForm> createState() => _PresetFormState();
}

class _PresetFormState extends State<PresetForm> {
  late final _name = TextEditingController(text: widget.preset?.name);
  late int _minutes = widget.preset?.minutes ?? 10;
  late Color _color =
      widget.preset?.color ?? presetColors.values.elementAt(widget.store.presets.length % presetColors.length);
  late String? _photo = widget.preset?.photo;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, maxWidth: 600, maxHeight: 600, imageQuality: 85);
      if (picked == null) return;
      final folder = await widget.store.photoFolder.create(recursive: true);
      final file = await File(picked.path).copy('${folder.path}/${widget.store.newId()}.jpg');
      if (mounted) setState(() => _photo = file.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That photo couldn’t be added.')));
    }
  }

  void _save() {
    final name = _name.text.trim();
    widget.store.savePreset(
      Preset(
        id: widget.preset?.id ?? widget.store.newId(),
        name: name.isEmpty ? duration(_minutes) : name,
        minutes: _minutes,
        color: _color,
        photo: _photo,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        TextField(
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder(), counterText: ''),
        ),
        const SizedBox(height: 16),
        TimeStepper(minutes: _minutes, onStep: (by) => setState(() => _minutes = TimeStepper.step(_minutes, by))),
        const SizedBox(height: 18),
        Swatches(colors: presetColors, value: _color, onChanged: (c) => setState(() => _color = c)),
        const SizedBox(height: 12),
        Row(
          children: [
            if (_photo case final photo?) ...[
              Photo(photo, size: 48),
              const SizedBox(width: 12),
              const Expanded(child: Text('Photo', style: TextStyle(fontSize: 16))),
              CardButton(Icons.close, 'Remove photo', onPressed: () => setState(() => _photo = null)),
            ] else
              Expanded(
                child: Text(
                  'Photo (optional)',
                  style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            CardButton(Icons.photo_camera_outlined, 'Take a photo', onPressed: () => _pick(ImageSource.camera)),
            CardButton(Icons.photo_library_outlined, 'Choose a photo', onPressed: () => _pick(ImageSource.gallery)),
          ],
        ),
        const SizedBox(height: 12),
        BigButton('Save', onPressed: _minutes == 0 ? null : _save),
      ],
    ),
  );
}
