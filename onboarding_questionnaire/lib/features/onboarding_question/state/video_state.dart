import 'package:flutter/material.dart';

/// Riverpod Video State
@immutable
class SlimVideoState {
  final bool recording;            
  final bool hasTake;               
  final String? path;             
  final bool initialized;          
  final bool playing;              
  final Duration? duration;       
  final Duration position;        

  const SlimVideoState({
    this.recording = false,
    this.hasTake = false,
    this.path,
    this.initialized = false,
    this.playing = false,
    this.duration,
    this.position = Duration.zero,
  });

  SlimVideoState copyWith({
    bool? recording,
    bool? hasTake,
    String? path,
    bool? initialized,
    bool? playing,
    Duration? duration,
    Duration? position,
  }) {
    return SlimVideoState(
      recording: recording ?? this.recording,
      hasTake: hasTake ?? this.hasTake,
      path: path ?? this.path,
      initialized: initialized ?? this.initialized,
      playing: playing ?? this.playing,
      duration: duration ?? this.duration,
      position: position ?? this.position,
    );
  }
}