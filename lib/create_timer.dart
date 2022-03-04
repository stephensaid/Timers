import 'dart:io';

import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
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
  XFile? _imageFile;
  Color _currentColor = colors[13];
  dynamic _pickImageError;
  String? _retrieveDataError;
  final ImagePicker _picker = ImagePicker();
  bool editing = false;
  int index = -1;
  TextEditingController titleField = TextEditingController(text: "");

  List<MyTimer> timers = [];

  @override
  initState() {
    super.initState();
    index = widget.timerIndex;

    getTimers();
  }

  Future<void> getTimers() async {
    dynamic contents = await loadTimers();

    setState(() {
      timers = contents;

      if (index >= 0) {
        editing = true;
        _title = timers[index].title;
        _duration = timers[index].duration;
        if (timers[index].image != '') {
          _imageFile = XFile(timers[index].image);
        }
        _currentColor = timers[index].color;
        titleField = TextEditingController(text: _title);
      }
    });
  }

  loadTimers() async {
    return await widget.storage.readTimerJson();
  }

  Future<void> setTimers() async {
    String _savedImage = '';

    if (_imageFile != null) {
      File file = File(_imageFile!.path);
      await widget.storage.saveImage(file).then((File file) {
        _savedImage = file.path;
      });
    }

    Color _foreColor =
        useWhiteForeground(_currentColor) ? Colors.white : Colors.black;

    if (editing) {
      timers[index].title = _title;
      timers[index].duration = _duration;
      timers[index].image = _savedImage;
      timers[index].color = _currentColor;
      timers[index].foreColor = _foreColor;
    } else {
      MyTimer newTimer =
          MyTimer(_title, _duration, _savedImage, _currentColor, _foreColor);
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
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: ListView(
          children: [
            KeyboardHider(
              child: Card(
                elevation: 6.0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _currentColor,
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 0, right: 18.0),
                        child: !kIsWeb &&
                                defaultTargetPlatform == TargetPlatform.android
                            ? FutureBuilder<void>(
                                future: retrieveLostData(),
                                builder: (BuildContext context,
                                    AsyncSnapshot<void> snapshot) {
                                  switch (snapshot.connectionState) {
                                    case ConnectionState.none:
                                    case ConnectionState.waiting:
                                    // return const Text(
                                    //   'Set icon here',
                                    //   textAlign: TextAlign.center,
                                    // );
                                    case ConnectionState.done:
                                      return _previewImages();
                                    default:
                                      if (snapshot.hasError) {
                                        // 'Pick image error: ${snapshot.error}}',
                                        return const Text("Error",
                                            textAlign: TextAlign.center);
                                      } else {
                                        return const Text('Set icon here',
                                            textAlign: TextAlign.center);
                                      }
                                  }
                                },
                              )
                            : _previewImages(),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: 8.0, top: 8.0),
                            child: Text(
                              _title,
                              style: Theme.of(context)
                                  .textTheme
                                  .headline4
                                  ?.copyWith(
                                      color: useWhiteForeground(_currentColor)
                                          ? Colors.white
                                          : Colors.black),
                            ),
                          ),
                          Text(
                            "Time: " + printDuration(_duration),
                            style: TextStyle(
                                color: useWhiteForeground(_currentColor)
                                    ? Colors.white
                                    : Colors.black),
                          )
                        ],
                      ),
                      // Text("3")
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 16,
              ),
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
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: 250,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KeyboardHider(
                        child: DurationPicker(
                          duration: _duration,
                          height: 250,
                          width: 250,
                          baseUnit: BaseUnit.minute,
                          onChange: (val) {
                            setState(() => _duration = val);
                          },
                          snapToMins: 1.0,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
            KeyboardHider(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: BlockPicker(
                  pickerColor: _currentColor,
                  onColorChanged: changeColor,
                  availableColors: colors,
                  layoutBuilder: pickerLayoutBuilder,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void changeColor(Color color) => setState(() => _currentColor = color);

  Future<void> _onImageButtonPressed(ImageSource source,
      {BuildContext? context}) async {
    await _displayPickImageDialog(context!,
        (double? maxWidth, double? maxHeight, int? quality) async {
      try {
        final XFile? pickedFile = await _picker.pickImage(
          source: source,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
          imageQuality: quality,
        );
        setState(() {
          _imageFile = pickedFile;
        });
      } catch (e) {
        setState(() {
          _pickImageError = e;
        });
      }
    });
  }

  Widget _previewImages() {
    final Text? retrieveError = _getRetrieveErrorWidget();
    var myIcon = GestureDetector(
      onTap: (() => _pickImageDialog()),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: SizedBox(
          height: 100,
          width: 100,
          child: Icon(Icons.image,
              size: 50,
              color: useWhiteForeground(_currentColor)
                  ? Colors.white
                  : Colors.black),
        ),
      ),
    );
    if (retrieveError != null) {
      return myIcon;
    }
    if (_imageFile != null) {
      return GestureDetector(
        onTap: () {
          setState(() => _imageFile = null);
          _previewImages();
        },
        child: Stack(children: [
          SizedBox(
              width: 100,
              height: 100,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10.0),
                  topLeft: Radius.circular(10.0),
                ),
                child: kIsWeb
                    ? Image.network(
                        (_imageFile!.path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      )
                    : Image.file(
                        File(_imageFile!.path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
              )),
          const SizedBox(
            width: 100,
            height: 100,
            child: Icon(
              Icons.restart_alt,
              size: 40,
            ),
          ),
        ]),
      );
    } else if (_pickImageError != null) {
      return myIcon;
    }
    return myIcon;
  }

  Future<void> retrieveLostData() async {
    final LostDataResponse response = await _picker.retrieveLostData();
    if (response.isEmpty) {
      return;
    }
    if (response.file != null) {
      setState(() {
        _imageFile = response.file;
      });
    } else {
      _retrieveDataError = response.exception!.code;
    }
  }

  Future<void> _pickImageDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Select source"),
          content: SingleChildScrollView(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    _onImageButtonPressed(ImageSource.camera, context: context);
                  },
                  child: Column(
                    children: const [
                      SizedBox(
                          height: 60,
                          width: 100,
                          child: Icon(Icons.camera, size: 40)),
                      Text("Camera"),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    _onImageButtonPressed(ImageSource.gallery,
                        context: context);
                  },
                  child: Column(
                    children: const [
                      SizedBox(
                          height: 60,
                          width: 100,
                          child: Icon(Icons.collections, size: 40)),
                      Text("Gallery"),
                    ],
                  ),
                )
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('CANCEL',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface)),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Text? _getRetrieveErrorWidget() {
    if (_retrieveDataError != null) {
      final Text result = Text(_retrieveDataError!);
      _retrieveDataError = null;
      return result;
    }
    return null;
  }

  Future<void> _displayPickImageDialog(
      BuildContext context, OnPickImageCallback onPick) async {
    onPick(100, 100, 80);
  }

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
}

typedef OnPickImageCallback = void Function(
    double? maxWidth, double? maxHeight, int? quality);
