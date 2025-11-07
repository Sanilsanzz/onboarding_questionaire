import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:onboarding_questionnaire/constants/assets/assets.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';
import 'package:onboarding_questionnaire/constants/textstyles/textstyles.dart';
import 'package:onboarding_questionnaire/features/common/widgets/background_pattern.dart';
import 'package:onboarding_questionnaire/features/common/widgets/wavy_clipper.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/view/widgets/active_segment.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/view/widgets/audio_recorder.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/view/widgets/video_recorder.dart';

class OnboardingQuestionScreen extends ConsumerStatefulWidget {
  const OnboardingQuestionScreen({super.key});

  @override
  ConsumerState<OnboardingQuestionScreen> createState() =>
      _OnboardingQuestionScreenState();
}

class _OnboardingQuestionScreenState
    extends ConsumerState<OnboardingQuestionScreen>
    with WidgetsBindingObserver {
  final TextEditingController _startTypingController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final VoidCallback _typingListener;

  bool _submitted = false;

  bool _showVideo = false;
  bool _showRecorder = false;
  bool _videoIconTapped = false;

  File? _recordedAudio;
  File? _recordedVideo;

  bool _wasKeyboardOpen = false;

  bool get _hasAudio => _recordedAudio != null;
  bool get _hasVideo => _recordedVideo != null;

  bool get _isNextEnabled => !_submitted && (_hasAudio || _hasVideo);
  bool get _shouldShowAVPicker => !(_hasAudio && _hasVideo);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _typingListener = () => setState(() => _submitted = false);
    _startTypingController.addListener(_typingListener);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _startTypingController.removeListener(_typingListener);
    _startTypingController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        curve: Curves.easeOut,
        duration: const Duration(milliseconds: 200),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardOpen = bottomInset > 0;

    // Detect transition: closed -> open, then auto-scroll so bottom actions are visible.
    if (isKeyboardOpen && !_wasKeyboardOpen) {
      _scrollToBottom();
    }
    _wasKeyboardOpen = isKeyboardOpen;

    return Scaffold(
      backgroundColor: Colours.base1,
      // keep false: keyboard overlays, we compensate with inset padding + autoscroll
      resizeToAvoidBottomInset: false,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: WavyBackgroundPattern(
          backgroundColor: Colours.base1,
          patternColor: Colours.surfaceWhite1,
          angleDegrees: 30,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  // scroll only when keyboard is open
                  physics: isKeyboardOpen
                      ? const ClampingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    20,
                    20,
                    20 + (isKeyboardOpen ? bottomInset : 0),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildNumber(),
                        const SizedBox(height: 15),
                        _buildQuestion(),
                        const SizedBox(height: 10),
                        _buildQuestion2(),
                        const SizedBox(height: 20),
                        _buildDescriptionField(),
                        const SizedBox(height: 20),

                        if (_showRecorder) ...[
                          SlimAudioRecorderCard(
                            startImmediately: true,
                            onSaved: (file) => setState(() {
                              _recordedAudio = file;
                              _submitted = false;
                              if (MediaQuery.of(context).viewInsets.bottom > 0) {
                                _scrollToBottom();
                              }
                            }),
                            onCanceled: () => setState(() {
                              _recordedAudio = null;
                              _submitted = false;
                              if (MediaQuery.of(context).viewInsets.bottom > 0) {
                                _scrollToBottom();
                              }
                            }),
                            onDeleted: () => setState(() {
                              _recordedAudio = null;
                              _submitted = false;
                              if (MediaQuery.of(context).viewInsets.bottom > 0) {
                                _scrollToBottom();
                              }
                            }),
                          ),
                          const SizedBox(height: 20),
                        ],

                        if (_showVideo) ...[
                          SlimVideoRecorderCard(
                            key: ValueKey(_videoIconTapped),
                            startImmediately: true,
                            onSaved: (file) => setState(() {
                              _recordedVideo = file;
                              _submitted = false;
                              _videoIconTapped = false;
                              if (MediaQuery.of(context).viewInsets.bottom > 0) {
                                _scrollToBottom();
                              }
                            }),
                            onDeleted: () => setState(() {
                              _recordedVideo = null;
                              _submitted = false;
                              _showVideo = false;
                              _videoIconTapped = false;
                              if (MediaQuery.of(context).viewInsets.bottom > 0) {
                                _scrollToBottom();
                              }
                            }),
                          ),
                          const SizedBox(height: 20),
                        ],

                        Row(
                          children: [
                            Expanded(child: _buildBottomActions()),
                          ],
                        ),
                        SizedBox(height: 40)
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colours.surfaceWhite1,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colours.text1, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: const WavyOutlineProgress(
        value: 0.7,
        height: 8,
        strokeWidth: 1.5,
        amplitude: 2,
        wavelength: 18,
        progressColor: Colours.primaryAccent,
        restColor: Colours.border2,
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.close, color: Colours.text1, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: Container(
            color: Colors.white.withOpacity(0.15),
          ),
        ),
      ),
    );
  }

  Widget _buildNumber() => Text('02', style: s1Regular);

  Widget _buildQuestion() {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Text(
      'Why do you want to host with us?',
      style: h2.copyWith(fontSize: isKeyboardOpen ? 14 : 24),
    );
  }

  Widget _buildQuestion2() => Text(
        'Tell us about your intent and what motivates you to create experiences.',
        style: m1Regular,
      );

  Widget _buildAudioVideoContainer() {
    const double radius = 8;
    final bool micActive = _showRecorder;
    final bool videoActive = _showVideo;
    final bool hasSelection = micActive || videoActive;
    final bool isLeft = micActive;
    final Color activeIcon = Colors.white;
    final Color inactiveIcon = Colours.text1.withOpacity(0.45);

    return SizedBox(
      width: 112,
      height: 56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colours.darkGrey, Colours.darkGrey],
                  ),
                ),
              ),
            ),
            if (hasSelection)
              AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment:
                    isLeft ? Alignment.centerLeft : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1,
                  child: HalfHighlight(
                    key: ValueKey(isLeft),
                    isLeft: isLeft,
                    radius: radius,
                  ),
                ),
              ),
            Center(
              child: SizedBox(
                height: 28,
                child: VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Colours.surfaceWhite2,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _showRecorder = true;
                        _showVideo = false;
                      });
                      if (MediaQuery.of(context).viewInsets.bottom > 0) {
                        _scrollToBottom();
                      }
                    },
                    child: Center(
                      child: SvgPicture.asset(
                        Assets.mic,
                        colorFilter: ColorFilter.mode(
                          micActive ? activeIcon : inactiveIcon,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _showVideo = true;
                        _showRecorder = false;
                        _videoIconTapped = true;
                      });
                      if (MediaQuery.of(context).viewInsets.bottom > 0) {
                        _scrollToBottom();
                      }
                    },
                    child: Center(
                      child: SvgPicture.asset(
                        Assets.video,
                        colorFilter: ColorFilter.mode(
                          videoActive ? activeIcon : inactiveIcon,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: Colours.level1, width: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Container(
      decoration: BoxDecoration(
        color: Colours.base2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: _startTypingController,
        style: b1Regular,
        maxLines: isKeyboardOpen ? 4 : 6,
        maxLength: 600,
        decoration:  InputDecoration(
          hintText: '/ Start typing here',
          hintStyle: h3Regular,
          contentPadding: EdgeInsets.all(16),
          border: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colours.primaryAccent),
          ),
          counterText: '',
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    const radius = 12.0;
    final bool enabled = _isNextEnabled;
    final bool showDimLook = !enabled;
    final bool showBrightLook = enabled;
    final Color labelColor =
        enabled ? Colors.white : Colors.white.withOpacity(0.34);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(enabled ? 0.25 : 0.12),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            onTap: enabled ? _handleNext : null,
            borderRadius: BorderRadius.circular(radius),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                      child: const SizedBox(),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colours.darkGrey.withOpacity(0.35),
                          Colours.darkGrey.withOpacity(0.35),
                        ],
                      ),
                    ),
                  ),
                  if (showDimLook)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 5.4,
                          colors: [
                            Colours.lightGrey.withOpacity(0.10),
                            (Colours.darkGrey).withOpacity(0.35),
                            Colours.lightGrey.withOpacity(0.00),
                          ],
                          stops: const [0.0, 0.65, 1.0],
                        ),
                      ),
                    ),
                  if (showBrightLook)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 6,
                          colors: [
                            Colours.lightGrey.withOpacity(0.85),
                            (Colours.darkGrey).withOpacity(0.30),
                            Colours.lightGrey.withOpacity(0.85),
                          ],
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withOpacity(showDimLook ? 0.45 : 0.30),
                          Colors.transparent,
                          Colors.black.withOpacity(showDimLook ? 0.45 : 0.30),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: Colors.white.withOpacity(enabled ? 0.28 : 0.14),
                        width: 1,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: Colors.white.withOpacity(enabled ? 0.10 : 0.06),
                        width: 1,
                      ),
                    ),
                  ),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Next', style: text1.copyWith(color: labelColor)),
                        const SizedBox(width: 10),
                        SvgPicture.asset(
                          Assets.forwardArrow,
                          colorFilter:
                              ColorFilter.mode(labelColor, BlendMode.srcIn),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    const double pickerWidth = 112;
    const double pickerHeight = 56;
    const double gap = 18;
    final bool showPicker = _shouldShowAVPicker;

    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: showPicker ? pickerWidth : 0,
          height: pickerHeight,
          child: IgnorePointer(
            ignoring: !showPicker,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              opacity: showPicker ? 1 : 0,
              child: _buildAudioVideoContainer(),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: showPicker ? gap : 0,
        ),
        Expanded(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: _buildNextButton(),
          ),
        ),
      ],
    );
  }

  Future<void> _handleNext() async {
    setState(() {
      _submitted = true;
      _showRecorder = false;
      _showVideo = false;
    });
  }
}
