
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:pos_app/models/ad_service.dart';



final rewardedAdProvider =
    NotifierProvider<RewardedAdNotifier, RewardedAdState>(
  RewardedAdNotifier.new,
);

class RewardedAdNotifier extends Notifier<RewardedAdState> {
  RewardedAd? _rewardedAd;
  bool _disposed = false;

  static const String _adUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  @override
  RewardedAdState build() {
    ref.onDispose(() {
      _disposed = true;
      _rewardedAd?.dispose();
      _rewardedAd = null;
    });

    return const RewardedAdState();
  }

  // 1. Load advertisement
  void loadAd() {
    if (_disposed || state.isLoading || _rewardedAd != null) {
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
    );

    RewardedAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (_disposed) {
            ad.dispose();
            return;
          }

          _rewardedAd = ad;

          state = state.copyWith(
            isLoading: false,
            isReady: true,
          );

          debugPrint('Rewarded ad loaded');
        },
        onAdFailedToLoad: (error) {
          if (_disposed) return;

          _rewardedAd = null;

          state = state.copyWith(
            isLoading: false,
            isReady: false,
            error: error.message,
          );

          debugPrint('Ad loading failed: $error');
        },
      ),
    );
  }

  // 2. Show advertisement
  void showAd({
    required void Function(RewardItem reward) onRewardEarned,
  }) {
    final ad = _rewardedAd;

    if (ad == null) {
      loadAd();
      return;
    }

    // A rewarded ad can only be shown once.
    _rewardedAd = null;

    state = state.copyWith(
      isReady: false,
      isShowing: true,
    );

    ad.fullScreenContentCallback =
        FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();

        if (_disposed) return;

        state = state.copyWith(
          isShowing: false,
        );

        // Preload the next advertisement.
        loadAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();

        if (_disposed) return;

        state = state.copyWith(
          isShowing: false,
          error: error.message,
        );

        loadAd();
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        debugPrint(
          'Reward earned: ${reward.amount} ${reward.type}',
        );

        onRewardEarned(reward);
      },
    );
  }
}
