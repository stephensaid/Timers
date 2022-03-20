import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:timers/utils/extensions.dart';
import 'package:timers/utils/timer_card.dart';

import 'models/timers.dart';

List<Color> colors = [
  Colors.red.shade400,
  Colors.pink.shade400,
  Colors.purple.shade400,
  Colors.deepPurple.shade400,
  Colors.indigo.shade400,
  Colors.blue.shade400,
  Colors.lightBlue.shade400,
  Colors.cyan.shade400,
  Colors.teal.shade400,
  Colors.green.shade400,
  Colors.lightGreen.shade400,
  Colors.lime.shade400,
  Colors.yellow.shade400,
  Colors.amber.shade700,
  Colors.orange.shade400,
  Colors.deepOrange.shade400,
  Colors.brown.shade400,
  Colors.grey.shade400,
  Colors.blueGrey.shade400,
  Colors.white70,
];

class CreateTimer extends StatefulWidget {
  final int timerIndex;
  CreateTimer({Key? key, this.timerIndex = -1}) : super(key: key);
  final TimerStorage storage = TimerStorage();

  @override
  State<CreateTimer> createState() => _CreateTimerState();
}

class _CreateTimerState extends State<CreateTimer> {
  String _title = '';
  Duration _duration = const Duration(seconds: 60);
  Color _currentColor = colors[13];
  bool editing = false;
  int index = -1;
  TextEditingController titleField = TextEditingController(text: "");
  Duration _seconds = const Duration(seconds: 0);
  Duration _minutes = const Duration(minutes: 0);
  Duration _hours = const Duration(hours: 0);

  List<MyTimer> timers = [];

  @override
  initState() {
    super.initState();
    index = widget.timerIndex;

    getTimers();
  }

  getTimers() async {
    await widget.storage.readTimerJson().then((contents) {
      setState(() {
        timers = contents;

        if (index >= 0) {
          editing = true;
          _title = timers[index].title;
          _duration = timers[index].duration;
          _seconds = Duration(seconds: _duration.inSeconds.remainder(60));
          _minutes = Duration(minutes: _duration.inMinutes.remainder(60));
          _hours = Duration(hours: _duration.inHours);
          _currentColor = timers[index].color;
          titleField = TextEditingController(text: _title);
        }
      });
    });
  }

  Future<void> setTimers() async {
    Color _foreColor =
        useWhiteForeground(_currentColor) ? Colors.white : Colors.black;

    if (editing) {
      timers[index].title = _title;
      timers[index].duration = _duration;
      timers[index].color = _currentColor;
      timers[index].foreColor = _foreColor;
    } else {
      MyTimer newTimer = MyTimer(_title, _duration, _currentColor, _foreColor);
      timers.add(newTimer);
    }

    timers.map((timer) => timer.toJson()).toList();
    widget.storage.writeTimerJson(timers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New timer'),
        actions: [
          TextButton(
            onPressed: () async {
              await setTimers();
              Navigator.of(context).pop(context);
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Text(
                'SAVE',
                style: Theme.of(context)
                    .textTheme
                    .button!
                    .copyWith(color: Theme.of(context).colorScheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          KeyboardHider(
            child: Container(
              height: 100,
              decoration: getContainerDecoration(context, _currentColor),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
                          child: Text(
                            _title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .apply(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface),
                          ),
                        ),
                      ),
                      Text(
                        "Time: " + printDuration(_duration),
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18.0),
            child: TextFormField(
              textCapitalization: TextCapitalization.words,
              controller: titleField,
              decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Title',
                  icon: Icon(Icons.title)),
              onChanged: (value) {
                setState(() {
                  _title = value;
                });
              },
            ),
          ),
          KeyboardHider(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: getDurationPicker(),
            ),
          ),
          KeyboardHider(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: BlockPicker(
                key: UniqueKey(),
                pickerColor: _currentColor,
                onColorChanged: changeColor,
                availableColors: colors,
                layoutBuilder: pickerLayoutBuilder,
              ),
            ),
          )
        ],
      ),
    );
  }

  void changeColor(Color color) => setState(() => _currentColor = color);

  Widget pickerLayoutBuilder(
      BuildContext context, List<Color> colors, PickerItem child) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: orientation == Orientation.portrait ? 360 : 240,
      child: GridView.count(
        crossAxisCount: orientation == Orientation.portrait ? 6 : 12,
        crossAxisSpacing: 5,
        mainAxisSpacing: 5,
        children: [for (Color color in colors) child(color)],
      ),
    );
  }

  getDurationPicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("Minutes"),
          ),
          Slider.adaptive(
            min: 0,
            max: 60,
            value: _duration.inMinutes.remainder(60),
            onChanged: (minutes) {
              setState(() {
                _minutes = Duration(minutes: minutes.toInt());
                _duration = Duration(
                  hours: _hours.inHours,
                  minutes: _minutes.inMinutes,
                );
              });
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("Hours"),
          ),
          Slider.adaptive(
            min: 0,
            max: 12,
            value: _duration.inHours.remainder(60),
            onChanged: (hours) {
              setState(() {
                _hours = Duration(hours: hours.toInt());
                _duration = Duration(
                  hours: _hours.inHours,
                  minutes: _minutes.inMinutes,
                );
              });
            },
          ),
        ],
      ),
    );
  }
}
