import 'package:flutter/material.dart';

const motionCurve = Curves.easeOutCubic;

/// The time of an animation, or zero if the user asked the system for less motion.
Duration motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: milliseconds);

/// True on phones and tablets, where a keyboard can cover the lower half of the screen.
/// The size counts too, because a browser does not always name the right system.
bool hasScreenKeyboard(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide < 600 ||
    switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
