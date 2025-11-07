import 'experience_model.dart';
import 'experience_type_model.dart';

/// Mapper to convert API Experience model to UI 
class ExperienceMapper {
  static ExperienceTypeModel toExperienceTypeModel(Experience experience) {
    String iconType = _getIconTypeFromName(experience.name);
    
    return ExperienceTypeModel(
      id: experience.id,
      title: experience.name.toUpperCase(),
      iconType: iconType,
      imageUrl: experience.imageUrl,
    );
  }

  /// Maps list of API Experiences to list of ExperienceTypeModel
  static List<ExperienceTypeModel> toExperienceTypeModelList(
    List<Experience> experiences,
  ) {
    return experiences.map((e) => toExperienceTypeModel(e)).toList();
  }

  /// Determines icon type based on experience name
  static String _getIconTypeFromName(String name) {
    final lowerName = name.toLowerCase();
    
    if (lowerName.contains('party') || lowerName.contains('celebration')) {
      return 'disco';
    } else if (lowerName.contains('dinner') || lowerName.contains('meal')) {
      return 'steak';
    } else if (lowerName.contains('brunch') || lowerName.contains('breakfast')) {
      return 'cake';
    }
    
    // Default icon type
    return 'disco';
  }
}

