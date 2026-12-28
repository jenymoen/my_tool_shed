import 'package:flutter/foundation.dart';

class AdConstants {
  // Official Google test banner ad unit IDs
  static const String testBannerAdUnitIdAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String testBannerAdUnitIdIos =
      'ca-app-pub-3940256099942544/2934735716';

  // Production ad unit IDs
  static const String dashboardBannerAdUnitId =
      'ca-app-pub-5326232965412305/9406053435';
  static const String toolsBannerAdUnitId =
      'ca-app-pub-5326232965412305/9406053435';
  static const String communityBannerAdUnitId =
      'ca-app-pub-5326232965412305/9406053435';
  static const String profileBannerAdUnitId =
      'ca-app-pub-5326232965412305/9406053435';
  static const String settingsBannerAdUnitId =
      'ca-app-pub-5326232965412305/9406053435';

  /// Google Mobile Ads SDK is only supported on Android and iOS.
  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Returns test ad unit IDs automatically in debug builds to comply with AdMob policy.
  static String getAdUnitId(String productionId, {bool? isDebug}) {
    final useTestAds = isDebug ?? kDebugMode;
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? testBannerAdUnitIdIos
          : testBannerAdUnitIdAndroid;
    }
    return productionId;
  }
}
