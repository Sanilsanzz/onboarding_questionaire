import 'package:flutter/material.dart';

/// Riverpod  Audio State
@immutable
class SlimAudioState {
  final bool recording;
  final bool hasTake;
  final String? path;
  final Duration elapsed;
  final Duration? stoppedDuration;
  final int? preparedSamplesForWidth;

  const SlimAudioState({
    this.recording = false,
    this.hasTake = false,
    this.path,
    this.elapsed = Duration.zero,
    this.stoppedDuration,
    this.preparedSamplesForWidth,
  });

  SlimAudioState copyWith({
    bool? recording,
    bool? hasTake,
    String? path,
    Duration? elapsed,
    Duration? stoppedDuration,
    int? preparedSamplesForWidth,
  }) {
    return SlimAudioState(
      recording: recording ?? this.recording,
      hasTake: hasTake ?? this.hasTake,
      path: path ?? this.path,
      elapsed: elapsed ?? this.elapsed,
      stoppedDuration: stoppedDuration ?? this.stoppedDuration,
      preparedSamplesForWidth: preparedSamplesForWidth ?? this.preparedSamplesForWidth,
    );
  }
}