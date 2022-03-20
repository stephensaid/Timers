// https://windows-hexerror.linestarve.com/q/so67422249-flutter-app-crashes-when-trying-to-load-interstitial-ad

// ignore_for_file: avoid_print

import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdState {
  Future<InitializationStatus> initialization;

  AdState(this.initialization);

  //Unit test ids
  // Android: https://developers.google.com/admob/android/test-ads
  // iOS: https://developers.google.com/admob/ios/test-ads
  String get bannerAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-3940256099942544/2934735716';

  String get interstitialAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/8691691433'
      : 'ca-app-pub-3940256099942544/5135589807';

  BannerAdListener get adListener => _adListener;

  final BannerAdListener _adListener = BannerAdListener(
    onAdLoaded: (ad) => print('Ad loaded: ${ad.adUnitId}'),
    onAdClosed: (ad) => print('Ad closed: ${ad.adUnitId}'),
    onAdFailedToLoad: (ad, error) =>
        print('Ad failed to load: ${ad.adUnitId}, $error'),
    onAdOpened: (ad) => print('Ad opened: ${ad.adUnitId}'),
    // onAppEvent: (ad, name, data) =>
    //     print('App event: ${ad.adUnitId}, $name, $data'),
    // onApplicationExit: (ad) => print('App Exit: ${ad.adUnitId}'),
    // onNativeAdClicked: (nativeAd) =>
    //     print('Native ad clicked: ${nativeAd.adUnitId}'),
    // onNativeAdImpression: (nativeAd) =>
    //     print('Native ad impression: ${nativeAd.adUnitId}'),
    // onRewardedAdUserEarnedReward: (ad, reward) =>
    //     print('User rewarded: ${ad.adUnitId}, ${reward.amount} ${reward.type}'),
  );
}
