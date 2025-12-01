import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ColorPickerDialog extends StatelessWidget {
  const ColorPickerDialog({super.key});

  static const List<Map<String, dynamic>> colors = [
    {'name': 'Yellow', 'hex': '#FFFF00', 'color': Colors.yellow},
    {'name': 'Green', 'hex': '#00FF00', 'color': Colors.green},
    {'name': 'Blue', 'hex': '#0000FF', 'color': Colors.blue},
    {'name': 'Red', 'hex': '#FF0000', 'color': Colors.red},
    {'name': 'Purple', 'hex': '#800080', 'color': Colors.purple},
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Select Color',
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: colors.map((colorData) {
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: colorData['color'] as Color,
              ),
              title: Text(
                colorData['name'] as String,
                style: GoogleFonts.inter(),
              ),
              onTap: () {
                Navigator.pop(context, {
                  'color': colorData['name'],
                  'hex': colorData['hex'],
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
