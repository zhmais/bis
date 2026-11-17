import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Layout de computador da versão web. No Android e no navegador estreito
/// o aplicativo continua com o fluxo original.
class DesktopMetrics {
  /// Janela mínima para sidebar + painel. Abaixo disso usa o layout compacto
  /// (ex.: painel interno do Cursor / janela estreita).
  static const double breakpoint = 1024;

  /// Largura útil mínima para listas/tabelas em colunas.
  static const double wideListMinWidth = 720;

  /// Largura útil mínima para dois campos lado a lado.
  static const double fieldPairMinWidth = 520;

  static const double sidebarWidth = 248;
  static const Color canvas = Color(0xFFF3F6F5);
  static const Color cardBorder = Color(0xFF8FBFB0);

  /// Folga vertical entre campos outlined com rótulo flutuante.
  /// O label fica sobre a borda superior e invade o espaço do campo acima
  /// se os widgets forem empilhados sem margem.
  static const double floatingLabelGap = 20;

  /// Definido pelo [DesktopShell] antes de montar as páginas.
  static bool active = false;

  /// Largura da janela (viewport).
  static double windowWidth(BuildContext context) => MediaQuery.sizeOf(context).width;

  /// Área útil estimada do conteúdo (desconta a sidebar quando o shell está ativo).
  static double contentWidth(BuildContext context, {double? availableWidth}) {
    if (availableWidth != null && availableWidth.isFinite && availableWidth > 0) {
      return availableWidth;
    }
    final full = windowWidth(context);
    return active ? (full - sidebarWidth).clamp(0.0, full) : full;
  }

  /// Listas/tabelas em múltiplas colunas — só quando cabe de verdade.
  static bool useWideLists(BuildContext context, {double? availableWidth}) {
    if (!kIsWeb || !active) return false;
    return contentWidth(context, availableWidth: availableWidth) >= wideListMinWidth;
  }

  /// Dois campos na horizontal — só com largura suficiente.
  static bool useFieldPair(BuildContext context, {double? availableWidth}) {
    return contentWidth(context, availableWidth: availableWidth) >= fieldPairMinWidth;
  }
}

