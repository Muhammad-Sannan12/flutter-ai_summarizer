# NoteAI Code Structure & Architecture

## Project Structure

```
lib/
├── main.dart                           # App entry point with routing
├── core/
│   ├── constants/
│   │   └── app_colors.dart            # Color constants
│   └── theme/
│       └── app_theme.dart             # Material 3 theme configuration
└── screens/
    ├── splash/
    │   └── splash_screen.dart         # Splash screen implementation
    ├── onboarding/
    │   └── onboarding_screen.dart     # Onboarding flow
    ├── home/
    │   └── home_screen.dart           # Dashboard (with SummaryItem model)
    ├── create_summary/
    │   └── create_summary_screen.dart # Input screen
    ├── processing/
    │   └── processing_screen.dart     # Placeholder
    └── summary_result/
        └── summary_result_screen.dart # Placeholder

test/
└── widget_test.dart                    # UI and navigation tests
```

---

## Detailed Component Breakdown

### 1. Main App Entry (`lib/main.dart`)

**Purpose:** Application root widget with routing configuration

**Key Concepts:**
- `MaterialApp` - Root widget that wraps the entire app
- Named routes - Centralized navigation configuration
- Theme binding - Global Material 3 theme

**Code Structure:**
```dart
void main() {
  runApp(const MyApp());  // Start app with MyApp widget
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NoteAI',
      theme: AppTheme.lightTheme,      // Use centralized theme
      home: const SplashScreen(),        // Initial screen
      debugShowCheckedModeBanner: false, // Hide debug banner
      routes: {                          // Named route definitions
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
```

**Navigation Methods:**
- Initial: Home parameter in MaterialApp
- Named routes: `Navigator.of(context).pushReplacementNamed('/home')`
- Material routes: `Navigator.push(context, MaterialPageRoute(builder: ...))`

---

### 2. Splash Screen (`lib/screens/splash/splash_screen.dart`)

**Purpose:** App launch screen with branding and animations

**Widget Type:** `StatefulWidget` (requires animation state)

**Animation System:**
```dart
class _SplashScreenState extends State<SplashScreen> 
    with SingleTickerProviderStateMixin {  // Provides AnimationController
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  
  void _setupAnimations() {
    // Create controller (1500ms duration)
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,  // This state as vsync provider
    );
    
    // Fade animation: 0.0 → 1.0 (easeIn curve)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    
    // Scale animation: 0.8 → 1.0 (easeOut curve)
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _animationController.forward();  // Start animation
  }
  
  @override
  void dispose() {
    _animationController.dispose();  // Clean up resources
    super.dispose();
  }
}
```

**Lifecycle Management:**
1. `initState()` - Setup animations and start navigation timer
2. Build - Render animated UI
3. `dispose()` - Clean up AnimationController

**Key Widget:**
```dart
FadeTransition(          // Applies fade animation
  opacity: _fadeAnimation,
  child: ScaleTransition( // Applies scale animation
    scale: _scaleAnimation,
    child: Column(        // The UI being animated
      // Logo, text, loading indicator
    ),
  ),
)
```

**Navigation Trigger:**
```dart
void _navigateAfterDelay() async {
  await Future.delayed(const Duration(milliseconds: 2500));
  if (mounted) {  // Check widget is still active
    Navigator.of(context).pushReplacementNamed('/onboarding');
  }
}
```

---

### 3. Onboarding Screen (`lib/screens/onboarding/onboarding_screen.dart`)

**Purpose:** First-time user introduction to app features

**Widget Type:** `StatelessWidget` (no state changes needed)

**Key Structure:**
```dart
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(  // Enables scrolling
        child: Column(
          children: [
            _buildHeaderSection(context),     // Gradient header
            _buildContentSection(context),    // Main content
          ],
        ),
      ),
    );
  }
}
```

**Helper Method Pattern:**
```dart
Widget _buildFeatureItem({
  required IconData icon,
  required String title,
  required String description,
}) {
  return Row(  // Horizontal layout: icon + text
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Icon container (left)
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      SizedBox(width: 16),
      // Text content (right, flexible)
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ...),
            SizedBox(height: 4),
            Text(description, style: ...),
          ],
        ),
      ),
    ],
  );
}
```

**Button Implementation:**
```dart
SizedBox(
  width: double.infinity,  // Full width
  height: 56,              // Standard button height
  child: ElevatedButton(
    onPressed: () {
      Navigator.of(context).pushReplacementNamed('/home');
    },
    // Material 3 styling from AppTheme is applied automatically
    child: Text('Get Started'),
  ),
)
```

---

