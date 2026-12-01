import 'package:flutter/material.dart';

// MODE TANPA IKLAN (sementara, untuk memastikan aplikasi bisa dibuka normal).
// API-nya sama dengan versi beriklan, jadi main.dart tidak perlu diubah.
const bool kChildSafe = true;
const String kBannerId = 'ca-app-pub-3940256099942544/6300978111';
const String kInterId = 'ca-app-pub-3940256099942544/1033173712';
const int kAdEveryPlays = 5;

class Ads {
  static int plays = 0;
  static Future<void> init() async {}
  static void played() { plays++; }
}

class BannerBox extends StatelessWidget {
  const BannerBox({super.key});
  @override Widget build(BuildContext c) => const SizedBox.shrink();
}
