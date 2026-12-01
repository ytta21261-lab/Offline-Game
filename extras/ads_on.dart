import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// ======== VERSI BERIKLAN ========
// ID di bawah masih ID TEST Google. Ganti dengan ID asli milikmu saat sudah punya akun AdMob.
const bool kChildSafe = true;
const String kBannerId = 'ca-app-pub-3940256099942544/6300978111';
const String kInterId = 'ca-app-pub-3940256099942544/1033173712';
const int kAdEveryPlays = 5;

class Ads {
  static int plays = 0;
  static InterstitialAd? _ad;
  static final ready = ValueNotifier<bool>(false);

  // Iklan baru diinisialisasi 3 detik setelah aplikasi terbuka, supaya menu tampil dulu.
  static Future<void> init() async {
    await Future.delayed(const Duration(seconds: 3));
    try {
      if (kChildSafe) {
        await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(
            tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes, maxAdContentRating: MaxAdContentRating.g));
      }
      await MobileAds.instance.initialize();
      ready.value = true;
      _load();
    } catch (_) {}
  }

  static void _load() {
    try {
      InterstitialAd.load(
          adUnitId: kInterId, request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: (a) => _ad = a, onAdFailedToLoad: (e) => _ad = null));
    } catch (_) {}
  }

  static void played() {
    plays++;
    final a = _ad;
    if (plays < kAdEveryPlays || a == null) return;
    plays = 0; _ad = null;
    a.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (x) { x.dispose(); _load(); },
        onAdFailedToShowFullScreenContent: (x, e) { x.dispose(); _load(); });
    try { a.show(); } catch (_) { _load(); }
  }
}

class BannerBox extends StatefulWidget {
  const BannerBox({super.key});
  @override State<BannerBox> createState() => _BannerS();
}
class _BannerS extends State<BannerBox> {
  BannerAd? b; bool ok = false;
  @override void initState() { super.initState(); Ads.ready.addListener(_go); _go(); }
  void _go() {
    if (!Ads.ready.value || b != null) return;
    try {
      b = BannerAd(adUnitId: kBannerId, size: AdSize.banner, request: const AdRequest(),
          listener: BannerAdListener(onAdLoaded: (_) { if (mounted) setState(() => ok = true); }, onAdFailedToLoad: (ad, e) { ad.dispose(); }))..load();
    } catch (_) {}
  }
  @override void dispose() { Ads.ready.removeListener(_go); b?.dispose(); super.dispose(); }
  @override Widget build(BuildContext c) => ok && b != null
      ? SizedBox(width: b!.size.width.toDouble(), height: b!.size.height.toDouble(), child: AdWidget(ad: b!))
      : const SizedBox.shrink();
}
