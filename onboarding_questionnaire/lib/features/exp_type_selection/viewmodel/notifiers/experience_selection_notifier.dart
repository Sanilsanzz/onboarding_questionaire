import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/state/experience_selection_state.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/models/experience_mapper.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/models/experience_type_model.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/viewmodel/providers/experience_providers.dart';

/// StateNotifier for managing experience selection state
class ExperienceSelectionNotifier extends StateNotifier<ExperienceSelectionState> {
  final Ref ref;

  ExperienceSelectionNotifier(this.ref) : super(const ExperienceSelectionState()) {
    _loadExperiences();
  }

  /// Load experiences from API
  Future<void> _loadExperiences() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Await the future directly to get the actual data
      final experiences = await ref.read(experiencesProvider.future);
      
      if (experiences.isEmpty) {
        // If API returns empty, use default types
        state = state.copyWith(
          experienceTypes: ExperienceTypeModel.defaultTypes,
          isLoading: false,
        );
      } else {
        // Convert API experiences to UI models
        final experienceTypes = ExperienceMapper.toExperienceTypeModelList(experiences);
        state = state.copyWith(
          experienceTypes: experienceTypes,
          isLoading: false,
          selectedExperienceIds: const {}, // No default selection for multiple selection
        );
      }
    } catch (e) {
      // On exception, use default types as fallback
      state = state.copyWith(
        experienceTypes: ExperienceTypeModel.defaultTypes,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Refresh experiences from API
  Future<void> refreshExperiences() async {
    await _loadExperiences();
  }

  /// Toggle selection for an experience by ID (multiple selection)
  /// Also reorders the list to put selected items first
  void toggleExperienceSelection(int experienceId) {
    final newSelection = state.toggleSelection(experienceId);
    
    // Reorder list: selected items first, then unselected items
    final reorderedList = _reorderExperiencesWithSelectedFirst(newSelection);
    
    state = state.copyWith(
      selectedExperienceIds: newSelection,
      experienceTypes: reorderedList,
    );
  }
  
  /// Reorders experiences so selected ones appear first, maintaining their relative order
  List<ExperienceTypeModel> _reorderExperiencesWithSelectedFirst(Set<int> selectedIds) {
    final currentList = List<ExperienceTypeModel>.from(state.experienceTypes);
    
    // Separate selected and unselected items
    final selectedItems = <ExperienceTypeModel>[];
    final unselectedItems = <ExperienceTypeModel>[];
    
    for (final experience in currentList) {
      if (selectedIds.contains(experience.id)) {
        selectedItems.add(experience);
      } else {
        unselectedItems.add(experience);
      }
    }
    
    // Return selected items first, then unselected items
    return [...selectedItems, ...unselectedItems];
  }

  /// Toggle selection for an experience by index (for backward compatibility)
  void toggleExperienceSelectionByIndex(int index) {
    if (index >= 0 && index < state.experienceTypes.length) {
      final experienceId = state.experienceTypes[index].id;
      toggleExperienceSelection(experienceId);
    }
  }

  /// Select an experience by index (for backward compatibility)
  void selectExperience(int index) {
    toggleExperienceSelectionByIndex(index);
  }

  /// Clear all selections
  void clearSelections() {
    state = state.copyWith(selectedExperienceIds: const {});
  }

  /// Update description text
  void updateDescription(String description) {
    state = state.copyWith(description: description);
  }

  /// Clear description
  void clearDescription() {
    state = state.copyWith(description: '');
  }

  /// Reset to initial state
  void reset() {
    state = const ExperienceSelectionState();
    _loadExperiences();
  }

  /// Set loading state
  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  /// Set error message
  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Set experience types directly (used when API data is available)
  void setExperienceTypes(List<ExperienceTypeModel> experienceTypes) {
    state = state.copyWith(
      experienceTypes: experienceTypes,
      isLoading: false,
      selectedExperienceIds: const {}, 
    );
  }
}

/// Provider for ExperienceSelectionNotifier
final experienceSelectionNotifierProvider =
    StateNotifierProvider<ExperienceSelectionNotifier, ExperienceSelectionState>(
  (ref) => ExperienceSelectionNotifier(ref),
);

