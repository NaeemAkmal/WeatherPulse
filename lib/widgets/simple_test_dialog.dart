import 'package:flutter/material.dart';
import '../models/city.dart';

class SimpleTestDialog extends StatefulWidget {
  const SimpleTestDialog({super.key});

  @override
  State<SimpleTestDialog> createState() => _SimpleTestDialogState();
}

class _SimpleTestDialogState extends State<SimpleTestDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    print('🟢 SimpleTestDialog build() called');
    
    return AlertDialog(
      title: Text('Test Dialog'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Type "multan" here...',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              print('🟢 Text changed: $value');
            },
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              print('🟢 Button pressed with text: ${_controller.text}');
              
              // Return a dummy city if multan is typed
              if (_controller.text.toLowerCase().contains('multan')) {
                City city = City(
                  name: 'Multan',
                  country: 'Pakistan',
                  lat: 30.1974,
                  lon: 71.4697,
                );
                Navigator.pop(context, city);
              }
            },
            child: Text('Test Return City'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
      ],
    );
  }
}
