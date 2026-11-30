
class RewardedAdState {
  final bool isLoading;
  final bool isReady;
  final bool isShowing;
  final String? error;

  const RewardedAdState({
    this.isLoading = false,
    this.isReady = false,
    this.isShowing = false,
    this.error,
  });

  RewardedAdState copyWith({
    bool? isLoading,
    bool? isReady,
    bool? isShowing,
    String? error,
  }) {
    return RewardedAdState(
      isLoading: isLoading ?? this.isLoading,
      isReady: isReady ?? this.isReady,
      isShowing: isShowing ?? this.isShowing,
      error: error,
    );
  }
}
