import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:flutter/material.dart';

/// Scaffold comum do aplicativo. No computador a página fica em um painel
/// branco sobre o fundo do menu, e o botão de adicionar sai de cima da barra.
class AppScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final Widget? bottomSheet;

  const AppScaffold({
    Key? key,
    this.appBar,
    this.body,
    this.backgroundColor,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.bottomSheet,
  }) : super(key: key);

  bool get _topAction =>
      floatingActionButton != null && floatingActionButtonLocation == FloatingActionButtonLocation.endTop;

  @override
  Widget build(BuildContext context) {
    final desktop = DesktopMetrics.active;
    final page = body ?? const SizedBox.shrink();

    Widget content = page;
    if (desktop) {
      if (_topAction) {
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: floatingActionButton,
              ),
            ),
            Expanded(child: page),
          ],
        );
      }
      content = Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SizedBox.expand(
          child: Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: DesktopMetrics.cardBorder, width: 1.4),
            ),
            // O rótulo flutuante do campo desenha acima da borda.
            // Sem esta folga o painel corta o topo em todas as telas.
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: content,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: desktop ? DesktopMetrics.canvas : backgroundColor,
      appBar: appBar,
      body: content,
      floatingActionButton: desktop && _topAction ? null : floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
      bottomSheet: bottomSheet,
    );
  }
}
