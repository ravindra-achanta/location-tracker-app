import 'package:flutter/material.dart';

// A custom button used for start/stop tracking actions.
// It includes an icon, label, and configurable background color.
class MyButton extends StatelessWidget {
  final String buttonText;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback? onButtonClicked;

  const MyButton({
    super.key,
    required this.buttonText,
    required this.backgroundColor,
    required this.icon,
    required this.onButtonClicked,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onButtonClicked,
        icon: Icon(icon),
        label: Text(
          buttonText,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          disabledForegroundColor: Colors.grey.shade600,
          elevation: 5,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }
}
