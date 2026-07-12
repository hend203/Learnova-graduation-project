import 'package:flutter/material.dart';

class HelpDeskScreen
    extends StatelessWidget {
  const HelpDeskScreen({
    super.key,
  });

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Help Desk'),
      ),
      body: const Padding(
        padding:
            EdgeInsets.all(20),
        child: Column(
          children: [
            ListTile(
              leading:
                  Icon(Icons.email),
              title: Text(
                'support@learnova.com',
              ),
            ),
            ListTile(
              leading:
                  Icon(Icons.phone),
              title: Text(
                '+20 100 000 0000',
              ),
            ),
          ],
        ),
      ),
    );
  }
}