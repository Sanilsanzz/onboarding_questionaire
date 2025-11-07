// video_recorder.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:onboarding_questionnaire/constants/assets/assets.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';
import 'package:onboarding_questionnaire/constants/textstyles/textstyles.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/viewmodel/providers/onboarding_question_providers.dart';
import 'package:video_player/video_player.dart';


class SlimVideoRecorderCard extends ConsumerStatefulWidget {
  const SlimVideoRecorderCard({
    super.key,
    this.onSaved,
    this.onDeleted,
    this.hintText = 'Recording Video...',
    this.accentColor = const Color(0xFF7C6AFF),
    this.startImmediately = false,
    this.cameraIcon,
    this.stopIcon,
    this.checkIcon,
    this.maxDuration = const Duration(minutes: 1),
    this.loopInDialog = false,
  });

  final ValueChanged<File?>? onSaved;
  final VoidCallback? onDeleted;
  final String hintText;
  final Color accentColor;
  final bool startImmediately;
  final String? cameraIcon; 
  final String? stopIcon;
  final String? checkIcon;
  final Duration maxDuration;
  final bool loopInDialog;

  @override
  ConsumerState<SlimVideoRecorderCard> createState() => _SlimVideoRecorderCardState();
}

class _SlimVideoRecorderCardState extends ConsumerState<SlimVideoRecorderCard> {
  bool _hasAutoStarted = false; // Track if we've already auto-started once

  static const double _previewHeight = 48;
  static const double _previewWidth = 48;
  

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(slimVideoProvider);
    final ctrl = ref.read(slimVideoProvider.notifier);

    // auto-start only on first time (when widget is first created)
    if (widget.startImmediately && !_hasAutoStarted && !s.recording && !s.hasTake && s.path == null) {
      _hasAutoStarted = true; 
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ctrl.startRecording(maxDuration: widget.maxDuration);
        final p = ref.read(slimVideoProvider).path;
        if (p != null) widget.onSaved?.call(File(p));
      });
    }

    final bg =  const Color(0xFF151515);
    final border = Colours.white1;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      height: 64,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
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

          // Content
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: _previewHeight,
                      width: _previewWidth,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withOpacity(0.08)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: (s.initialized && ctrl.player != null)
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final p = ctrl.player!;
                                    if (!p.value.isInitialized) {
                                      return const SizedBox.shrink();
                                    }
                                    final vidSize = p.value.size;
                                    final vw = (vidSize.width == 0 ? 1.0 : vidSize.width.toDouble());
                                    final vh = (vidSize.height == 0 ? 1.0 : vidSize.height.toDouble());

                                    return FittedBox(
                                      fit: BoxFit.cover,            
                                      clipBehavior: Clip.hardEdge,  
                                      child: SizedBox(
                                        width: vw,                  
                                        height: vh,
                                        child: VideoPlayer(p),      
                                      ),
                                    );
                                  },
                                ),

                                IgnorePointer(
                                  child: Center(
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.brown.shade400,
                                        shape: BoxShape.circle,
                                        boxShadow: const [
                                          BoxShadow(
                                            blurRadius: 12,
                                            offset: Offset(0, 6),
                                            color: Colors.black38,
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: SvgPicture.asset(Assets.play),
                                      ),
                                    ),
                                  ),
                                ),

                                // Tap to open dialog player
                                Positioned.fill(
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () {
                                        final p = s.path;
                                        if (p != null) {
                                          _openPlayerDialog(context, File(p), widget.loopInDialog);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Center(
                              child: Text(
                                s.recording ? 'Opening' : 'No video',
                                style: text2,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: Text(
                        s.recording
                            ? widget.hintText
                            : (s.hasTake ? 'Video Recorded' : 'Recording Video'),
                        key: ValueKey('${s.recording}_${s.hasTake}'),
                        style: b1Regular,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (s.duration != null)
                      Text(
                        '• ${_fmt(s.duration!)}',
                        style: m2Regular,
                      ),
                    const Spacer(),
                    if (s.hasTake)
                      InkWell(
                        onTap: () async {
                          await ctrl.delete();
                          widget.onDeleted?.call();
                          widget.onSaved?.call(null);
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

  /// Opens a modal dialog to play the video, leaving preview paused.
  Future<void> _openPlayerDialog(BuildContext context, File file, bool loop) async {
    VideoPlayerController? dialogCtrl;
    try {
      dialogCtrl = VideoPlayerController.file(file);
      await dialogCtrl.initialize();
      await dialogCtrl.setLooping(loop);
      await dialogCtrl.setVolume(1.0);
      await dialogCtrl.play();

      await showGeneralDialog(
        context: context,
        barrierLabel: 'Video',
        barrierDismissible: true,
        barrierColor: Colors.black87,
        transitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (context, anim1, anim2) {
          return SafeArea(
            child: Stack(
              children: [
                Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxW = constraints.maxWidth * 0.92;
                      final maxH = constraints.maxHeight * 0.78;
                      final aspect = dialogCtrl!.value.aspectRatio == 0
                          ? (16 / 9)
                          : dialogCtrl.value.aspectRatio;

                      double w = maxW;
                      double h = w / aspect;
                      if (h > maxH) {
                        h = maxH;
                        w = h * aspect;
                      }

                      return Material(
                        color: Colors.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: w,
                              height: h,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  VideoPlayer(dialogCtrl),
                                  _DialogControls(controller: dialogCtrl),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: w,
                              child: VideoProgressIndicator(
                                dialogCtrl,
                                allowScrubbing: true,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                colors: const VideoProgressColors(
                                  playedColor: Colors.white,
                                  bufferedColor: Colors.white38,
                                  backgroundColor: Colors.white24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } finally {
      await dialogCtrl?.pause();
      await dialogCtrl?.dispose();
    }
  }
}

/// Simple overlay controls for dialog 
class _DialogControls extends StatefulWidget {
  const _DialogControls({required this.controller});
  final VideoPlayerController controller;

  @override
  State<_DialogControls> createState() => _DialogControlsState();
}

class _DialogControlsState extends State<_DialogControls> {
  bool _showUi = true;
  void _toggleUi() => setState(() => _showUi = !_showUi);

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final v = c.value;
    final atEnd =
        v.isInitialized && (v.position >= v.duration - const Duration(milliseconds: 150));

    return GestureDetector(
      onTap: _toggleUi,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _showUi ? 1.0 : 0.0,
        child: Container(
          color: Colors.black26,
          child: Center(
            child: IconButton(
              iconSize: 64,
              color: Colors.white,
              icon: Icon(atEnd
                  ? Icons.replay_rounded
                  : (v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded)),
              onPressed: () async {
                if (atEnd) {
                  await c.seekTo(Duration.zero);
                  await c.play();
                } else if (v.isPlaying) {
                  await c.pause();
                } else {
                  await c.play();
                }
                if (mounted) setState(() {});
              },
            ),
          ),
        ),
      ),
    );
  }
}
