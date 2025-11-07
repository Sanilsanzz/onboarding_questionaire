import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';
import 'package:onboarding_questionnaire/constants/textstyles/textstyles.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/viewmodel/providers/onboarding_question_providers.dart';

class SlimAudioRecorderCard extends ConsumerStatefulWidget {
  const SlimAudioRecorderCard({
    super.key,
    this.onSaved,
    this.onCanceled,
    this.onDeleted,
    this.hintText = 'Recording Audio...',
    this.accentColor = Colours.secondaryAccent,
    this.startImmediately = false,
    this.micAsset,
    this.stopAsset,
    this.checkAsset, 
  });

  final ValueChanged<File?>? onSaved;
  final VoidCallback? onCanceled;
  final VoidCallback? onDeleted;
  final String hintText;
  final Color accentColor;
  final bool startImmediately;
  final String? micAsset;
  final String? stopAsset;
  final String? checkAsset;

  @override
  ConsumerState<SlimAudioRecorderCard> createState() => _SlimAudioRecorderCardState();
}

class _SlimAudioRecorderCardState extends ConsumerState<SlimAudioRecorderCard> {
  static const double _barThickness = 4;
  static const double _barSpacing = 6;
  static const double _waveHeight = 30;

  bool _justStopped = false;

  /// Bars prepared for the last measured width.
  int? _barsCache;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = ref.read(slimAudioProvider);
    if (widget.startImmediately && !s.recording && !s.hasTake && s.path == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ref.read(slimAudioProvider.notifier).start();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.read(slimAudioProvider.notifier);
    final s = ref.watch(slimAudioProvider);

    // Consider we have a take as soon as there’s a path OR provider says so.
    final bool hasTakeNow = s.hasTake || (s.path != null);

    final bg = const Color(0xFF151515);
    final border = Colours.white1;

    Future<void> _handleMainPress() async {
      // RECORDING -> STOP
      if (s.recording) {
        final file = await ctrl.stop();
        if (file != null) widget.onSaved?.call(file);

        // Prepare static waveform for the exact last measured width if known.
        if (_barsCache != null) {
          await ref.read(slimAudioProvider.notifier).ensurePreparedForSamples(_barsCache!);
        }
        // Show tick immediately; LayoutBuilder will (re)prepare if width changes.
        if (mounted) setState(() => _justStopped = true);
        return;
      }

      // AFTER STOP
      if (hasTakeNow || _justStopped) {
        if (_justStopped) {
          final p = ctrl.player;
          if (p != null) {
            await p.seekTo(0);
            await p.pausePlayer();
          }
          if (mounted) setState(() => _justStopped = false); // now show play/pause icons
          return;
        }

        // Already in play/pause mode
        final p = ctrl.player;
        if (p == null) return;

        if (s.preparedSamplesForWidth == null && _barsCache != null) {
          await ref.read(slimAudioProvider.notifier).ensurePreparedForSamples(_barsCache!);
        }

        try {
          if (p.playerState == PlayerState.playing) {
            await p.pausePlayer();
          } else {
            await p.seekTo(0);    
            await p.startPlayer();
          }
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Preparing audio… please try again.')),
            );
          }
          if (_barsCache != null) {
            await ref.read(slimAudioProvider.notifier)
                .ensurePreparedForSamples(_barsCache!);
          }
        }

        if (mounted) setState(() {}); // flip icon immediately
        return;
      }

