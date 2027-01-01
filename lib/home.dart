import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'presets.dart';
import 'settings.dart';
import 'store.dart';
import 'widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage(this.store, {super.key});

  final Store store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Timers')),
    drawer: _SideMenu(store),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Start a timer',
      onPressed: () => showSheet<void>(context, title: 'Start a timer', child: StartSheet(store)),
      child: const Icon(Icons.add),
    ),
    body: ListenableBuilder(
      listenable: Listenable.merge([store, store.now]),
      builder: (context, _) {
        final running = store.running;
        return Column(
          children: [
            if (store.blocked) _BlockedWarning(store),
            Expanded(
              child: running.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.timer_outlined, size: 120, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 8),
                          const Text('Start a timer', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 60),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 104),
                      itemCount: running.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final t = running[i];
                        return TimerRow(
                          key: ValueKey(t.id),
                          color: t.color,
                          children: [
                            const SizedBox(width: 12),
                            if (t.photo case final photo?) ...[Photo(photo, size: 44), const SizedBox(width: 10)],
                            Expanded(
                              child: NameAndDetail(
                                t.name,
                                t.extraMinutes > 0 ? '${duration(t.extraMinutes)} extra' : duration(t.minutes),
                                lines: 2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              clock(t.endAt.difference(store.now.value)),
                              style: const TextStyle(fontSize: 27, fontFeatures: [FontFeature.tabularFigures()]),
                            ),
                            CardButton(
                              Icons.replay,
                              'Reset ${t.name}',
                              onPressed: () => showUndo(context, '${t.name} reset', store.reset(t)),
                            ),
                            CardButton(
                              Icons.close,
                              'Cancel ${t.name}',
                              onPressed: () => showUndo(context, '${t.name} cancelled', store.cancel(t)),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _BlockedWarning extends StatelessWidget {
  const _BlockedWarning(this.store);

  final Store store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.errorContainer,
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Timers can’t ring while notifications are off.',
              style: TextStyle(fontSize: 15, color: scheme.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: store.openAlarmSettings,
            style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer, minimumSize: const Size(64, 48)),
            child: const Text('Turn on'),
          ),
        ],
      ),
    );
  }
}

class _SideMenu extends StatelessWidget {
  const _SideMenu(this.store);

  final Store store;

  @override
  Widget build(BuildContext context) {
    void go(Widget page) {
      Navigator.pop(context);
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
    }

    Widget item(IconData icon, String text, VoidCallback onTap) =>
        ListTile(leading: Icon(icon), title: Text(text), minTileHeight: 56, onTap: onTap);

    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Theme.of(context).appBarTheme.backgroundColor,
            padding: EdgeInsets.fromLTRB(20, 70 + MediaQuery.paddingOf(context).top, 20, 18),
            child: const Row(
              children: [
                Icon(Icons.timer_outlined, size: 32, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  'Timers',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          item(Icons.format_list_bulleted, 'Maintain timers', () => go(PresetsPage(store))),
          item(Icons.tune, 'Settings', () => go(SettingsPage(store))),
          const Divider(),
          ListenableBuilder(
            listenable: store,
            builder: (_, _) => SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              value: store.dark,
              onChanged: store.setDark,
            ),
          ),
        ],
      ),
    );
  }
}

class StartSheet extends StatefulWidget {
  const StartSheet(this.store, {super.key});

  final Store store;

  @override
  State<StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends State<StartSheet> {
  int _minutes = 10;

  @override
  Widget build(BuildContext context) {
    final presets = widget.store.presets;
    final grey = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: presets.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text('No saved timers yet. Add some in Maintain timers.', style: TextStyle(color: grey)),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: presets.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final p = presets[i];
                    return TimerRow(
                      flat: true,
                      color: p.color,
                      onTap: () {
                        Navigator.pop(context);
                        widget.store.start(minutes: p.minutes, preset: p);
                      },
                      children: [
                        const SizedBox(width: 12),
                        if (p.photo case final photo?) ...[Photo(photo, size: 40), const SizedBox(width: 10)],
                        Expanded(
                          child: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(duration(p.minutes), style: TextStyle(fontSize: 16, color: grey)),
                        const SizedBox(width: 10),
                        Icon(Icons.play_arrow_outlined, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 14),
                      ],
                    );
                  },
                ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 16, bottom: 8),
          child: Text('Custom time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ),
        TimeStepper(minutes: _minutes, onStep: (by) => setState(() => _minutes = TimeStepper.step(_minutes, by))),
        const SizedBox(height: 16),
        BigButton(
          'Start',
          onPressed: _minutes == 0
              ? null
              : () {
                  Navigator.pop(context);
                  widget.store.start(minutes: _minutes);
                },
        ),
      ],
    );
  }
}
