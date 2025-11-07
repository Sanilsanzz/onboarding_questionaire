import 'package:onboarding_questionnaire/features/exp_type_selection/models/experience_type_model.dart';

/// State class for experience selection screen
class ExperienceSelectionState {
  final Set<int> selectedExperienceIds; 
  final String description;
  final List<ExperienceTypeModel> experienceTypes;
  final bool isLoading;
  final String? error;

  const ExperienceSelectionState({
    Set<int>? selectedExperienceIds,
    this.description = '',
    this.experienceTypes = ExperienceTypeModel.defaultTypes,
    this.isLoading = false,
    this.error,
  }) : selectedExperienceIds = selectedExperienceIds ?? const {};

  ExperienceSelectionState copyWith({
    Set<int>? selectedExperienceIds,
    String? description,
    List<ExperienceTypeModel>? experienceTypes,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ExperienceSelectionState(
      selectedExperienceIds: selectedExperienceIds ?? this.selectedExperienceIds,
      description: description ?? this.description,
      experienceTypes: experienceTypes ?? this.experienceTypes,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  /// Get list of selected experiences
  List<ExperienceTypeModel> get selectedExperiences {
    return experienceTypes
        .where((experience) => selectedExperienceIds.contains(experience.id))
        .toList();
  }

  /// Get list of selected experience IDs
  List<int> get selectedIds {
    return selectedExperienceIds.toList();
  }

  /// Check if an experience ID is selected
  bool isSelected(int experienceId) {
    return selectedExperienceIds.contains(experienceId);
  }

  /// Toggle selection for an experience ID
  Set<int> toggleSelection(int experienceId) {
    final newSelection = Set<int>.from(selectedExperienceIds);
    if (newSelection.contains(experienceId)) {
      newSelection.remove(experienceId);
    } else {
      newSelection.add(experienceId);
    }
    return newSelection;
  }

  bool get canProceed => selectedExperienceIds.isNotEmpty && description.trim().isNotEmpty;
}