### 4. Home Dashboard (`lib/screens/home/home_screen.dart`)

**Purpose:** Main app dashboard showing summaries and actions

**Widget Type:** `StatelessWidget` (uses local sample data)

**Data Model:**
```dart
class SummaryItem {
  final String title;
  final String preview;
  final String date;
  final int wordCount;
  final int summaryLength;
  
  SummaryItem({
    required this.title,
    required this.preview,
    required this.date,
    required this.wordCount,
    required this.summaryLength,
  });
}
```

**Sample Data Creation:**
```dart
final recentSummaries = [
  SummaryItem(
    title: 'Flutter Best Practices',
    preview: 'Key points on state management...',
    date: 'Today',
    wordCount: 1240,
    summaryLength: 320,
  ),
  // More items...
];
```

**Main Layout Structure:**
```dart
Scaffold(
  appBar: AppBar(...),  // Header with settings
  body: SingleChildScrollView(
    child: Column(
      children: [
        // 1. Welcome section (Padding + Text)
        _buildWelcomeSection(),
        
        // 2. Create Summary card (Tappable container)
        _buildCreateSummaryCard(),
        
        // 3. Statistics (Two-column grid)
        _buildStatistics(),
        
        // 4. Recent summaries list
        _buildRecentSummariesList(recentSummaries),
      ],
    ),
  ),
)
```

**Advanced Pattern - Mapping List to Widgets:**
```dart
// Using .map() with spread operator for dynamic list
...recentSummaries.asMap().entries.map((entry) {
  final index = entry.key;      // List index
  final summary = entry.value;   // SummaryItem object
  
  return Padding(
    padding: EdgeInsets.only(
      bottom: index < recentSummaries.length - 1 ? 12 : 0,
    ),
    child: _buildSummaryCard(summary),
  );
}),
// Note: NO .toList() - directly in spread operator
```

**Reusable Card Builder:**
```dart
Widget _buildStatCard({
  required IconData icon,
  required String label,
  required String value,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.withOpacity(0.1)),
      boxShadow: [/* subtle shadow */],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        SizedBox(height: 12),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
      ],
    ),
  );
}
```

**Tappable Card Pattern:**
```dart
GestureDetector(
  onTap: () {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CreateSummaryScreen()),
    );
  },
  child: Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [/* shadow with primary color */],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    child: Row(
      children: [
        // Icon circle
        // Text (title + subtitle)
        // Arrow indicator
      ],
    ),
  ),
)
```

---

### 5. Create Summary Screen (`lib/screens/create_summary/create_summary_screen.dart`)

**Purpose:** Text input screen for new summaries

**Widget Type:** `StatefulWidget` (tracks text input state)

**State Management:**
```dart
class _CreateSummaryScreenState extends State<CreateSummaryScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isTextEntered = false;
  
  @override
  void dispose() {
    _textController.dispose();  // Clean up text controller
    super.dispose();
  }
}
```

**TextField with Character Counter:**
```dart
TextField(
  controller: _textController,
  maxLines: 10,
  minLines: 8,
  onChanged: (value) {
    setState(() {
      _isTextEntered = value.isNotEmpty;  // Update button state
    });
  },
  decoration: InputDecoration(
    hintText: 'Paste your notes here...',
    border: InputBorder.none,  // Custom border via Container
    contentPadding: EdgeInsets.all(16),
  ),
  style: TextStyle(color: AppColors.mainText),
)

// Character counter below input
Text(
  '${_textController.text.length} characters',
  style: TextStyle(color: AppColors.secondaryText),
)
```

**Conditional Button:**
```dart
ElevatedButton(
  onPressed: _isTextEntered
      ? () {
          // Handle summarization
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Summarization coming soon!')),
          );
        }
      : null,  // null onPressed = disabled
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    disabledBackgroundColor: Colors.grey.withOpacity(0.3),
  ),
  child: Text('Summarize'),
)
```

---

## Design System Integration

### Color Usage Pattern

```dart
// ✅ CORRECT: Use constants
Container(
  color: AppColors.primary,  // From app_colors.dart
)

// ❌ WRONG: Hardcoded colors
Container(
  color: Color(0xFF4358D5),  // Don't do this
)
```

### Typography Pattern

```dart
// ✅ CORRECT: Use theme
Text(
  'Title',
  style: Theme.of(context).textTheme.headlineSmall,
)

// ✅ ALSO CORRECT: Override specific properties
Text(
  'Title',
  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
    color: AppColors.secondaryText,  // Only override what's needed
  ),
)

// ❌ WRONG: Create new TextStyle
Text(
  'Title',
  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
)
```

