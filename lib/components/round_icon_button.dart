import 'package:flutter/material.dart';

import '../constants.dart';

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: kRoundButtonColour,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        fixedSize: const Size(56, 56),
        elevation: 6,
      ),
    );
  }
}
