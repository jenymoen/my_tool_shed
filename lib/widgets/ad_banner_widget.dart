import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/ad_constants.dart';
import '../utils/logger.dart';

class AdBannerWidget extends StatefulWidget {
  final String adUnitId;
  final EdgeInsets? padding;
  final Alignment alignment;

  const AdBannerWidget({
    super.key,
    required this.adUnitId,
    this.padding,
    this.alignment = Alignment.center,
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    if (AdConstants.isSupportedPlatform) {
      _loadConsentAndInitAd();
    }
  }

  Future<void> _loadConsentAndInitAd() async {
    bool personalized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      personalized = prefs.getBool('personalized_ads') ?? true;
    } catch (_) {}

    if (!mounted) return;
    _initBannerAd(nonPersonalizedAds: !personalized);
  }

  void _initBannerAd({required bool nonPersonalizedAds}) {
    if (!mounted || !AdConstants.isSupportedPlatform) return;

    try {
      _bannerAd?.dispose();
      _bannerAd = BannerAd(
        adUnitId: widget.adUnitId,
        size: AdSize.banner,
        request: AdRequest(nonPersonalizedAds: nonPersonalizedAds),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            AppLogger.debug('Banner ad loaded');
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _bannerAd = ad as BannerAd;
              _isAdLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            AppLogger.warning('Banner ad failed to load: ${error.message}');
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _isAdLoaded = false;
              });
            }
          },
        ),
      )..load();
    } catch (e, stackTrace) {
      AppLogger.error('Error initializing banner ad', e, stackTrace);
      _bannerAd?.dispose();
      _bannerAd = null;
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdConstants.isSupportedPlatform || !_isAdLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 4.0),
          child: Align(
            alignment: widget.alignment,
            child: SizedBox(
              height: _bannerAd!.size.height.toDouble(),
              width: _bannerAd!.size.width.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          ),
        ),
      ),
    );
  }
}
