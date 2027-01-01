import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'store.dart';

/// Shows a sheet from the bottom, with a title and a close button.
Future<T?> showSheet<T>(BuildContext context, {required String title, required Widget child}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(child: child),
          ],
        ),
      ),
    );

void showUndo(BuildContext context, String message, VoidCallback undo) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 5),
      persist: false,
      action: SnackBarAction(label: 'Undo', onPressed: undo),
    ),
  );

/// The low card used for running and saved timers.
class TimerRow extends StatelessWidget {
  const TimerRow({super.key, required this.color, required this.children, this.onTap, this.flat = false});

  final Color? color;
  final List<Widget> children;
  final VoidCallback? onTap;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: flat ? Theme.of(context).scaffoldBackgroundColor : scheme.surface,
      elevation: flat ? 0 : 1,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // Grows only when a long name needs a second line.
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: flat ? 52 : 60),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 7, height: double.infinity, color: color ?? scheme.primary),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A name with a smaller line under it.
class NameAndDetail extends StatelessWidget {
  const NameAndDetail(this.name, this.detail, {super.key, this.lines = 1});

  final String name;
  final String detail;
  final int lines;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 16, height: 1.2, fontWeight: FontWeight.w500),
      ),
      Text(
        detail,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 13, height: 1.3, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}

class Photo extends StatelessWidget {
  const Photo(this.path, {super.key, required this.size});

  final String path;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.file(
      File(path),
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      errorBuilder: (_, _, _) =>
          SizedBox.square(dimension: size, child: const Icon(Icons.image_not_supported_outlined)),
    ),
  );
}

/// An icon button big enough for cooking hands.
class CardButton extends StatelessWidget {
  const CardButton(this.icon, this.label, {super.key, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    icon: Icon(icon),
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    constraints: const BoxConstraints.tightFor(width: 48, height: 56),
    onPressed: onPressed,
  );
}

/// One tap is one step. Holding it down repeats the step.
class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.label,
    required this.onStep,
    required this.child,
    this.width,
    this.height = 60,
    this.radius = 16,
    this.filled = true,
  });

  final String label;
  final VoidCallback onStep;
  final Widget child;
  final double? width;
  final double height;
  final double radius;
  final bool filled;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  Timer? _timer;
  bool _held = false;

  void _step() {
    HapticFeedback.selectionClick();
    widget.onStep();
  }

  void _press() {
    _held = false;
    _timer = Timer(const Duration(milliseconds: 450), () {
      _held = true;
      _step();
      _timer = Timer.periodic(const Duration(milliseconds: 110), (_) => _step());
    });
  }

  void _release() => _timer?.cancel();

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: widget.label,
      button: true,
      excludeSemantics: true,
      onTap: widget.onStep,
      child: Material(
        color: widget.filled ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(widget.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTapDown: (_) => _press(),
          onTapUp: (_) => _release(),
          onTapCancel: _release,
          onTap: () {
            if (!_held) _step();
          },
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: scheme.onPrimaryContainer),
                child: DefaultTextStyle.merge(
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: scheme.onPrimaryContainer),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hours and minutes, set with large buttons.
class TimeStepper extends StatelessWidget {
  const TimeStepper({super.key, required this.minutes, required this.onStep});

  final int minutes;

  /// Called with the number of minutes to add.
  final ValueChanged<int> onStep;

  /// [minutes] after a step, kept between nothing and the longest timer.
  static int step(int minutes, int by) => (minutes + by).clamp(0, maxMinutes);

  @override
  Widget build(BuildContext context) {
    Widget button(int by, String text, String label) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: HoldButton(label: label, onStep: () => onStep(by), child: Text(text)),
      ),
    );
    Widget value(String text, String unit) => Expanded(
      child: Column(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 32,
              height: 1.2,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Text(unit, style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            const Spacer(),
            button(-60, '−', 'One hour less'),
            value('${minutes ~/ 60}', 'hours'),
            button(60, '+', 'One hour more'),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            button(-5, '−5', 'Five minutes less'),
            button(-1, '−1', 'One minute less'),
            value('${minutes % 60}'.padLeft(2, '0'), 'min'),
            button(1, '+1', 'One minute more'),
            button(5, '+5', 'Five minutes more'),
          ],
        ),
      ],
    );
  }
}

class Swatches extends StatelessWidget {
  const Swatches({super.key, required this.colors, required this.value, required this.onChanged});

  final Map<String, Color> colors;
  final Color value;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final MapEntry(key: name, value: color) in colors.entries)
        Flexible(
          child: Semantics(
            label: name,
            button: true,
            selected: color == value,
            child: InkResponse(
              onTap: () => onChanged(color),
              radius: 26,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 48, maxHeight: 48),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: color == value
                          ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3)
                          : null,
                    ),
                    child: color == value ? const Icon(Icons.check, color: Colors.white) : null,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// The full-width button at the end of a sheet.
class BigButton extends StatelessWidget {
  const BigButton(this.text, {super.key, required this.onPressed, this.height = 54});

  final String text;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: Size.fromHeight(height),
      textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 18, fontWeight: FontWeight.w500),
    ),
    child: Text(text),
  );
}
