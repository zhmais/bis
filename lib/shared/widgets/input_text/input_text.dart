import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InputText extends StatelessWidget {
  final String title;
  final String? hintText;
  final TextStyle titleStyle;
  final List<TextInputFormatter>? inputFormatters;
  final TextEditingController? controller;
  final TextInputType? inputType;
  final TextInputAction? inputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;
  final InkWell? suffixIcon;
  final bool? obscureText;
  final bool? enabled;
  const InputText({
    Key? key,
    required this.title,
    this.hintText,
    required this.titleStyle,
    this.inputFormatters,
    this.controller,
    this.inputType,
    this.inputAction,
    this.validator,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.obscureText,
    this.enabled,
  }) : super(key: key);

  factory InputText.normalTitle({
    required String title,
    String? hintText,
    TextEditingController? controller,
    TextInputType? inputType,
    TextInputAction? inputAction,
    final List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
    InkWell? suffixIcon,
    bool? obscureText,
    bool? enabled,
  }) =>
      InputText(
        title: title,
        hintText: hintText,
        controller: controller,
        inputType: inputType,
        inputAction: inputAction,
        inputFormatters: inputFormatters,
        validator: validator,
        onFieldSubmitted: onFieldSubmitted,
        suffixIcon: suffixIcon,
        obscureText: obscureText,
        enabled: enabled,
        titleStyle: TextStyles.inputTitle,
      );

  factory InputText.largeTitle({
    required String title,
    String? hintText,
    TextEditingController? controller,
    TextInputType? inputType,
    TextInputAction? inputAction,
    final List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
    InkWell? suffixIcon,
    bool? obscureText,
    bool? enabled,
  }) =>
      InputText(
        title: title,
        hintText: hintText,
        controller: controller,
        inputType: inputType,
        inputAction: inputAction,
        inputFormatters: inputFormatters,
        validator: validator,
        onFieldSubmitted: onFieldSubmitted,
        suffixIcon: suffixIcon,
        obscureText: obscureText,
        enabled: enabled,
        titleStyle: TextStyles.inputTitleLarge,
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: titleStyle,
          ),
          TextFormField(
            controller: controller,
            keyboardType: inputType,
            textInputAction: inputAction,
            validator: validator,
            onFieldSubmitted: onFieldSubmitted,
            obscureText: obscureText ?? false,
            style: TextStyles.input,
            enabled: enabled ?? true,
            maxLines: obscureText ?? false ? 1 : null,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: hintText,
              suffixIcon: suffixIcon,
            ),
          ),
        ],
      ),
    );
  }
}
