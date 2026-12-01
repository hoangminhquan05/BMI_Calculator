import 'package:flutter/material.dart';

import '../constants.dart';

class BottomButton extends StatelessWidget {
  const BottomButton({
    super.key,
    required this.buttonTitle,
    required this.onTap,
  });

  final String buttonTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kBottomContainerColour,
      child: InkWell(
        onTap: onTap,
        child: SafeArea(
          top: false,
          child: Container(
            height: kBottomContainerHeight,
            alignment: Alignment.center,
            child: Text(buttonTitle, style: kLargeButtonTextStyle),
          ),
        ),
      ),
    );
  }
}
