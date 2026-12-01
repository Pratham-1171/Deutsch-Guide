import 'package:material_ui/material_ui.dart';

/// Feature-flagged landing screen for the future A2 curriculum.
class A2LessonsScreen extends StatelessWidget {
  const A2LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('German A2')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.school_outlined, size: 48),
              const SizedBox(height: 16),
              Text(
                'A2 lessons are being prepared',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Reviewed lessons, examples and exercises will appear here. '
                'Your existing A1 course remains unchanged.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
