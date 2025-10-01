import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';

class OtpInputField extends StatefulWidget {
  final Function(String) onCompleted;
  final VoidCallback? onWrongCode;
  final ValueNotifier<bool>? clearNotifier;

  const OtpInputField({
    super.key,
    required this.onCompleted,
    this.onWrongCode,
    this.clearNotifier,
  });

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    widget.clearNotifier?.addListener(_onClearRequested);
  }

  @override
  void dispose() {
    widget.clearNotifier?.removeListener(_onClearRequested);
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onClearRequested() {
    if (widget.clearNotifier?.value == true) {
      _clearAll();
      widget.clearNotifier?.value = false; // Reset the notifier
    }
  }

  void _clearAll() {
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
  }

  void _onChanged(int index, String value) {
    if (value.isEmpty) {
      return;
    }

    // Handle paste operation (multiple digits)
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
      for (int i = 0; i < digits.length && (index + i) < 6; i++) {
        _controllers[index + i].text = digits[i];
      }

      // Focus next empty field or last field
      final nextIndex = (index + digits.length).clamp(0, 5);
      if (nextIndex < 6) {
        _focusNodes[nextIndex].requestFocus();
      }

      // Check if OTP is complete
      final otp = _controllers.map((controller) => controller.text).join();
      if (otp.length == 6) {
        widget.onCompleted(otp);
      }
      return;
    }

    // Single digit input
    if (index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else {
      // Last field filled, unfocus and check completion
      _focusNodes[index].unfocus();
    }

    // Check if OTP is complete
    final otp = _controllers.map((controller) => controller.text).join();
    if (otp.length == 6) {
      widget.onCompleted(otp);
    }
  }

  void _onKeyDown(int index, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.backspace) {
        if (_controllers[index].text.isEmpty && index > 0) {
          // Move to previous field and clear it
          _focusNodes[index - 1].requestFocus();
          _controllers[index - 1].clear();
        }
      } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft &&
          index > 0) {
        _focusNodes[index - 1].requestFocus();
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight &&
          index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        // Submit OTP when Enter is pressed
        final otp = _controllers.map((controller) => controller.text).join();
        if (otp.length == 6) {
          widget.onCompleted(otp);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen width for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = kIsWeb && screenWidth > 600;

    // Calculate responsive dimensions
    final containerWidth = isWeb ? 480.0 : screenWidth * 0.9;
    final itemWidth = isWeb
        ? 64.0
        : (containerWidth - 70) / 6; // 50 = spacing between items
    final itemHeight = isWeb ? 64.0 : 56.0;
    final fontSize = isWeb ? 28.0 : 22.0;
    final borderRadius = isWeb ? 12.0 : 16.0;

    return Center(
      child: SizedBox(
        width: containerWidth,
        height: itemHeight + 8, // Add some padding
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return Container(
              width: itemWidth,
              height: itemHeight,
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(
                  color: _focusNodes[index].hasFocus
                      ? AppColors.accent
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: KeyboardListener(
                focusNode: FocusNode(),
                onKeyEvent: (event) => _onKeyDown(index, event),
                child: TextField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Mabry Pro',
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: isWeb ? 18 : 16,
                    ),
                    counterText: '', // Remove character counter
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(1),
                  ],
                  onChanged: (value) => _onChanged(index, value),
                  onTap: () {
                    // Select all text when tapping (for easier editing)
                    _controllers[index].selection = TextSelection(
                      baseOffset: 0,
                      extentOffset: _controllers[index].text.length,
                    );
                  },
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  void clearFields() {
    _clearAll();
    widget.onWrongCode?.call();
  }
}
