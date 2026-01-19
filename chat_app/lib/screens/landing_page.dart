import 'package:flutter/material.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/book_background.png'),
            fit: BoxFit.cover, // Cover the entire screen
            colorFilter: ColorFilter.mode(
              Colors.black
                  .withOpacity(0.5), // Add a dark overlay for readability
              BlendMode.dstATop,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Welcome message at the top
            Padding(
              padding: const EdgeInsets.only(top: 100.0),
              child: Text(
                'Welcome to\nAndinet International\nSchool Communication App',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.2, // Line spacing for better readability
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            // Spacer to push buttons to the bottom
            const Spacer(),
            // Buttons at the bottom
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/auth',
                        arguments: {'isSignIn': true},
                      );
                    },
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/auth',
                        arguments: {'isSignIn': false},
                      );
                    },
                    child: const Text('Sign Up'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
