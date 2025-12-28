import 'package:flutter/material.dart';
// Note: In a real Flutter project, you would need to add
// 'provider: ^6.0.5' (or latest) to your pubspec.yaml file.
import 'package:provider/provider.dart';

// --- 1. Data Model ---
class OnboardingPage {
  final String title;
  final String description;
  final Color color;

  OnboardingPage(this.title, this.description, this.color);
}

// Global list of onboarding content
final List<OnboardingPage> pages = [
  OnboardingPage(
    'Step One: Welcome',
    'We are using Provider to manage the state of the current page index.',
    Colors.deepPurple.shade600,
  ),
  OnboardingPage(
    'Step Two: Features',
    'The page indicator above is updated instantly via the ChangeNotifier.',
    Colors.teal.shade600,
  ),
  OnboardingPage(
    'Step Three: Personalize',
    'This structure separates UI from logic, improving maintainability.',
    Colors.orange.shade600,
  ),
  OnboardingPage(
    'Step Four: Finish',
    'You are all set! Click "Get Started" to proceed.',
    Colors.green.shade600,
  ),
];

// --- 2. State Management (ChangeNotifier) ---
class OnboardingModel extends ChangeNotifier {
  int _currentPageIndex = 0;

  // Public getter for the current 0-based index
  int get currentPageIndex => _currentPageIndex;

  // Public getter for total pages (used by the indicator)
  int get totalPages => pages.length;

  // Method to update the index and notify listeners
  void updatePageIndex(int index) {
    if (_currentPageIndex != index) {
      _currentPageIndex = index;
      notifyListeners();
    }
  }
}

// --- 3. Main Application Setup ---
void main() {
  runApp(const OnboardingApp());
}

class OnboardingApp extends StatelessWidget {
  const OnboardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Provider Onboarding',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Wrap the home screen with the ChangeNotifierProvider
      home: ChangeNotifierProvider(
        create: (context) => OnboardingModel(),
        child: const OnboardingScreen(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- 4. UI Components ---

// Widget to display the page number (e.g., "1/4")
class PageIndicator extends StatelessWidget {
  const PageIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the model to rebuild whenever _currentPageIndex changes
    final model = context.watch<OnboardingModel>();
    final currentPage = model.currentPageIndex + 1; // Convert to 1-based index
    final totalPages = model.totalPages;

    // Get the color for the indicator based on the current page
    final indicatorColor = pages[model.currentPageIndex].color;

    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(top: 60.0, right: 24.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(12.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            // Display the requested format: "1/4"
            '$currentPage/$totalPages',
            style: TextStyle(
              color: indicatorColor,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

// Widget for the main PageView content
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Widget _buildPageContent(OnboardingPage page) {
    return Container(
      color: page.color,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.spa,
                size: 80.0,
                color: Colors.white,
              ),
              const SizedBox(height: 40.0),
              Text(
                page.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20.0),
              Text(
                page.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 18.0,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read the model instance once, since the PageView doesn't need to rebuild
    // when the index changes, it just needs to *tell* the model to update.
    final model = context.read<OnboardingModel>();
    final pageController = PageController();

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // The PageView uses the model's update function
          PageView.builder(
            controller: pageController,
            itemCount: pages.length,
            onPageChanged: (index) {
              // Call the model's method to update the state
              model.updatePageIndex(index);
            },
            itemBuilder: (context, index) {
              return _buildPageContent(pages[index]);
            },
          ),

          // The Indicator widget listens to the model directly
          const PageIndicator(),

          // Animated Dot Indicator (Listens via Consumer for the current page index)
          const Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 60.0),
              child: DotIndicator(),
            ),
          ),

          // 'Skip'/'Get Started' Button (Listens via Consumer)
          Align(
            alignment: Alignment.bottomRight,
            child: Consumer<OnboardingModel>(
              builder: (context, model, child) {
                final isLastPage = model.currentPageIndex == model.totalPages - 1;
                final color = pages[model.currentPageIndex].color;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20.0, right: 20.0),
                  child: isLastPage
                      ? ElevatedButton(
                    onPressed: () {
                      print('Onboarding Finished!');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 8,
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  )
                      : TextButton(
                    onPressed: () {
                      // Use the PageController to jump to the last page
                      pageController.animateToPage(
                        model.totalPages - 1,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Text(
                      'Skip',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Helper widget for the animated dots
class DotIndicator extends StatelessWidget {
  const DotIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    // Use Consumer to only rebuild this small part of the UI
    return Consumer<OnboardingModel>(
      builder: (context, model, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            model.totalPages,
                (index) => AnimatedContainer(
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              duration: const Duration(milliseconds: 300),
              height: 10.0,
              width: model.currentPageIndex == index ? 28.0 : 10.0,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5.0),
              ),
            ),
          ),
        );
      },
    );
  }
}