import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/state/video_state.dart';
import 'package:video_player/video_player.dart';

/// Riverpod Controller for video management
class SlimVideoCtrl extends AutoDisposeNotifier<SlimVideoState> {
  final ImagePicker _picker = ImagePicker();
  VideoPlayerController? _vp; 

  VideoPlayerController? get player => _vp;

  @override
  SlimVideoState build() {
    ref.onDispose(() {
      _vp?.removeListener(_tick);
      _vp?.dispose();
    });
    return const SlimVideoState();
  }

  Future<void> startRecording({Duration maxDuration = const Duration(minutes: 1)}) async {
    state = state.copyWith(recording: true);
    try {
      final xfile = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: maxDuration,
      );
      if (xfile == null) {
        // user cancelled
        state = state.copyWith(recording: false);
        return;
      }
      await _loadPreview(File(xfile.path));
    } catch (_) {
      state = state.copyWith(recording: false);
    }
  }

  /// Initialize preview controller and PAUSE.
  Future<void> _loadPreview(File file) async {
    _vp?.removeListener(_tick);
    await _vp?.dispose();

    final controller = VideoPlayerController.file(file);
    _vp = controller;

    await controller.initialize();
    await controller.setLooping(false);
    await controller.setVolume(0.0); 
    await controller.pause();        
    controller.addListener(_tick);

    state = state.copyWith(
      recording: false,
      hasTake: true,
      path: file.path,
      initialized: true,
      playing: false,               
      duration: controller.value.duration,
      position: Duration.zero,
    );
  }

  void _tick() {
    final v = _vp?.value;
    if (v == null) return;
    state = state.copyWith(
      initialized: v.isInitialized,
      duration: v.duration,
      position: v.position,
    );
  }

  Future<void> delete() async {
    _vp?.removeListener(_tick);
    await _vp?.dispose();
    _vp = null;

    if (state.path != null) {
      final f = File(state.path!);
      if (await f.exists()) {
        try { await f.delete(); } catch (_) {}
      }
    }

    state = const SlimVideoState();
  }
}