import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:onboarding_questionnaire/constants/assets/assets.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';
import 'package:onboarding_questionnaire/constants/textstyles/textstyles.dart';
import 'package:onboarding_questionnaire/features/common/widgets/background_pattern.dart';
import 'package:onboarding_questionnaire/features/common/widgets/wavy_clipper.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/models/experience_type_model.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/state/experience_selection_state.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/view/widgets/experience_card.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/viewmodel/notifiers/experience_selection_notifier.dart';
import 'package:onboarding_questionnaire/features/onboarding_question/view/screens/onboarding_question_screen.dart';

class ExperienceTypeScreen extends ConsumerStatefulWidget {
  const ExperienceTypeScreen({super.key});

  @override
  ConsumerState<ExperienceTypeScreen> createState() => _ExperienceTypeScreenState();
}

class _ExperienceTypeScreenState extends ConsumerState<ExperienceTypeScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_onDescriptionChanged);
  }

  @override
  void dispose() {
    _descriptionController.removeListener(_onDescriptionChanged);
    _descriptionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged() {
    final notifier = ref.read(experienceSelectionNotifierProvider.notifier);
    notifier.updateDescription(_descriptionController.text);
  }

  void _handleNext() {
    final state = ref.read(experienceSelectionNotifierProvider);
    if (state.canProceed) {
      print('Can proceed with state: ${state.canProceed}');
      print('Selected Experience Ids: ${state.selectedIds}');
      print('Selected Experiences: ${state.selectedExperiences.map((e) => e.title).toList()}');
      print('Description: ${state.description}');
      _descriptionController.clear();
      Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingQuestionScreen()));
    }
  }

  double rotationFor(int i) {
    switch (i % 3) {
      case 0: return -2.5;
      case 1: return  2.5;
      default: return 0;
    }
  }

  Future<void> _onCardTap(int index, int experienceId) async {
    final notifier = ref.read(experienceSelectionNotifierProvider.notifier);
    final state = ref.read(experienceSelectionNotifierProvider);
    
    // Check if this card is currently selected
    final wasSelected = state.isSelected(experienceId);
    
    // Toggle selection (this will also reorder the list in the notifier)
    notifier.toggleExperienceSelection(experienceId);
    
    // If the card was just selected (not deselected), scroll to show it at the start
    if (!wasSelected) {
      // Wait a frame for the list to reorder
      await Future.delayed(const Duration(milliseconds: 50));
      
      // Scroll to the start to show the newly selected card
      if (mounted && _scrollController.hasClients) {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(experienceSelectionNotifierProvider);

    return Scaffold(
      backgroundColor: Colours.base1,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: WavyBackgroundPattern(
          backgroundColor: Colours.base1,
          patternColor: Colours.surfaceWhite1,
          angleDegrees: 30,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildNumber(),
                const SizedBox(height: 10),
                _buildQuestion(),
                _buildExperienceCards(state),
                _buildDescriptionField(),
                const SizedBox(height: 17),
                _buildNextButton(state),
              ],
            ),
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
        onPressed: () => SystemNavigator.pop(),
      ),
      title: const WavyOutlineProgress(
        value: 0.4,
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
          onPressed: () =>  SystemNavigator.pop(),
        ),
      ],
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: Container(color: Colors.white.withOpacity(0.15)),
        ),
      ),
    );
  }

  Widget _buildNumber() => Text('01', style: s1Regular);

  Widget _buildQuestion() {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Text(
      'What kind of experiences do you want to host?',
      style: h2.copyWith(
        fontSize: isKeyboardOpen ? 14 : 24,
        fontWeight: isKeyboardOpen ? FontWeight.w400 : FontWeight.w700,
      ),
    );
  }

  Widget _buildExperienceCards(ExperienceSelectionState state) {
    final notifier = ref.read(experienceSelectionNotifierProvider.notifier);

    if (state.isLoading) {
      return const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator(color: Colours.text1)),
      );
    }

    if (state.error != null && state.experienceTypes.isEmpty) {
      return SizedBox(
        height: 140,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Failed to load experiences', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: () => notifier.refreshExperiences(), child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (state.experienceTypes.isEmpty) {
      return const SizedBox(
        height: 150,
        child: Center(child: Text('No experiences available', style: TextStyle(color: Colors.white70))),
      );
    }

    return SizedBox(
      height: 130,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: state.experienceTypes.length,
        itemBuilder: (context, index) {
          final experience = state.experienceTypes[index];
          final color = Color(ExperienceTypeColors.getColorForType(experience.title));
          final isSelected = state.isSelected(experience.id);

          return Hero(
            tag: 'experience_${experience.id}',
            child: Material(
              color: Colors.transparent,
              child: ExperienceCard(
                key: ValueKey(experience.id),
                title: experience.title,
                iconType: experience.iconType,
                backgroundColor: color,
                imageUrl: experience.imageUrl,
                isSelected: isSelected,
                rotationDeg: rotationFor(index),
                onTap: () => _onCardTap(index, experience.id),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDescriptionField() {
    final state = ref.watch(experienceSelectionNotifierProvider);
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    if (_descriptionController.text != state.description) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _descriptionController.text = state.description;
      });
    }

    return Container(
      decoration: BoxDecoration(
        color: Colours.base2, 
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: _descriptionController,
        style: b1Regular,
        maxLines: isKeyboardOpen ? 2 : 3,
        maxLength: 250,
        decoration: InputDecoration(
          hintText: '/ Describe your perfect hotspot',
          hintStyle: h3Regular,
          contentPadding: const EdgeInsets.all(16),
          border: InputBorder.none,
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colours.primaryAccent),
          ),
          counterText: '',
        ),
      ),
    );
  }

  Widget _buildNextButton(ExperienceSelectionState state) {
    final enabled = state.canProceed;
    const radius = 12.0;
    final bool showDimLook = !enabled;
    final bool showBrightLook = enabled;
    final Color labelColor = enabled ? Colors.white : Colors.white.withOpacity(0.34);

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
                            Colours.darkGrey.withOpacity(0.35),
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
                            Colours.darkGrey.withOpacity(0.30),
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
                          colorFilter: ColorFilter.mode(labelColor, BlendMode.srcIn),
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
}
