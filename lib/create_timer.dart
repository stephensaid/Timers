import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:timers/utils/timer_card.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'models/timers.dart';
import 'ad_state.dart';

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
  Color _foreColor =
      useWhiteForeground(colors[13]) ? Colors.white : Colors.black;
  bool editing = false;
  int index = -1;
  TextEditingController titleField = TextEditingController();
  int _seconds = 0;
  int _minutes = 1;
  int _hours = 0;
  String? get _errorText {
    final text = titleField.value.text;
    if (text.isEmpty) {
      return "Can't be empty";
    }
    return null;
  }

  List<MyTimer> timers = [];

  bool _isAdLoaded = false;
  late InterstitialAd _interstitalAd;
  late BannerAd _banner1;

  void onAdLoaded(InterstitialAd ad) {
    setState(() {
      _interstitalAd = ad;
      _isAdLoaded = true;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final adState = Provider.of<AdState>(context);

    adState.initialization.then((status) {
      setState(() {
        InterstitialAd.load(
          adUnitId: adState.interstitialAdUnitId,
          request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(
              onAdLoaded: onAdLoaded, onAdFailedToLoad: (error) {}),
        );
        _banner1 = BannerAd(
            size: AdSize.fullBanner,
            adUnitId: adState.bannerAdUnitId,
            listener: adState.adListener,
            request: const AdRequest())
          ..load();
      });
    });
  }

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
          _seconds = _duration.inSeconds.remainder(60);
          _minutes = _duration.inMinutes.remainder(60);
          _hours = _duration.inHours;
          _currentColor = timers[index].color;
          titleField = TextEditingController(text: _title);
        }
      });
    });
  }

  Future<void> setTimers() async {
    _duration = Duration(hours: _hours, minutes: _minutes, seconds: _seconds);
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
    final theme = Theme.of(context);
    final _textStyle = theme.textTheme.headlineMedium
        ?.apply(color: _foreColor.withOpacity(0.4));
    final _selectedTextStyle =
        theme.textTheme.headlineLarge?.apply(color: _foreColor);

    return WillPopScope(
        onWillPop: () async {
          if (_isAdLoaded) {
            _interstitalAd.show();
          }
          Navigator.of(context).pop();
          return false;
        },
        child: Scaffold(
          appBar: AppBar(
            title: (editing)
                ? const Text('Edit preset')
                : const Text('New preset'),
          ),
          body: Column(children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 18.0),
                              child: TextFormField(
                                maxLength: 20,
                                textCapitalization: TextCapitalization.words,
                                controller: titleField,
                                decoration: InputDecoration(
                                  errorText: _errorText,
                                  border: InputBorder.none,
                                  filled: true,
                                  labelText: 'Title',
                                  prefixIcon: const Icon(Icons.title),
                                  focusedBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                      width: 3.0,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _title = value;
                                  });
                                },
                              ),
                            ),
                            Container(
                              decoration: getContainerDecoration(_currentColor),
                              height: 200,
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    NumberPicker(
                                      value: _hours.toInt(),
                                      minValue: 0,
                                      maxValue: 24,
                                      itemWidth: 60,
                                      haptics: true,
                                      textStyle: _textStyle,
                                      infiniteLoop: true,
                                      selectedTextStyle: _selectedTextStyle,
                                      onChanged: (value) =>
                                          setState(() => _hours = value),
                                    ),
                                    Text(":", style: _selectedTextStyle),
                                    NumberPicker(
                                      haptics: true,
                                      value: _minutes.toInt(),
                                      minValue: 0,
                                      maxValue: 59,
                                      zeroPad: true,
                                      itemWidth: 60,
                                      infiniteLoop: true,
                                      textStyle: _textStyle,
                                      selectedTextStyle: _selectedTextStyle,
                                      onChanged: (value) =>
                                          setState(() => _minutes = value),
                                    ),
                                    Text(":", style: _selectedTextStyle),
                                    NumberPicker(
                                      value: _seconds.toInt(),
                                      minValue: 0,
                                      maxValue: 50,
                                      itemWidth: 60,
                                      zeroPad: true,
                                      step: 10,
                                      infiniteLoop: true,
                                      textStyle: _textStyle,
                                      selectedTextStyle: _selectedTextStyle,
                                      onChanged: (value) =>
                                          setState(() => _seconds = value),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                (index >= 0)
                                    ? Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: TextButton(
                                          onPressed: () async {
                                            await deleteTimer(index);
                                            Navigator.of(context).pop();
                                          },
                                          child: Text(
                                            "DELETE",
                                            style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .error),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                (index >= 0)
                                    ? Expanded(
                                        child: Flex(
                                          direction: Axis.horizontal,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: TextButton(
                                      onPressed: () {
                                        showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              Color _pickedColor =
                                                  _currentColor;
                                              return AlertDialog(
                                                elevation: 10,
                                                title: const Text("Pick color"),
                                                content: BlockPicker(
                                                  key: UniqueKey(),
                                                  pickerColor: _currentColor,
                                                  onColorChanged: (color) =>
                                                      _pickedColor = color,
                                                  availableColors: colors,
                                                  layoutBuilder:
                                                      pickerLayoutBuilder,
                                                ),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(context)
                                                              .pop(),
                                                      child:
                                                          const Text("CANCEL")),
                                                  TextButton(
                                                      onPressed: () {
                                                        changeColor(
                                                            _pickedColor);
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      child: const Text("PICK"))
                                                ],
                                              );
                                            });
                                      },
                                      child: const Text("PICK COLOR")),
                                ),
                                (index < 0)
                                    ? Expanded(
                                        child: Flex(
                                          direction: Axis.horizontal,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: TextButton(
                                      onPressed: () async {
                                        _duration = Duration(
                                            hours: _hours,
                                            minutes: _minutes,
                                            seconds: _seconds);
                                        if (titleField.value.text.isNotEmpty &&
                                            _duration.inSeconds > 0) {
                                          await setTimers();
                                          if (_isAdLoaded) {
                                            _interstitalAd.show();
                                          }
                                          Navigator.of(context).pop(context);
                                        } else {
                                          late String msg;

                                          if (titleField.value.text.isEmpty &&
                                              _duration.inSeconds == 0) {
                                            msg =
                                                "A title and a duration are required.";
                                          } else if (titleField
                                              .value.text.isEmpty) {
                                            msg = "A title is required.";
                                          } else {
                                            msg = "A duration is required.";
                                          }

                                          final SnackBar snackBar = SnackBar(
                                              elevation: 5,
                                              backgroundColor: Theme.of(context)
                                                  .colorScheme
                                                  .surface,
                                              content: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(msg),
                                              ));

                                          ScaffoldMessenger.of(context)
                                            ..removeCurrentSnackBar()
                                            ..showSnackBar(snackBar);
                                        }
                                      },
                                      child: const Text("SAVE")),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 50,
              child: Center(child: AdWidget(ad: _banner1)),
            ),
          ]),
        ));
  }

  void changeColor(Color color) {
    setState(() {
      _currentColor = color;
      _foreColor =
          useWhiteForeground(_currentColor) ? Colors.white : Colors.black;
    });
  }

  Widget pickerLayoutBuilder(
      BuildContext context, List<Color> colors, PickerItem child) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: orientation == Orientation.portrait ? 360 : 240,
      child: GridView.count(
        crossAxisCount: orientation == Orientation.portrait ? 4 : 8,
        crossAxisSpacing: 5,
        mainAxisSpacing: 5,
        children: [for (Color color in colors) child(color)],
      ),
    );
  }

  Future<void> deleteTimer(int index) async {
    timers.removeAt(index);
    timers.map((timer) => timer.toJson()).toList();
    await widget.storage.writeTimerJson(timers);
  }
}
