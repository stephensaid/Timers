import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:timers/utils/extensions.dart';

import 'main.dart';
import 'utils/app_preferences.dart';

class MyIntroScreens extends StatelessWidget {
  MyIntroScreens({Key? key}) : super(key: key);

  final introKey = GlobalKey<IntroductionScreenState>();

  @override
  Widget build(BuildContext context) {
    const pageDecoration = PageDecoration(
      titleTextStyle: TextStyle(
          fontSize: 30.0, fontWeight: FontWeight.bold, color: Colors.white),
      bodyTextStyle: TextStyle(fontSize: 19.0, color: Colors.white),
      bodyPadding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      imagePadding: EdgeInsets.zero,
      imageFlex: 2,
      imageAlignment: Alignment.center,
    );

    return IntroductionScreen(
      key: introKey,
      globalBackgroundColor: "40A5F7".toColor(),
      onDone: () => _onIntroEnd(context),
      showSkipButton: false,
      skipOrBackFlex: 0,
      nextFlex: 0,
      showBackButton: true,
      back: const Icon(
        Icons.arrow_back,
        color: Colors.white,
        size: 20.0,
      ),
      next: const Text("Next",
          style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w600,
              color: Colors.white)),
      done: const Text('Done',
          style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w600,
              color: Colors.white)),
      curve: Curves.fastLinearToSlowEaseIn,
      controlsPadding: kIsWeb
          ? const EdgeInsets.all(12.0)
          : const EdgeInsets.fromLTRB(18.0, 4.0, 18.0, 18.0),
      isProgress: false,
      // dotsDecorator: DotsDecorator(
      //   size: const Size(10.0, 10.0),
      //   color: Colors.grey.shade200,
      //   activeSize: const Size(28.0, 10.0),
      //   activeColor: Colors.black54,
      //   activeShape: const RoundedRectangleBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(25.0)),
      //   ),
      // ),
      // dotsContainerDecorator: const ShapeDecoration(
      //   // color: Colors.black87,
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(8.0)),
      //   ),
      // ),
      pages: [
        PageViewModel(
          title: "Create timers",
          body:
              "Create, customise, edit and sort multiple timers by naming and colouring them and uploading your own images.",
          image: _buildImage('intro1.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Sort, edit, and delete timers",
          body: "Drag to sort timers, swipe left to edit or right to delete.",
          image: _buildImage('intro2.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Customize",
          body:
              "Select a prefered style for your timers, pick a light or dark theme and set a theme colour to customize the app to your liking.",
          image: _buildImage('intro3.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Track multiple timers",
          body: "Run and reuse multiple instances of your timers.",
          image: _buildImage('intro4.png'),
          decoration: pageDecoration,
        ),
      ],
    ); //Material App
  }

  void _onIntroEnd(context) {
    AppPreferences.of(context).setShowIntro(false);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MyHomePage()),
    );
  }

  Widget _buildImage(String assetName) {
    return Image.asset(
      'assets/$assetName',
      fit: BoxFit.cover,
    );
  }
}