bool isDesktopWeb(BuildContext context) {
  final wide = kIsWeb && DesktopMetrics.windowWidth(context) >= DesktopMetrics.breakpoint;
  DesktopMetrics.active = wide;
  return wide;
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class DesktopRouteTracker extends NavigatorObserver with ChangeNotifier {
  String? routeName;
  String? section;
  Route<dynamic>? _top;
  bool _notifyScheduled = false;

  void _apply(Route<dynamic>? route) {
    _top = route;
    routeName = route?.settings.name;
    if (routeName == '/login' || routeName == '/splash') {
      section = null;
    } else {
      final next = _sectionFor(routeName);
      if (next != null) section = next;
    }
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      notifyListeners();
    });
  }

  void _applyIfTop(Route<dynamic> route, Route<dynamic>? next) {
    if (identical(route, _top)) _apply(next);
  }

  String? _sectionFor(String? name) {
    switch (name) {
      case '/home':
        return 'home';
      case '/search_customer':
      case '/customer_register':
        return 'customers';
      case '/orders':
      case '/order':
      case '/order_item':
      case '/finish_order':
        return 'orders';
      case '/sales':
      case '/sales_items':
        return 'sales';
      case '/financials':
        return 'financials';
      case '/goals':
        return 'goals';
      case '/analitics':
        return 'analitics';
      default:
        return null;
    }
  }

  /// Atualiza o destaque na hora do clique, antes da animação da rota.
  void preview(String? name) {
    final next = _sectionFor(name);
    if (next == null || next == section) return;
    section = next;
    notifyListeners();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _apply(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _applyIfTop(route, previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == null || identical(oldRoute, _top)) _apply(newRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _applyIfTop(route, previousRoute);

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) => _apply(topRoute);
}

bool _immersiveRoute(String? name) {
  return name == '/splash' ||
      name == '/login' ||
      name == '/settings' ||
      name == '/take_photo' ||
      name == '/photo_preview' ||
      name == '/product_photo';
}

class DesktopShell extends StatelessWidget {
  final Widget child;
  final DesktopRouteTracker tracker;
  final GlobalKey<NavigatorState> navigatorKey;

  const DesktopShell({
    Key? key,
    required this.child,
    required this.tracker,
    required this.navigatorKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final wide = isDesktopWeb(context);
    return AnimatedBuilder(
      animation: Listenable.merge([tracker, Settings.instance.updates]),
      builder: (context, navigator) {
        final showFrame = wide && tracker.section != null && !_immersiveRoute(tracker.routeName);
        DesktopMetrics.active = wide;
        final page = navigator ?? const SizedBox.shrink();
        if (!showFrame) return page;
        // LayoutBuilder amarra o shell à altura/largura reais do viewport
        // (evita conteúdo “continuar” abaixo da área visível em painéis baixos).
        return LayoutBuilder(
          builder: (context, constraints) {
            return _ShellOverlay(
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: ColoredBox(
                  color: const Color(0xFFE4EEEA),
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DesktopSidebar(tracker: tracker, navigatorKey: navigatorKey),
                            Expanded(child: _DesktopContent(child: page)),
                          ],
                        ),
                      ),
                      _DesktopFooter(navigatorKey: navigatorKey),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      child: child,
    );
  }
}

/// O menu lateral fica fora do Navigator, então tooltips e menus
/// precisam de um Overlay próprio. Sem ele o Flutter desenha o aviso
/// amarelo de "No Overlay widget found".
class _ShellOverlay extends StatefulWidget {
  final Widget child;
  const _ShellOverlay({required this.child});

  @override
  State<_ShellOverlay> createState() => _ShellOverlayState();
}

class _ShellOverlayState extends State<_ShellOverlay> {
  late final OverlayEntry _entry = OverlayEntry(
    builder: (context) => widget.child,
  );

  @override
  void didUpdateWidget(covariant _ShellOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry.markNeedsBuild();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entry.markNeedsBuild();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(initialEntries: [_entry]);
  }
}

class _DesktopContent extends StatelessWidget {
  final Widget child;
  const _DesktopContent({required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: DesktopMetrics.canvas,
      // Impede overlays/sheets de desenhar além da área útil (acima do rodapé).
      child: ClipRect(child: child),
    );
  }
}

class _DesktopFooter extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  const _DesktopFooter({required this.navigatorKey});

  @override
  State<_DesktopFooter> createState() => _DesktopFooterState();
}

class _DesktopFooterState extends State<_DesktopFooter> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {
      // Sem a versão o rodapé continua só com o nome da ferramenta.
    }
  }

  @override
  Widget build(BuildContext context) {
    final version = _version;
    return Material(
      color: Colors.white,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: DesktopMetrics.cardBorder)),
        ),
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'ZH+ BIS',
                  style: GoogleFonts.lexendDeca(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.bottleGreen,
                  ),
                ),
                if (version != null) ...[
                  const SizedBox(width: 12),
                  Text(
                    'versão $version',
                    style: GoogleFonts.lexendDeca(fontSize: 12, color: AppColors.grey),
                  ),
                ],
                const Spacer(),
                TextButton.icon(
                  onPressed: () => widget.navigatorKey.currentState?.pushNamed('/info'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.bottleGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.info_outline_rounded, size: 16),
                  label: Text(
                    'Sobre',
                    style: GoogleFonts.lexendDeca(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DesktopSidebar extends StatelessWidget {
  final DesktopRouteTracker tracker;
  final GlobalKey<NavigatorState> navigatorKey;

  const DesktopSidebar({
    Key? key,
    required this.tracker,
    required this.navigatorKey,
  }) : super(key: key);

  bool _topHasArguments(NavigatorState nav) {
    Object? args;
    nav.popUntil((route) {
      args = route.settings.arguments;
      return true;
    });
    return args != null;
  }

  bool _topBlocksPop(NavigatorState nav) {
    ModalRoute<dynamic>? top;
    nav.popUntil((route) {
      if (route is ModalRoute<dynamic>) top = route;
      return true;
    });
    return top?.popDisposition == RoutePopDisposition.doNotPop;
  }

  void _open(String route, {Object? arguments}) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    if (tracker.routeName == route && arguments == null && !_topHasArguments(nav)) return;

    final blocked = _topBlocksPop(nav);

    if (route == '/home') {
      if (blocked) return;
      tracker.preview(route);
      nav.popUntil((current) => current.settings.name == '/home' || current.isFirst);
      if (tracker.routeName != '/home') {
        nav.pushReplacementNamed('/home');
      }
      return;
    }

    tracker.preview(route);

    if (blocked) {
      nav.pushNamed(route, arguments: arguments);
      return;
    }

    nav.pushNamedAndRemoveUntil(
      route,
      ModalRoute.withName('/home'),
      arguments: arguments,
    );
  }

  void _logout() {
    final context = navigatorKey.currentState?.overlay?.context;
    if (context == null) return;
    HomeController().logout(context);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([tracker, Settings.instance.updates]),
      builder: (context, _) => _buildMenu(context),
    );
  }

  Widget _buildMenu(BuildContext context) {
    final section = tracker.section;
    final name = Settings.instance.representativeName?.trim();

    return Material(
      color: AppColors.bottleGreen,
      child: SizedBox(
        width: DesktopMetrics.sidebarWidth,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Image.asset('assets/images/app_icon_splash.png', height: 42),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BIS',
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 6,
                          ),
                        ),
                        Text(
                          'SISTEMAS',
                          style: GoogleFonts.montserrat(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 9,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
              const SizedBox(height: 8),
              _NavButton(
                icon: Icons.home_rounded,
                label: 'Início',
                selected: section == 'home',
                onTap: () => _open('/home'),
              ),
              _NavButton(
                icon: Icons.people_alt_rounded,
                label: 'Clientes',
                selected: section == 'customers',
                onTap: () => _open(
                  '/search_customer',
                  arguments: CustomerSearchArguments(onSelectPushToRoute: '/customer_register'),
                ),
              ),
              _NavButton(
                icon: Icons.receipt_long_rounded,
                label: 'Pedidos',
                selected: section == 'orders',
                onTap: () => _open('/orders'),
              ),
              _NavButton(
                icon: Icons.shopping_bag_rounded,
                label: 'Vendas',
                selected: section == 'sales',
                onTap: () => _open('/sales'),
              ),
              _NavButton(
                icon: Icons.payments_rounded,
                label: 'Financeiro',
                selected: section == 'financials',
                onTap: () => _open('/financials'),
              ),
              _NavButton(
                icon: Icons.flag_rounded,
                label: 'Metas',
                selected: section == 'goals',
                onTap: () => _open('/goals'),
              ),
              _NavButton(
                icon: Icons.insights_rounded,
                label: 'Análise',
                selected: section == 'analitics',
                onTap: () => _open('/analitics'),
              ),
              const Spacer(),
              _ProfilePanel(
                name: name,
                onLogout: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: selected ? Colors.white.withValues(alpha: 0.16) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          hoverColor: Colors.white.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: GoogleFonts.lexendDeca(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  final String? name;
  final VoidCallback onLogout;

  const _ProfilePanel({
    required this.name,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final hasName = name != null && name!.isNotEmpty;
    final title = hasName ? name! : 'Representante';

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person_rounded, color: AppColors.bottleGreen, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.lexendDeca(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        if (hasName) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Representante',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.lexendDeca(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _ProfileAction(
                icon: Icons.logout_rounded,
                label: 'Sair',
                onTap: onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.white.withValues(alpha: 0.1),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.lexendDeca(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centraliza um formulário rolável no painel do computador.
class DesktopScrollForm extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const DesktopScrollForm({
    Key? key,
    required this.child,
    this.maxWidth = 760,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!DesktopMetrics.active) return child;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : maxWidth;
        return Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width < maxWidth ? width : maxWidth),
            child: child,
          ),
        );
      },
    );
  }
}

/// Dois campos lado a lado no computador; empilhados no celular / viewport estreito.
class DesktopFieldPair extends StatelessWidget {
  final Widget first;
  final Widget second;

  const DesktopFieldPair({
    Key? key,
    required this.first,
    required this.second,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = DesktopMetrics.useFieldPair(
          context,
          availableWidth: constraints.maxWidth,
        );
        final Widget content;
        if (!sideBySide) {
          content = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: DesktopMetrics.floatingLabelGap),
              second,
            ],
          );
        } else {
          content = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: 20),
              Expanded(child: second),
            ],
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: DesktopMetrics.floatingLabelGap),
          child: content,
        );
      },
    );
  }
}

