import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/services/controllers/audio_controller.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/services/controllers/video_controller.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/state/audio_state.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/state/video_state.dart';

final slimAudioProvider = 
    AutoDisposeNotifierProvider<SlimAudioCtrl, SlimAudioState>(SlimAudioCtrl.new);  //provider for audio

final slimVideoProvider =
    AutoDisposeNotifierProvider<SlimVideoCtrl, SlimVideoState>(SlimVideoCtrl.new);  //provider for video