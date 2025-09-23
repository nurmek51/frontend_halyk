import 'package:flutter/material.dart';

class ResponsiveWrapper extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const ResponsiveWrapper({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 440) {
          // Mobile layout - full width with actual MediaQuery
          return child;
        } else {
          // Desktop/tablet layout - center content with mobile-like dimensions
          return Container(
            color: backgroundColor ?? const Color(0xFFF1F2F1),
            child: Center(
              child: Container(
                width: 394,
                decoration: const BoxDecoration(color: Colors.white),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    // Report a smaller logical size to the inner tree so it lays out
                    // like a mobile device. Also clear padding/viewInsets so safe
                    // area insets (notch/side paddings) from the outer context
                    // don't shift the fake-sized content to the left.
                    size: const Size(394, 844),
                    padding: EdgeInsets.zero,
                    viewPadding: EdgeInsets.zero,
                    viewInsets: EdgeInsets.zero,
                  ),
                  child: child,
                ),
              ),
            ),
          );
        }
      },
    );
  }
}
