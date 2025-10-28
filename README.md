# 2048 Game - Flutter Implementation

A modern implementation of the popular 2048 puzzle game built with Flutter and Dart.

## Features

### Core Game Features
- **4x4 Grid**: Classic 2048 game board with 16 tiles
- **Swipe Controls**: Intuitive swipe gestures to move tiles in all four directions
- **Tile Merging**: Combine tiles with the same number to create higher values
- **Score System**: Track current score and maintain high score
- **Game Over Detection**: Automatic game over when no moves are possible
- **Win Condition**: Celebrate when you reach 2048!

### UI/UX Features
- **Modern Design**: Clean, colorful interface with smooth animations
- **Dark/Light Theme**: Toggle between dark and light modes
- **Responsive Layout**: Adapts to different screen sizes
- **Smooth Animations**: Tile movement and merging animations
- **Haptic Feedback**: Tactile feedback for better user experience

### Technical Features
- **State Management**: Efficient game state management with streams
- **Persistence**: High score saved locally using SharedPreferences
- **Gesture Detection**: Advanced swipe gesture recognition
- **Animation System**: Custom animations for tile creation and merging
- **Clean Architecture**: Well-organized code structure with separation of concerns

## Game Rules

1. **Objective**: Combine numbered tiles to reach 2048
2. **Movement**: Swipe in any direction to move all tiles
3. **Merging**: Tiles with the same number merge when they collide
4. **New Tiles**: A new tile (2 or 4) appears after each move
5. **Game Over**: No moves possible when board is full and no merges available

## Controls

- **Swipe Up**: Move tiles upward
- **Swipe Down**: Move tiles downward  
- **Swipe Left**: Move tiles leftward
- **Swipe Right**: Move tiles rightward
- **Restart Button**: Start a new game
- **Theme Toggle**: Switch between dark and light modes

## Technical Implementation

### Architecture
- **Models**: Game state, tiles, and board logic
- **Controllers**: Game logic and state management
- **Screens**: Main game interface
- **Widgets**: Reusable UI components

### Key Components
- `GameController`: Manages game state and logic
- `GameBoard`: Handles board operations and tile movements
- `GameScreen`: Main game interface with gesture detection
- `TileWidget`: Individual tile display with animations
- `ScoreWidget`: Score and high score display

### Dependencies
- `shared_preferences`: For saving high scores
- `flutter`: Core Flutter framework

## Getting Started

### Prerequisites
- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation
1. Clone the repository
2. Navigate to the project directory
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the app

### Building
- **Android**: `flutter build apk`
- **iOS**: `flutter build ios`
- **Web**: `flutter build web`

## Game Strategy Tips

1. **Keep your highest tile in a corner**
2. **Build up one direction consistently**
3. **Don't mix up and down movements**
4. **Plan your moves ahead**
5. **Keep the board as clean as possible**

## Future Enhancements

- [ ] Undo functionality
- [ ] Different board sizes (3x3, 5x5)
- [ ] Power-ups and special tiles
- [ ] Multiplayer mode
- [ ] Achievement system
- [ ] Sound effects and music
- [ ] Custom themes and tile designs

## Contributing

Feel free to contribute to this project by:
- Reporting bugs
- Suggesting new features
- Submitting pull requests
- Improving documentation

## License

This project is open source and available under the MIT License.

---

**Enjoy playing 2048!** 🎮