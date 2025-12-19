import 'package:flutter/material.dart';

// This is a new, simplified version of the splash screen.
// Its only job is to show a loading indicator while Firebase checks the user's login status.
class SplashScreen extends StatelessWidget {
  // It no longer requires any parameters like 'onGetStarted'.
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We get the colors from the app's theme to ensure they match.
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Shows a spinning circle.
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
            const SizedBox(height: 24),
            // Shows a simple loading message.
            Text(
              'Loading...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: primaryColor.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
