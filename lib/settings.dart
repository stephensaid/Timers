import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage(this.store, {super.key});

  final Store store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListenableBuilder(
      listenable: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _Section(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Theme colour', style: _title),
                  const SizedBox(height: 12),
                  Swatches(colors: themeColors, value: store.themeColor, onChanged: store.setTheme),
                ],
              ),
            ),
          ),
          _Section(
            child: SwitchListTile(
              title: const Text('Screen always on', style: _title),
              subtitle: const Text('Keeps the screen awake while the app is open'),
              value: store.keepAwake,
              onChanged: store.setKeepAwake,
            ),
          ),
          _Section(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Auto stop alarm', style: _title),
                  subtitle: Text(
                    store.autoStop
                        ? 'The alarm rings once, then goes quiet by itself'
                        : 'The alarm rings until you stop or mute it',
                  ),
                  value: store.autoStop,
                  onChanged: (on) => store.setAlarm(autoStop: on),
                ),
                if (store.autoStop) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        const Expanded(child: Text('Ring for', style: TextStyle(fontSize: 16))),
                        _step(-1, Icons.remove, 'One second less'),
                        SizedBox(
                          width: 72,
                          child: Text(
                            '${store.ringSeconds} s',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        ),
                        _step(1, Icons.add, 'One second more'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _step(int by, IconData icon, String label) => HoldButton(
    label: label,
    width: 48,
    height: 48,
    radius: 24,
    onStep: () => store.setAlarm(ringSeconds: store.ringSeconds + by),
    child: Icon(icon),
  );
}

const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);

class _Section extends StatelessWidget {
  const _Section({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 1,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}
