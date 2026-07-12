import 'package:flutter/material.dart';

class AboutScreen
    extends StatelessWidget {
  const AboutScreen({
    super.key,
  });

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('About'),
      ),
      body: const Padding(
        padding:
            EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              FlutterLogo(
                size: 80,
              ),
              SizedBox(height: 20),
              Text(
                'Learnova',
              ),
              SizedBox(height: 8),
              Text(
                'Version 1.0.0',
              ),
            ],
          ),
        ),
      ),
    );
  }
}