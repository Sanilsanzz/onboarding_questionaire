/// Model for experience type selection UI
class ExperienceTypeModel {
  final String title;
  final String iconType;
  final int id;
  final String imageUrl;

  const ExperienceTypeModel({
    required this.title,
    required this.iconType,
    required this.id,
    this.imageUrl = '',
  });

  static const List<ExperienceTypeModel> defaultTypes = [
    ExperienceTypeModel(
      id: 1,
      title: 'PARTY',
      iconType: 'disco',
      imageUrl: '',
    ),
    ExperienceTypeModel(
      id: 2,
      title: 'DINNER',
      iconType: 'steak',
      imageUrl: '',
    ),
    ExperienceTypeModel(
      id: 3,
      title: 'BRUNCH',
      iconType: 'cake',
      imageUrl: '',
    ),
  ];
}

/// Color mapping for experience types
class ExperienceTypeColors {
  static const partyColor = 0xFF8B4513; 
  static const dinnerColor = 0xFF333333; 
  static const brunchColor = 0xFFADD8E6; 

  static int getColorForType(String title) {
    switch (title.toUpperCase()) {
      case 'PARTY':
        return partyColor;
      case 'DINNER':
        return dinnerColor;
      case 'BRUNCH':
        return brunchColor;
      default:
        return dinnerColor;
    }
  }
}

