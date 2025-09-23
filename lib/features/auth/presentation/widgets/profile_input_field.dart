import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class ProfileInputField extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextEditingController? controller;

  const ProfileInputField({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.suffixIcon,
    this.keyboardType,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 394,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: readOnly ? onTap : null,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: readOnly
                          ? Container(
                              height: double.infinity,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                value?.isEmpty == true ? label : value ?? label,
                                style: AppTextStyles.bodyRegular.copyWith(
                                  color: value?.isEmpty == true
                                      ? const Color.fromARGB(99, 0, 0, 0)
                                      : AppColors.textPrimary,
                                ),
                              ),
                            )
                          : TextFormField(
                              controller: controller,
                              initialValue: controller == null ? value : null,
                              onChanged: onChanged,
                              readOnly: readOnly,
                              keyboardType: keyboardType,
                              style: AppTextStyles.bodyRegular.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: label,
                                hintStyle: AppTextStyles.bodyRegular.copyWith(
                                  color: const Color.fromARGB(99, 0, 0, 0),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                    ),
                    if (suffixIcon != null)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        height: 40,
                        width: 40,
                        alignment: Alignment.center,
                        child: suffixIcon,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
