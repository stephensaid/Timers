import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';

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
      bodyPadding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
      imagePadding: EdgeInsets.zero,
      fullScreen: true,
      bodyFlex: 28,
    );

    return IntroductionScreen(
      globalBackgroundColor: Colors.black,
      key: introKey,
      onDone: () => _onIntroEnd(context),
      showSkipButton: false,
      skipOrBackFlex: 0,
      nextFlex: 0,
      showBackButton: true,
      back: const CircleAvatar(
        backgroundColor: Colors.black87,
        child: Icon(
          Icons.arrow_back,
          color: Colors.white,
          size: 20.0,
        ),
      ),
      next: Container(
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.all(
            Radius.circular(25.0),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
          child: Text("Next",
              style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
        ),
      ),
      done: Container(
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.all(
            Radius.circular(25.0),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
          child: Text('Done',
              style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
        ),
      ),
      curve: Curves.fastLinearToSlowEaseIn,
      controlsPadding: kIsWeb
          ? const EdgeInsets.all(12.0)
          : const EdgeInsets.fromLTRB(18.0, 4.0, 18.0, 18.0),
      isProgress: true,
      dotsDecorator: DotsDecorator(
        size: const Size(10.0, 10.0),
        color: Colors.grey.shade400,
        activeSize: const Size(28.0, 10.0),
        activeColor: Colors.black87,
        activeShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25.0)),
        ),
      ),
      dotsContainerDecorator: const ShapeDecoration(
        // color: Colors.black87,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
        ),
      ),
      pages: [
        PageViewModel(
          title: "Run multiple timers simultaneously",
          body: "",
          image: _buildImage('onboarding/intro3.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Quickly start a timer from presets",
          body: "",
          image: _buildImage('onboarding/intro7.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Create presets",
          body: "Create, customise and edit multiple timer preset.",
          image: _buildImage('onboarding/intro1.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Customisable",
          body: "Give each preset a different colour.",
          image: _buildImage('onboarding/intro4.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Custom theme options",
          body:
              "Toggle light or dark theme and select your preferred color seed.",
          image: _buildImage('onboarding/intro5.png'),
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
