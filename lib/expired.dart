import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'models.dart';
import 'store.dart';
import 'widgets.dart';

/// Slides up over the whole app when timers run out, and stays until each one
/// is stopped or extended.
class ExpiredSheet extends StatefulWidget {
  const ExpiredSheet(this.store, {super.key});

  final Store store;

  @override
  State<ExpiredSheet> createState() => _ExpiredSheetState();
}

class _ExpiredSheetState extends State<ExpiredSheet> {
  // Keeps the last content in place while the sheet slides away.
  List<RunningTimer> _last = [];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.store, widget.store.now]),
    builder: (context, _) {
      final expired = widget.store.expired;
      final open = expired.isNotEmpty;
      if (open) _last = expired;
      return IgnorePointer(
        ignoring: !open,
        child: BlockSemantics(
          blocking: open,
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: open ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const ColoredBox(color: Colors.black54, child: SizedBox.expand()),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedSlide(
                  offset: Offset(0, open ? 0 : 1),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: _last.isEmpty ? const SizedBox(width: double.infinity) : _content(context),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _content(BuildContext context) {
    final store = widget.store;
    final media = MediaQuery.of(context);
    final mute = IconButton(
      icon: const Icon(Icons.volume_off_outlined, semanticLabel: 'Mute alarm'),
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      color: Theme.of(context).colorScheme.onSurface,
      onPressed: store.ringing ? store.mute : null,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height - media.padding.top - 24, maxWidth: 640),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + media.padding.bottom),
          child: _last.length == 1 ? _one(context, _last.single, mute) : _several(context, mute),
        ),
      ),
    );
  }

  Widget _one(BuildContext context, RunningTimer t, Widget mute) {
    final store = widget.store;
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      t.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'Time’s up · ${ago(store.now.value.difference(t.endAt)).toLowerCase()}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              mute,
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => store.stop([t]),
            style: FilledButton.styleFrom(
              fixedSize: const Size.square(168),
              shape: const CircleBorder(),
              textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 34, fontWeight: FontWeight.w500),
            ),
            child: const Text('Stop'),
          ),
          const SizedBox(height: 28),
          _Extend(key: ValueKey(t.key), name: t.name, big: true, onExtend: (m) => store.extend(t, m)),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _several(BuildContext context, Widget mute) {
    final store = widget.store;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${_last.length} timers are up',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
            ),
            mute,
          ],
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (final t in _last)
                Container(
                  key: ValueKey(t.key),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 44,
                        decoration: BoxDecoration(
                          color: t.color ?? Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: NameAndDetail(t.name, ago(store.now.value.difference(t.endAt)), lines: 2)),
                      _Extend(name: t.name, onExtend: (m) => store.extend(t, m)),
                      const SizedBox(width: 4),
                      FilledButton(
                        onPressed: () => store.stop([t]),
                        style: FilledButton.styleFrom(
                          fixedSize: const Size(66, 48),
                          padding: EdgeInsets.zero,
                          textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        child: Text('Stop', semanticsLabel: 'Stop ${t.name}'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        BigButton('Stop all', height: 60, onPressed: () => store.stop(_last)),
      ],
    );
  }
}

/// Minus and plus change the number. Tapping the number restarts the timer.
class _Extend extends StatefulWidget {
  const _Extend({super.key, required this.name, required this.onExtend, this.big = false});

  final String name;
  final ValueChanged<int> onExtend;
  final bool big;

  @override
  State<_Extend> createState() => _ExtendState();
}

class _ExtendState extends State<_Extend> {
  int _minutes = 5;

  @override
  Widget build(BuildContext context) {
    final big = widget.big;
    final scheme = Theme.of(context).colorScheme;
    Widget button(int by, IconData icon, String label) => HoldButton(
      label: '$label for ${widget.name}',
      width: big ? 60 : 42,
      height: big ? 60 : 52,
      radius: big ? 30 : 14,
      filled: big,
      onStep: () => setState(() => _minutes = (_minutes + by).clamp(1, 99)),
      child: Icon(icon),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(-1, Icons.remove, 'One minute less'),
        SizedBox(width: big ? 20 : 0),
        Semantics(
          label: 'Add $_minutes minutes to ${widget.name}',
          button: true,
          excludeSemantics: true,
          onTap: () => widget.onExtend(_minutes),
          child: Material(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(big ? 20 : 14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.onExtend(_minutes),
              child: SizedBox(
                width: big ? 104 : 58,
                height: big ? 80 : 52,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '+$_minutes',
                        style: TextStyle(
                          fontSize: big ? 32 : 21,
                          height: 1.1,
                          fontWeight: FontWeight.w500,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        'min',
                        style: TextStyle(fontSize: big ? 15 : 13, height: 1.2, color: scheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: big ? 20 : 0),
        button(1, Icons.add, 'One minute more'),
      ],
    );
  }
}
