// import 'package:flutter/material.dart';
// // import 'package:google_mobile_ads/google_mobile_ads.dart';
// // import 'package:provider/provider.dart';
// import 'package:timers/utils/timer_card.dart';
// // import 'ad_state.dart';
// import 'create_timer.dart';
// import 'models/timers.dart';
// import 'utils/extensions.dart';

// class MaintainTimers extends StatefulWidget {
//   MaintainTimers({Key? key}) : super(key: key);
//   final TimerStorage storage = TimerStorage();

//   @override
//   State<MaintainTimers> createState() => _MaintainTimersState();
// }

// class _MaintainTimersState extends State<MaintainTimers> {
//   List<MyTimer> timers = [];

//   // bool _isAdLoaded = false;
//   // late InterstitialAd _interstitalAd;

//   // void onAdLoaded(InterstitialAd ad) {
//   //   setState(() {
//   //     _interstitalAd = ad;
//   //     _isAdLoaded = true;
//   //   });
//   // }

//   // @override
//   // void didChangeDependencies() {
//   //   super.didChangeDependencies();

//   //   final adState = Provider.of<AdState>(context);

//   //   adState.initialization.then((status) {
//   //     setState(() {
//   //       InterstitialAd.load(
//   //         adUnitId: adState.interstitialAdUnitId,
//   //         request: const AdRequest(),
//   //         adLoadCallback: InterstitialAdLoadCallback(
//   //             onAdLoaded: onAdLoaded, onAdFailedToLoad: (error) {}),
//   //       );
//   //     });
//   //   });
//   // }

//   @override
//   void initState() {
//     super.initState();

//     getTimers();
//   }

//   getTimers() {
//     widget.storage.readTimerJson().then((dynamic contents) {
//       setState(() {
//         timers = contents;
//       });
//     });
//   }

//   setTimers() {
//     timers.map((timer) => timer.toJson()).toList();
//     widget.storage.writeTimerJson(timers);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         // if (_isAdLoaded) {
//         //   _interstitalAd.show();
//         // }
//         Navigator.of(context).pop();
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text("Maintain timers"),
//           // automaticallyImplyLeading: false,
//           // leading: const Icon(Icons.arrow_back),
//         ),
//         floatingActionButton: FloatingActionButton(
//           child: const Icon(Icons.add),
//           onPressed: () async {
//             await Navigator.of(context).push(MaterialPageRoute(
//               fullscreenDialog: true,
//               builder: (BuildContext context) => CreateTimer(),
//             ));
//             await getTimers();
//           },
//         ),
//         body: _listTimers(),
//       ),
//     );
//   }

//   _listTimers() {
//     final theme = Theme.of(context);
//     if (timers.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.only(top: 150.0),
//           child:
//               Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
//             Icon(
//               Icons.timer_off_outlined,
//               size: 80,
//               color: theme.colorScheme.onSurface.withOpacity(0.2),
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 16.0),
//               child: Text("Create a timer",
//                   style: theme.textTheme.headlineSmall?.apply(
//                       color: theme.colorScheme.onSurface.withOpacity(0.7))),
//             ),
//           ]),
//         ),
//       );
//     }
//     return ReorderableListView(
//       onReorder: (int oldIndex, int newIndex) {
//         setState(() {
//           if (oldIndex < newIndex) {
//             newIndex -= 1;
//           }
//           final MyTimer item = timers.removeAt(oldIndex);
//           timers.insert(newIndex, item);
//           setTimers();
//         });
//       },
//       children: <Widget>[
//         for (int index = 0; index < timers.length; index++)
//           buildCard(timers, index),
//       ],
//     );
//   }

//   buildCard(timers, index) {
//     return Dismissible(
//       key: Key("$index"),
//       confirmDismiss: (direction) async {
//         if (direction == DismissDirection.startToEnd) {
//           setState(() {
//             timers.removeAt(index);
//             setTimers();
//           });
//           return true;
//         } else {
//           await Navigator.of(context).push(MaterialPageRoute(
//               builder: (context) => CreateTimer(timerIndex: index)));
//           await getTimers();
//           return false;
//         }
//       },
//       background: Container(
//         alignment: Alignment.centerLeft,
//         color: Colors.red,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: const [
//               Icon(
//                 Icons.delete,
//                 size: 30,
//                 color: Colors.white,
//               ),
//               Padding(
//                 padding: EdgeInsets.only(top: 8.0),
//                 child: Text("Delete"),
//               ),
//             ],
//           ),
//         ),
//       ),
//       secondaryBackground: Container(
//         alignment: Alignment.centerRight,
//         color: Colors.blue,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: const [
//               Icon(
//                 Icons.edit,
//                 size: 30,
//                 color: Colors.white,
//               ),
//               Padding(
//                 padding: EdgeInsets.only(top: 8.0),
//                 child: Text("Edit"),
//               ),
//             ],
//           ),
//         ),
//       ),
//       child: Container(
//         height: 100,
//         decoration: getContainerDecoration( timers[index].color),
//         child: Row(
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(top: 0, right: 18.0),
//               child: getMyIcon(
//                   timers[index], Theme.of(context).colorScheme.onSurface),
//             ),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   FittedBox(
//                     fit: BoxFit.contain,
//                     child: Padding(
//                       padding: const EdgeInsets.only(
//                           bottom: 8.0, top: 8.0, right: 12.0),
//                       child: Text(timers[index].title,
//                           style: Theme.of(context)
//                               .textTheme
//                               .headlineMedium!
//                               .apply(
//                                   color:
//                                       Theme.of(context).colorScheme.onSurface)),
//                     ),
//                   ),
//                   Text("Time: " + printDuration(timers[index].duration),
//                       style: TextStyle(
//                           color: Theme.of(context).colorScheme.onSurface))
//                 ],
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(8.0, 0, 16.0, 0),
//               child: Icon(
//                 Icons.drag_handle,
//                 size: 30,
//                 color: Theme.of(context).colorScheme.onSurface,
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