      // IDLE -> START RECORDING
      await ctrl.start();
      if (mounted) setState(() => _justStopped = false);
    }

    Widget _mainIcon() {
      // Show STOP while recording \
      if (s.recording) {
        return widget.stopAsset != null
            ? SvgPicture.asset(
                widget.stopAsset!,
                width: 14,
                height: 14,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              )
            : const Icon(Icons.stop_rounded, color: Colors.white, size: 18);
      }

      // Immediately after first stop -> show TICK
      if (_justStopped) {
        return widget.checkAsset != null
            ? SvgPicture.asset(
                widget.checkAsset!,
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              )
            : const Icon(Icons.check_rounded, color: Colors.white, size: 20);
      }

      // After tick stage and we have a take -> show Play/Pause
      if (hasTakeNow) {
        final isPlaying = ctrl.player?.playerState == PlayerState.playing;
        return Icon(
          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 20,
        );
      }

      // MIC when truly idle (before any recording)
      return widget.micAsset != null
          ? SvgPicture.asset(
              widget.micAsset!,
              width: 14,
              height: 14,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            )
          : const Icon(Icons.mic_rounded, color: Colors.white, size: 18);
    }

    Widget _placeholderWave() {
      return Container(
        height: _waveHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white.withOpacity(0.06),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 132,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF171717), Color(0xFF111111)],
        ),
        boxShadow: const [BoxShadow(blurRadius: 20, offset: Offset(0, 8), color: Colors.black26)],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title row
                Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: Text(
                        s.recording
                            ? widget.hintText
                            : ((hasTakeNow || _justStopped) ? 'Audio Recorded' : 'Recording Audio...'),
                        key: ValueKey('${s.recording}_${hasTakeNow}_$_justStopped'),
                        style: b1Regular,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if ((hasTakeNow || _justStopped) && s.stoppedDuration != null)
                      Text('• ${_fmt(s.stoppedDuration!)}', style: m2Regular),
                    const Spacer(),
                    if (!s.recording && (hasTakeNow || _justStopped))
                      InkWell(
                        onTap: () async {
                          await ctrl.delete();
                          widget.onDeleted?.call();
                          widget.onSaved?.call(null);
                          if (mounted) setState(() => _justStopped = false);
                        },
                        child: SvgPicture.asset(
                          'assets/icons/trash-2.svg',
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(widget.accentColor, BlendMode.srcIn),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Controls + waveform + time
                Row(
                  children: [
                    GestureDetector(
                      onTap: _handleMainPress,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: widget.accentColor,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(blurRadius: 12, offset: Offset(0, 6), color: Colors.black38),
                          ],
                        ),
                        child: Center(child: _mainIcon()),
                      ),
                    ),

                    const SizedBox(width: 30),

                    // Wave area
                    Expanded(
                      child: SizedBox(
                        height: _waveHeight,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final double fullWidth = constraints.maxWidth;
                            // Calculate number of bars for this width 
                            int bars = (fullWidth / (_barThickness + _barSpacing)).floor();
                            if (bars < 16) bars = 16;
                            if (bars > 240) bars = 240;

                            // cache for immediate prepare on stop
                            _barsCache = bars;

                            // Live recording waveform
                            if (s.recording) {
                              return AudioWaveforms(
                                recorderController: ctrl.recorder,
                                enableGesture: false,
                                size: Size(fullWidth, _waveHeight),
                                waveStyle: WaveStyle(
                                  waveThickness: _barThickness,
                                  spacing: _barSpacing,
                                  waveCap: StrokeCap.round,
                                  showMiddleLine: false,
                                  extendWaveform: true,
                                  waveColor: Colors.white,
                                ),
                              );
                            }

                            // Finished take 
                            if (hasTakeNow || _justStopped) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                ref.read(slimAudioProvider.notifier).ensurePreparedForSamples(bars);
                              });

                              final player = ref.read(slimAudioProvider.notifier).player;
                              return (player == null)
                                  ? _placeholderWave()
                                  : AudioFileWaveforms(
                                      playerController: player,
                                      size: Size(fullWidth, _waveHeight),
                                      // Let the widget fit the waveform to the given width,
                                      waveformType: WaveformType.fitWidth,
                                      continuousWaveform: true,
                                      enableSeekGesture: false,
                                      playerWaveStyle: PlayerWaveStyle(
                                        fixedWaveColor: Colors.white,
                                        liveWaveColor: Colors.white,
                                        waveThickness: _barThickness,
                                        spacing: _barSpacing,
                                        waveCap: StrokeCap.round,
                                        showSeekLine: false,
                                      ),
                                    );
                            }

                            // Truly idle (before any recording)
                            return _placeholderWave();
                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 25),

                    // Time (live or final)
                    Text(
                      s.recording
                          ? _fmt(s.elapsed)
                          : ((hasTakeNow || _justStopped) && s.stoppedDuration != null
                              ? _fmt(s.stoppedDuration!)
                              : ''),
                      style: TextStyle(
                        color: widget.accentColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
