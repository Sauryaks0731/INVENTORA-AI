import 'package:flutter/material.dart';
import 'screens/greetings_screen.dart';
import 'screens/sign_in_screen.dart';

import 'client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const InventoraApp());
}

class InventoraApp extends StatelessWidget {
  const InventoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'INVENTORA AI',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080D18),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF55E6D0),
          secondary: Color(0xFF55E6D0),
        ),
        useMaterial3: true,
      ),
      home: const SignInScreen(
        child: GreetingsScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController problemController = TextEditingController();

  bool generated = false;
  String problem = '';
  String inventionName = '';
  String description = '';
  String working = '';
  List<String> components = [];
  List<String> steps = [];

  void generateInvention() {
    final input = problemController.text.trim();

    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe a problem first.')),
      );
      return;
    }

    final text = input.toLowerCase();

    setState(() {
      problem = input;
      generated = true;

      if (text.contains('water') || text.contains('rain')) {
        inventionName = 'AquaGuard';
        description =
            'A smart water-saving concept designed to reduce unnecessary water wastage.';
        working =
            'The concept uses sensors to monitor water flow and identify possible wastage. It can alert users when water is being used unnecessarily.';
        components = [
          'Water flow sensor',
          'Microcontroller',
          'Alert indicator',
          'Power supply',
          'Connecting wires',
        ];
      } else if (text.contains('light') || text.contains('electricity')) {
        inventionName = 'EcoGlow';
        description =
            'An intelligent lighting concept that helps reduce electricity consumption.';
        working =
            'The concept detects room occupancy and available daylight to suggest when lighting can be switched off or reduced.';
        components = [
          'Light sensor',
          'Motion sensor',
          'Microcontroller',
          'LED light',
          'Power supply',
        ];
      } else if (text.contains('plant') || text.contains('garden')) {
        inventionName = 'PlantPal';
        description =
            'A smart plant-care assistant designed to help people look after their plants.';
        working =
            'A soil moisture sensor checks the moisture level and provides an alert when the plant may need watering.';
        components = [
          'Soil moisture sensor',
          'Microcontroller',
          'Water level indicator',
          'Small display',
          'Power supply',
        ];
      } else {
        inventionName = 'SmartSolve';
        description =
            'A creative everyday problem-solving concept designed around your submitted challenge.';
        working =
            'The concept identifies the main difficulty, uses simple sensors or user inputs where appropriate, and provides a practical way to make the task easier.';
        components = [
          'Input sensor or user interface',
          'Microcontroller',
          'Output indicator',
          'Power supply',
          'Connecting materials',
        ];
      }

      steps = [
        'Define the problem and identify the main requirement.',
        'Collect the listed components.',
        'Create a basic working model.',
        'Test the prototype in a real-life situation.',
        'Improve the design based on the test results.',
      ];
    });
  }

  @override
  void dispose() {
    problemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF080D18), Color(0xFF101C30)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFF55E6D0),
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'INVENTORA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const Text(
                          ' AI',
                          style: TextStyle(
                            color: Color(0xFF55E6D0),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'BETA',
                          style: TextStyle(
                            color: Color(0xFF55E6D0),
                            letterSpacing: 2,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 65),
                    const Text(
                      'HAVE A PROBLEM?',
                      style: TextStyle(
                        color: Color(0xFF55E6D0),
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Imagine it.\nInvent it.',
                      style: TextStyle(
                        fontSize: 48,
                        height: 1.12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Turn everyday problems into creative invention concepts.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.65),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 35),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: const Color(0xFF172337),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF30445D),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DESCRIBE YOUR PROBLEM',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 15),
                          TextField(
                            controller: problemController,
                            maxLines: 4,
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              hintText:
                                  'Example: Plants often dry out when I forget to water them...',
                              hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF0D1727),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: generateInvention,
                              icon: const Icon(Icons.auto_awesome),
                              label: const Text(
                                'GENERATE INVENTION',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF55E6D0),
                                foregroundColor: const Color(0xFF08131D),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),
                    if (generated) ...[
                      const Text(
                        'YOUR INVENTION CONCEPT',
                        style: TextStyle(
                          color: Color(0xFF55E6D0),
                          fontSize: 12,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _resultCard(
                        icon: Icons.lightbulb_outline,
                        title: inventionName,
                        content: description,
                      ),
                      _resultCard(
                        icon: Icons.settings_suggest,
                        title: 'How it works',
                        content: working,
                      ),
                      _resultCard(
                        icon: Icons.extension,
                        title: 'Required components',
                        content: components.join('\n• '),
                      ),
                      _resultCard(
                        icon: Icons.rocket_launch,
                        title: 'Prototype plan',
                        content: steps
                            .asMap()
                            .entries
                            .map((e) => '${e.key + 1}. ${e.value}')
                            .join('\n\n'),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Concept generated from: "$problem"',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 45),
                    Center(
                      child: Text(
                        'PROBLEM  →  IMAGINATION  →  INVENTION',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 11,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF172337),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF30445D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF55E6D0)),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
