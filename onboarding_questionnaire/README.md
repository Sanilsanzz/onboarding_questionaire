# Onboarding Questionnaire

A Flutter application for onboarding hotspot hosts with an elegant, dark-themed UI and smooth user experience.

## 📱 Features

### 1. Experience Type Selection Screen

#### Core Functionality
- **Multiple Selection**: Users can select multiple experience type cards (Party, Dinner, Brunch, etc.)
- **Dynamic Reordering**: Selected cards automatically move to the first index while maintaining their original colors
- **Visual Feedback**: 
  - Selected cards display in full color
  - Unselected cards show a grayscale version of the background image
  - Smooth animations when cards are selected/deselected
- **Image Backgrounds**: Experience cards use `image_url` from API as background images
- **Custom Icons**: Each experience type has a custom-drawn icon (disco ball, steak, cake slice)

#### User Input
- **Multi-line Text Field**: 
  - Character limit: 250 characters
  - Placeholder: "/ Describe your perfect hotspot"
  - Responsive layout that adjusts when keyboard is open
- **Form Validation**: "Next" button is only enabled when at least one experience is selected AND description text is provided

#### State Management
- **Riverpod Integration**: Complete state management using Riverpod
- **State Persistence**: Selected experience IDs and description text are stored in state
- **State Logging**: Complete state is logged to console when "Next" button is clicked
- **Navigation**: Automatically navigates to next screen on successful validation

#### UI/UX Enhancements
- **Wavy Background Pattern**: Custom diagonal wavy pattern at 30° angle matching the progress indicator style
- **Progress Indicator**: Wavy outline progress bar in the AppBar showing completion status
- **Stamp-like Borders**: Custom perforated border effect on cards (if needed)
- **Dark Theme**: Consistent dark color scheme throughout
- **Typography**: Custom fonts using Google Fonts (Space Grotesk)
- **Responsive Design**: Handles keyboard appearance and viewport changes gracefully

### 2. Onboarding Question Screen

#### Core Functionality
- **Multi-line Text Field**: 
  - Character limit: 600 characters
  - Dynamic layout adjustments
- **Audio Recording**:
  - Waveform visualization during recording
  - Option to cancel while recording
  - Playback functionality
  - Delete recorded audio option
- **Video Recording**:
  - Video capture support
  - Playback functionality
  - Delete recorded video option
- **Dynamic UI**: 
  - Audio and video recording buttons are removed from bottom when corresponding asset is already recorded
  - Next button width animates when buttons disappear

## 🏗️ Architecture

### State Management
- **Riverpod**: Used for state management throughout the application
- **StateNotifier**: `ExperienceSelectionNotifier` manages experience selection state
- **FutureProvider**: Handles async API data fetching
- **Provider Pattern**: Modular provider setup for services and dependencies

### Project Structure
```
lib/
├── constants/
│   ├── assets/          # Asset paths
│   ├── colors/          # Color constants
│   ├── constants/       # App constants (base URL, etc.)
│   └── textstyles/      # Typography definitions
├── core/
│   └── dio_client.dart  # Dio HTTP client configuration
├── features/
│   ├── common/
│   │   └── widgets/     # Reusable widgets (background pattern, wavy clipper, etc.)
│   ├── exp_type_selection/
│   │   ├── models/      # Data models (Experience, ExperienceTypeModel, Mapper)
│   │   ├── repository/  # API service 
│   │   ├── state/       # State class (ExperienceSelectionState)
│   │   ├── view/
│   │   │   ├── screens/ # ExperienceTypeScreen
│   │   │   └── widgets/ # ExperienceCard widget
│   │   └── viewmodel/
│   │       ├── notifiers/ # ExperienceSelectionNotifier
│   │       └── providers/ # Riverpod providers
│   └── onboarding_question/
│       └── view/
│           └── screens/ # OnboardingQuestionScreen
└── main.dart
```

## 🔌 API Integration

### Configuration
- **Base URL**: `https://staging.chamberofsecrets.8club.co`
- **HTTP Client**: Dio with interceptors for logging
- **Endpoint**: `GET /v1/experiences?active=true`

### Data Flow
1. `ExperienceService` fetches data from API
2. `ExperienceMapper` converts API models to UI models
3. `ExperienceSelectionNotifier` manages the state
4. UI automatically updates via Riverpod watchers

### Error Handling
- Graceful fallback to default experience types on API failure
- Loading states displayed during API calls
- Error messages shown to users when API fails

## 🎨 UI Components

### Custom Widgets

#### WavyBackgroundPattern
- Diagonal wavy pattern at 30° angle
- Matches the wave formula from `WavyOutlineProgress`
- Applied only to body content (not AppBar)

#### WavyOutlineProgress
- Custom progress indicator with wavy outline
- Used in AppBar to show completion status
- Configurable amplitude, wavelength, and colors

#### ExperienceCard
- Displays experience with background image
- Grayscale filter for unselected state
- Custom icons for each experience type
- Smooth color transitions on selection

#### StampBorder (if used)
- Perforated border effect with outward notches
- Custom painter for stamp-like appearance

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ^3.8.1
- Dart SDK compatible with Flutter version

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd onboarding_questionnaire
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

## 🎯 Key Features Implementation

### Experience Selection with Auto-Reordering
- When a user selects an experience card, it automatically moves to the first position
- Selected cards maintain their original colors
- Multiple selections are supported - all selected cards appear first
- Smooth scroll animation to show newly selected cards

### State Management Flow
1. User taps a card → `toggleExperienceSelection()` is called
2. State updates with new selection
3. List is automatically reordered (selected items first)
4. UI updates reactively via Riverpod
5. Scroll animation shows the newly selected card

### Color Preservation
- Colors are determined by experience type (not position)
- Each experience type has an associated color
- Colors persist when cards are reordered

## 🎨 Design System

## 📝 Notes

- The app uses a dark theme throughout
- State is logged to console when navigating to next screen
- The app handles keyboard appearance gracefully
- Responsive design adapts to different screen sizes

## 🔄 Future Enhancements

- [ ] Add more experience types
- [ ] Implement offline support
- [ ] Add analytics tracking
- [ ] Enhance error handling with retry mechanisms

## 📄 License

This project is for interview/assessment purposes.
