import 'package:flutter/material.dart';

import 'menu_screen.dart';

///landing screen for logo and welcome message
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hakka Pavillion')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/hakka-pavillion-logo.png', height: 180),
            const SizedBox(height: 24),
            Text(
              'Welcome to Hakka Pavillion',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Plan your Hakka feast within budget'),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MenuScreen()),
              ),
              icon: const Icon(Icons.restaurant_menu),
              label: const Text('View Menu'),
            ),
          ],
        ),
      ),
    );
  }
}
