enum SynthPhase {
  idle,
  loadingVoices,
  preparing,
  synthesizing,
  playing,
  paused,
  stopped,
  error,
}

class SynthState {
  const SynthState({
    this.phase = SynthPhase.idle,
    this.progress = 0,
    this.message,
    this.error,
  });

  final SynthPhase phase;
  final double progress;
  final String? message;
  final String? error;

  bool get isBusy =>
      phase == SynthPhase.preparing || phase == SynthPhase.synthesizing;

  bool get hasError => phase == SynthPhase.error;

  SynthState copyWith({
    SynthPhase? phase,
    double? progress,
    String? message,
    String? error,
    bool clearMessage = false,
    bool clearError = false,
  }) {
    return SynthState(
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      message: clearMessage ? null : (message ?? this.message),
      error: clearError ? null : (error ?? this.error),
    );
  }
}
