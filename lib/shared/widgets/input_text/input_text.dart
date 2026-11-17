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
  final void Function(String)? onChanged;
  final InkWell? suffixIcon;
  final bool? obscureText;
  final bool? enabled;
  final bool highlightError;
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
    this.onChanged,
    this.suffixIcon,
    this.obscureText,
    this.enabled,
    this.highlightError = false,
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
    void Function(String)? onChanged,
    InkWell? suffixIcon,
    bool? obscureText,
    bool? enabled,
    bool highlightError = false,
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
        onChanged: onChanged,
        suffixIcon: suffixIcon,
        obscureText: obscureText,
        enabled: enabled,
        highlightError: highlightError,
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
    void Function(String)? onChanged,
    InkWell? suffixIcon,
    bool? obscureText,
    bool? enabled,
    bool highlightError = false,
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
        onChanged: onChanged,
        suffixIcon: suffixIcon,
        obscureText: obscureText,
        enabled: enabled,
        highlightError: highlightError,
        titleStyle: TextStyles.inputTitleLarge,
      );

  @override
  Widget build(BuildContext context) {
    final errorColor = Colors.red.shade400;
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: errorColor, width: 1.6),
    );
    // Reserva sempre 1 linha para erro/ajuda — evita o campo “pular”
    // quando a mensagem aparece ou some durante a digitação.
    const reservedLineStyle = TextStyle(fontSize: 12, height: 1.25);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: highlightError ? titleStyle.copyWith(color: errorColor) : titleStyle,
          ),
          TextFormField(
            controller: controller,
            keyboardType: inputType,
            textInputAction: inputAction,
            validator: validator,
            onFieldSubmitted: onFieldSubmitted,
            onChanged: onChanged,
            obscureText: obscureText ?? false,
            style: TextStyles.input,
            enabled: enabled ?? true,
            maxLines: 1,
            inputFormatters: inputFormatters,
            autovalidateMode: highlightError ? AutovalidateMode.always : AutovalidateMode.disabled,
            decoration: InputDecoration(
              hintText: hintText,
              suffixIcon: suffixIcon,
              isDense: true,
              enabledBorder: highlightError ? errorBorder : null,
              focusedBorder: highlightError
                  ? errorBorder.copyWith(borderSide: BorderSide(color: errorColor, width: 2))
                  : null,
              errorBorder: errorBorder,
              focusedErrorBorder: errorBorder.copyWith(borderSide: BorderSide(color: errorColor, width: 2)),
              errorStyle: reservedLineStyle.copyWith(color: errorColor),
              errorMaxLines: 2,
              // Mantém a altura estável com ou sem erro.
              helperText: ' ',
              helperStyle: reservedLineStyle.copyWith(color: Colors.transparent),
              helperMaxLines: 2,
              fillColor: highlightError ? errorColor.withValues(alpha: 0.06) : null,
              filled: highlightError,
            ),
          ),
        ],
      ),
    );
  }
}

