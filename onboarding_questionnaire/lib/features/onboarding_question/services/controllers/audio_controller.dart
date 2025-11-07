import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/state/audio_state.dart';

/// Riverpod Controller for audio management
class SlimAudioCtrl extends AutoDisposeNotifier<SlimAudioState> {
  late final RecorderController _rec;
  PlayerController? _player;
  Timer? _timer;

  RecorderController get recorder => _rec;
  PlayerController? get player => _player;

  @override
  SlimAudioState build() {
    _rec = RecorderController()
      ..androidEncoder = AndroidEncoder.aac
      ..androidOutputFormat = AndroidOutputFormat.mpeg4
      ..iosEncoder = IosEncoder.kAudioFormatMPEG4AAC
      ..bitRate = 128000
      ..sampleRate = 44100;

    ref.onDispose(() {
      _timer?.cancel();
      _rec.dispose();
      _player?.dispose();
    });

    return const SlimAudioState();
  }

  Future<bool> _ensureMic() async {
    final s = await Permission.microphone.request();
    return s.isGranted;
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(elapsed: state.elapsed + const Duration(seconds: 1));
    });
  }

  void _stopTicker() => _timer?.cancel();

  Future<String> _tempPath() async {
    final d = await getTemporaryDirectory();
    return '${d.path}/rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  Future<void> start() async {
    if (!await _ensureMic()) return;

    _player?.dispose();
    _player = null;

    state = state.copyWith(
      hasTake: false,
      stoppedDuration: null,
      preparedSamplesForWidth: null,
      elapsed: Duration.zero,
    );

    final path = await _tempPath();
    await _rec.record(path: path);
    state = state.copyWith(recording: true, path: path);
    _startTicker();
  }

  /// Stop recording. Returns the saved File 
  Future<File?> stop() async {
    final saved = await _rec.stop();
    _stopTicker();

    if (saved == null || state.path == null) {
      state = state.copyWith(recording: false, hasTake: false);
      return null;
    }

    final file = File(state.path!);
    if (!file.existsSync()) {
      state = state.copyWith(recording: false, hasTake: false);
      return null;
    }

    // Prepare player immediately so waveform is ready next frame.
    _player?.dispose();
    _player = PlayerController();

    const int initialSamples = 60; // safe default; will re-prepare for width later
    await _player!.preparePlayer(
      path: state.path!,
      shouldExtractWaveform: true,
      noOfSamples: initialSamples,
    );
    await _player!.seekTo(0);
    await _player!.pausePlayer();

    state = state.copyWith(
      recording: false,
      hasTake: true,
      stoppedDuration: state.elapsed,
      preparedSamplesForWidth: initialSamples,
    );
    return file;
  }

  Future<void> cancel() async {
    if (state.recording) {
      await _rec.stop();
    }
    _stopTicker();

    if (state.path != null) {
      final f = File(state.path!);
      if (await f.exists()) await f.delete();
    }

    _player?.dispose();
    _player = null;

    state = const SlimAudioState();
  }

  Future<void> delete() async {
    if (state.path != null) {
      final f = File(state.path!);
      if (await f.exists()) await f.delete();
    }
    _player?.dispose();
    _player = null;

    state = const SlimAudioState();
  }

  /// Prepare the file-waveform for a specific number of samples (bar count)
  /// only if necessary. Also seek to 0 so we render from the beginning.
  Future<void> ensurePreparedForSamples(int samples) async {
    if (_player == null || state.path == null) return;
    if (state.preparedSamplesForWidth == samples) return;

    await _player!.preparePlayer(
      path: state.path!,
      shouldExtractWaveform: true,
      noOfSamples: samples,
    );
    await _player!.seekTo(0);     // show entire waveform from the start
    await _player!.pausePlayer(); // keep static bars

    state = state.copyWith(preparedSamplesForWidth: samples);
  }
}