/// Linha de lista no computador, com o mesmo realce ao passar o mouse.
class DesktopRowTile extends StatelessWidget {
  final VoidCallback? onTap;
  final List<Widget> children;
  final EdgeInsets padding;

  const DesktopRowTile({
    Key? key,
    required this.children,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: AppColors.middleBlueGreen.withValues(alpha: 0.28),
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class DesktopHeaderCell {
  final String label;
  final int? flex;
  final double? width;

  const DesktopHeaderCell(this.label, {this.flex, this.width});
}

/// Cabeçalho de tabela alinhado às colunas da lista.
class DesktopTableHeader extends StatelessWidget {
  final List<DesktopHeaderCell> cells;

  const DesktopTableHeader({Key? key, required this.cells}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!DesktopMetrics.useWideLists(context, availableWidth: constraints.maxWidth)) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppMaterialColors.paoloVeroneseGreen[50],
            border: Border(bottom: BorderSide(color: AppColors.stroke)),
          ),
          child: Row(
            children: [
              for (final cell in cells)
                if (cell.width != null)
                  SizedBox(
                    width: cell.width,
                    child: Text(cell.label, style: _headerStyle, overflow: TextOverflow.ellipsis),
                  )
                else
                  Expanded(
                    flex: cell.flex ?? 1,
                    child: Text(cell.label, style: _headerStyle, overflow: TextOverflow.ellipsis),
                  ),
            ],
          ),
        );
      },
    );
  }
}

final _headerStyle = GoogleFonts.lexendDeca(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppColors.bottleGreen,
);