### Spacing Pattern

```dart
// ✅ CORRECT: Consistent increments (8px base)
SizedBox(height: 8),   // 1 unit
SizedBox(height: 16),  // 2 units
SizedBox(height: 24),  // 3 units
SizedBox(height: 32),  // 4 units

// ✅ ALSO CORRECT: Semantic naming with EdgeInsets
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  child: // ...
)

// ❌ WRONG: Random values
SizedBox(height: 13),
SizedBox(height: 29),
```

---

## Common Patterns Used

### 1. Const Constructors
```dart
// ✅ BEST PRACTICE: Const for immutable widgets
const SizedBox(height: 16),
const Text('Hello'),
const MyWidget(key: super.key),

// Performance benefit: Widget reuse across tree
```

### 2. Named Parameters with Required
```dart
// ✅ BEST PRACTICE: Named parameters make code readable
void _buildCard({
  required IconData icon,
  required String title,
  String? subtitle,  // Optional
})

// Called with clarity
_buildCard(
  icon: Icons.star,
  title: 'Featured',
  subtitle: 'Premium content',
)
```

### 3. Widget Composition
```dart
// ✅ BEST PRACTICE: Smaller reusable methods
Scaffold(
  body: Column(
    children: [
      _buildHeader(),      // Extracted method
      _buildContent(),     // Easier to maintain
      _buildFooter(),      // Clear structure
    ],
  ),
)
```

### 4. Defensive Navigation
```dart
// ✅ BEST PRACTICE: Check mounted before navigation
if (mounted) {
  Navigator.of(context).pushReplacementNamed('/home');
}

// Prevents errors if widget disposed during async operation
```

### 5. Resource Cleanup
```dart
// ✅ BEST PRACTICE: Dispose controllers and listeners
@override
void dispose() {
  _animationController.dispose();
  _textController.dispose();
  super.dispose();  // Always call super last
}

// Prevents memory leaks and errors
```

---

## Testing Strategy

### Widget Testing Pattern
```dart
testWidgets('Description of what is tested', (WidgetTester tester) async {
  // 1. Build the widget
  await tester.pumpWidget(const MyApp());
  
  // 2. Find and verify UI elements
  expect(find.text('Expected Text'), findsOneWidget);
  expect(find.byType(ElevatedButton), findsWidgets);
  
  // 3. Simulate user interactions
  await tester.tap(find.byType(ElevatedButton).first);
  await tester.pumpAndSettle();  // Wait for animations
  
  // 4. Verify results
  expect(find.text('New Screen'), findsOneWidget);
});
```

**Key Test Methods:**
- `pump()` - Trigger rebuild once
- `pumpAndSettle()` - Trigger rebuilds until animations complete
- `tap()` - Simulate user tap
- `find.*` - Locate widgets by type/text/key

---

## Performance Considerations

### Optimization Techniques Used

1. **Const Constructors:** Reduce widget rebuilds
2. **SingleChildScrollView:** Prevent layout violations on overflow
3. **Spread Operator:** Efficient list rendering
4. **Helper Methods:** Code organization, not creating new widgets
5. **Stateless Where Possible:** Reduce rebuild triggers

### Avoided Anti-Patterns

- ❌ Building widgets in tight loops
- ❌ Large StatefulWidgets with multiple state variables
- ❌ Hardcoded style values
- ❌ Unnecessary nested containers
- ❌ Uncontrolled animations

---

## Future Extensibility

### Adding New Screens

1. Create file: `lib/screens/feature_name/feature_name_screen.dart`
2. Create StatelessWidget or StatefulWidget as needed
3. Add route to `main.dart` routes map
4. Import and use from other screens

### Adding Shared Widgets

1. Create: `lib/widgets/common/widget_name.dart`
2. Create reusable StatelessWidget
3. Document parameters and usage
4. Import where needed: `import 'package:ai_summarizer/widgets/common/widget_name.dart';`

### Theme Updates

1. Modify `AppTheme.lightTheme` in `app_theme.dart`
2. Add dark theme variant if needed
3. Changes apply globally (all screens automatically update)

---

## Code Quality Standards

### Applied Best Practices
✅ Null safety (`required` parameters, `?` for optional)
✅ Proper widget lifecycle (init, dispose)
✅ Descriptive naming conventions
✅ Documentation comments for public APIs
✅ Consistent formatting and indentation
✅ No unused imports or variables
✅ Material Design 3 compliance
✅ Responsive design consideration

### Linting Configuration
- Uses `flutter_lints/flutter.yaml`
- Zero issues reported
- Material design recommendations followed
- Dart style guide compliant

