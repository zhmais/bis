import 'package:flutter/material.dart';

/// Rola até o widget e opcionalmente solicita foco.
Future<void> ensureFieldVisible(
  BuildContext fieldContext, {
  FocusNode? focusNode,
  double alignment = 0.12,
  Duration duration = const Duration(milliseconds: 350),
}) async {
  await Scrollable.ensureVisible(
    fieldContext,
    duration: duration,
    curve: Curves.easeOutCubic,
    alignment: alignment,
  );

  if (focusNode != null && focusNode.canRequestFocus) {
    focusNode.requestFocus();
  }
}

Future<void> ensureKeyVisible(
  GlobalKey key, {
  FocusNode? focusNode,
  double alignment = 0.12,
}) async {
  final context = key.currentContext;
  if (context == null) return;
  await ensureFieldVisible(context, focusNode: focusNode, alignment: alignment);
}

/// Valida o [Form] e, se falhar, rola até o primeiro [FormField] com erro.
///
/// Resolve o caso em que o highlight vermelho fica fora da viewport
/// (telas baixas, preview interno, etc.).
Future<bool> validateFormAndReveal(
  GlobalKey<FormState> formKey, {
  List<FormScrollTarget> preferred = const [],
}) async {
  final formState = formKey.currentState;
  if (formState == null) return false;

  final ok = formState.validate();
  if (ok) return true;

  // Preferência explícita (ex.: observação do pedido).
  for (final target in preferred) {
    if (!target.hasError()) continue;
    await ensureKeyVisible(target.key, focusNode: target.focusNode);
    return false;
  }

  // Varre a árvore do Form e acha o primeiro FormField com erro.
  final errorContext = _findFirstErrorContext(formKey.currentContext);
  if (errorContext != null) {
    await ensureFieldVisible(errorContext);
  }
  return false;
}

BuildContext? _findFirstErrorContext(BuildContext? formContext) {
  if (formContext == null) return null;

  BuildContext? found;
  void visitor(Element element) {
    if (found != null) return;
    if (element is StatefulElement) {
      final state = element.state;
      if (state is FormFieldState && state.hasError) {
        found = element;
        return;
      }
    }
    element.visitChildren(visitor);
  }

  formContext.visitChildElements(visitor);
  return found;
}

class FormScrollTarget {
  final GlobalKey key;
  final FocusNode? focusNode;
  final bool Function() hasError;

  const FormScrollTarget({
    required this.key,
    required this.hasError,
    this.focusNode,
  });
}
