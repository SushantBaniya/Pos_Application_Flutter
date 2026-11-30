
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdService {
  RewardedAd? _rewardedAd;

  bool get isAdReady => _rewardedAd != null;

  // Google's Android test rewarded ad ID
  static const String _adUnitId =
      'ca-app-pub-6647351932757945/7854601879';

  void loadAd() {
    RewardedAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          print('Rewarded ad loaded successfully');
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          print('Ad failed to load: $error');
        },
      ),
    );
  }

  void showAd({
    required Function(RewardItem reward) onRewardEarned,
  }) {
    final ad = _rewardedAd;

    if (ad == null) {
      print('Ad is not ready');
      loadAd();
      return;
    }

    _rewardedAd = null;

    ad.fullScreenContentCallback =
        FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadAd(); // Preload the next ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadAd();
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        onRewardEarned(reward);
      },
    );
  }

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}
