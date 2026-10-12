import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('destaque do menu acompanha a rota visível', (tester) async {
    final tracker = DesktopRouteTracker();
    final navKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(MaterialApp(
      navigatorKey: navKey,
      navigatorObservers: [tracker],
      initialRoute: '/home',
      routes: {
        '/home': (_) => const Text('home'),
        '/orders': (_) => const Text('orders'),
        '/sales': (_) => const Text('sales'),
        '/search_customer': (_) => const Text('customers'),
      },
    ));
    await tester.pump();

    expect(tracker.routeName, '/home');
    expect(tracker.section, 'home');

    navKey.currentState!.pushNamed('/orders');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tracker.routeName, '/orders');
    expect(tracker.section, 'orders');

    navKey.currentState!.pushNamedAndRemoveUntil('/sales', ModalRoute.withName('/home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tracker.routeName, '/sales');
    expect(tracker.section, 'sales');

    navKey.currentState!.popUntil((route) => route.settings.name == '/home' || route.isFirst);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tracker.routeName, '/home');
    expect(tracker.section, 'home');
  });

  testWidgets('o menu lateral troca o destaque quando a seção muda', (tester) async {
    final tracker = DesktopRouteTracker();
    final navKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(MaterialApp(
      home: DesktopSidebar(
        tracker: tracker,
        navigatorKey: navKey,
      ),
    ));

    FontWeight? weightOf(String label) {
      return tester.widget<Text>(find.text(label)).style?.fontWeight;
    }

    expect(weightOf('Início'), FontWeight.w400);
    expect(weightOf('Pedidos'), FontWeight.w400);

    tracker.preview('/orders');
    await tester.pump();

    expect(weightOf('Início'), FontWeight.w400);
    expect(weightOf('Pedidos'), FontWeight.w600);

    tracker.preview('/sales');
    await tester.pump();

    expect(weightOf('Pedidos'), FontWeight.w400);
    expect(weightOf('Vendas'), FontWeight.w600);

    tracker.preview('/home');
    await tester.pump();

    expect(weightOf('Início'), FontWeight.w600);
    expect(weightOf('Vendas'), FontWeight.w400);
  });

  testWidgets('no computador a página fica em painel e o adicionar não cobre a barra', (tester) async {
    DesktopMetrics.active = true;
    addTearDown(() => DesktopMetrics.active = false);

    await tester.pumpWidget(MaterialApp(
      home: AppScaffold(
        appBar: AppBar(title: const Text('Clientes')),
        floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
        floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
        body: const Text('lista de clientes'),
      ),
    ));

    expect(find.text('Clientes'), findsOneWidget);
    expect(find.text('lista de clientes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('o painel não corta o rótulo do primeiro campo', (tester) async {
    DesktopMetrics.active = true;
    addTearDown(() => DesktopMetrics.active = false);

    final name = TextEditingController(text: 'WENDER');
    addTearDown(name.dispose);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.stroke),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
      home: AppScaffold(
        appBar: AppBar(title: const Text('Metas')),
        body: Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
          child: TextField(
            controller: name,
            enabled: false,
            decoration: const InputDecoration(
              labelText: 'Representante',
              floatingLabelBehavior: FloatingLabelBehavior.always,
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final label = tester.getRect(find.text('Representante'));
    final value = tester.getRect(find.text('WENDER'));
    final card = tester.getRect(
      find.byWidgetPredicate((widget) => widget is Material && widget.clipBehavior == Clip.antiAlias),
    );

    expect(label.top, greaterThanOrEqualTo(card.top + 8));
    expect(value.top, greaterThanOrEqualTo(card.top));
    expect(tester.takeException(), isNull);
  });
}
