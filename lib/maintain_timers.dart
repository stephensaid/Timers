import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:timers/utils/timer_card.dart';
import 'create_timer.dart';
import 'models/timers.dart';

class MaintainTimers extends StatefulWidget {
  MaintainTimers({Key? key}) : super(key: key);
  final TimerStorage storage = TimerStorage();

  @override
  State<MaintainTimers> createState() => _MaintainTimersState();
}

class _MaintainTimersState extends State<MaintainTimers> {
  List<MyTimer> timers = [];

  @override
  void initState() {
    super.initState();
    getTimers();
  }

  getTimers() {
    widget.storage.readTimerJson().then((dynamic contents) {
      setState(() {
        timers = contents;
      });
    });
  }

  setTimers() {
    timers.map((timer) => timer.toJson()).toList();
    widget.storage.writeTimerJson(timers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Maintain timers")),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.of(context).push(MaterialPageRoute(
            fullscreenDialog: true,
            builder: (BuildContext context) => CreateTimer(),
          ));
          getTimers();
        },
      ),
      body: _listTimers(),
    );
  }

  _listTimers() {
    final theme = Theme.of(context);
    if (timers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Icon(
              Icons.timer_off_outlined,
              size: 80,
              color: theme.colorScheme.onSurface.withOpacity(0.2),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text("Create a timer",
                  style: theme.textTheme.headlineSmall?.apply(
                      color: theme.colorScheme.onBackground.withOpacity(0.3))),
            ),
          ]),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(0.0),
      itemCount: timers.length,
      itemBuilder: (BuildContext context, int index) {
        return buildCard(timers, index);
      },
    );
  }

  buildCard(timers, index) {
    return Dismissible(
      key: UniqueKey(),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          widget.storage.deleteImage(File(timers[index].image));
          setState(() {
            timers.removeAt(index);
            setTimers();
          });
          return true;
        } else {
          //TODO: edit timer entry
          if (kDebugMode) {
            print("Edit timer");
          }
          return false;
        }
      },
      background: Container(
        alignment: Alignment.centerLeft,
        color: Colors.red,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: Icon(
            Icons.delete,
            size: 30,
            color: Colors.white,
          ),
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        color: Colors.blue,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: Icon(
            Icons.edit,
            size: 30,
            color: Colors.white,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.0),
        child: Card(
          elevation: 6.0,
          color: timers[index].color,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: timers[index].color,
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 0, right: 18.0),
                  child: getMyIcon(timers[index]),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
                      child: Text(
                        timers[index].title,
                        style: Theme.of(context).textTheme.headline4?.copyWith(
                            color: useWhiteForeground(timers[index].color)
                                ? Colors.white
                                : Colors.black),
                      ),
                    ),
                    Text(
                      "Time: " + printDuration(timers[index].duration),
                      style: TextStyle(
                          color: useWhiteForeground(timers[index].color)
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
    );
  }
}
