import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/modules/home/home_header.dart';
import 'package:bis/modules/order_search/order_search_arguments.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/dashboard_item/dashboard_item.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = HomeController();
  int _headerTick = 0;
  String? _representativeName;
  Future<double>? _todaySalesValue;
  Future<int>? _todayOrders;

  void _refreshHeader() {
    if (mounted) setState(() => _headerTick++);
  }

  void _reloadToday() {
    _todaySalesValue = OrderRepository.instance.todaySalesValue();
    _todayOrders = OrderRepository.instance.todaySales();
  }

  Future<void> _openDetail(String route, {Object? arguments}) async {
    await Navigator.pushNamed(context, route, arguments: arguments);
    if (!mounted) return;
    setState(_reloadToday);
  }

  @override
  void initState() {
    super.initState();
    _representativeName = Settings.instance.representativeName?.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.prepare(context);
      _loadRepresentativeName();
    });
  }

  Future<void> _loadRepresentativeName() async {
    final name = (await Settings.instance.ensureRepresentativeName())?.trim();
    if (!mounted || name == _representativeName) return;
    setState(() => _representativeName = name);
  }

  @override
  Widget build(BuildContext context) {
    if (isDesktopWeb(context)) return _webHome(context);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeader(key: ValueKey(_headerTick), context: context),
          Expanded(child: _menu(context)),
        ],
      ),
    );
  }

  Widget _webHome(BuildContext context) {
    _todaySalesValue ??= OrderRepository.instance.todaySalesValue();
    _todayOrders ??= OrderRepository.instance.todaySales();
    final name = _representativeName;
    final greeting = (name == null || name.isEmpty) ? 'Olá' : 'Olá, $name';
    final today = DateFormat("d 'de' MMMM", 'pt-br').format(DateTime.now());

    return Scaffold(
      backgroundColor: DesktopMetrics.canvas,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Align(
          alignment: Alignment.topCenter,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                width: constraints.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _GreetingCard(greeting: greeting, today: today),
                    const SizedBox(height: 12),
                    _MetricCard(
                      label: 'Vendas de hoje',
                      future: _todaySalesValue!,
                      format: (value) => Utils.currencyFormatTwoDigit(value as double),
                      onTap: () => _openDetail('/sales'),
                    ),
                    const SizedBox(height: 12),
                    _MetricCard(
                      label: 'Pedidos hoje',
                      future: _todayOrders!,
                      format: (value) => (value as int).toString(),
                      onTap: () => _openDetail(
                        '/orders',
                        arguments: const OrderSearchArguments(todayOnly: true),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final entries = _entries(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = (constraints.maxWidth * 0.12).clamp(16.0, 70.0);
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 20.0),
          children: [
            for (final entry in entries)
              DashboardItem(
                imageAssetPath: entry.image,
                label: entry.label,
                onTap: entry.onTap,
              ),
          ],
        );
      },
    );
  }

  List<_HomeEntry> _entries(BuildContext context) {
    return <_HomeEntry>[
      _HomeEntry(AppImages.people, 'Clientes', () async {
        await Navigator.pushNamed(context, '/search_customer',
            arguments: CustomerSearchArguments(onSelectPushToRoute: '/customer_register'));
        if (mounted) _refreshHeader();
      }),
      _HomeEntry(AppImages.list, 'Pedidos', () async {
        await Navigator.pushNamed(context, '/orders');
        if (mounted) _refreshHeader();
      }),
      _HomeEntry(AppImages.shoppingBag, 'Vendas', () async {
        await Navigator.pushNamed(context, '/sales');
        if (mounted) _refreshHeader();
      }),
      _HomeEntry(AppImages.attachMoney, 'Financeiro', () async {
        await Navigator.pushNamed(context, '/financials');
        if (mounted) _refreshHeader();
      }),
      _HomeEntry(AppImages.trendingUp, 'Metas', () async {
        await Navigator.pushNamed(context, '/goals');
        if (mounted) _refreshHeader();
      }),
      _HomeEntry(AppImages.analytics, 'Análise', () async {
        await Navigator.pushNamed(context, '/analitics');
        if (mounted) _refreshHeader();
      }),
    ];
  }

  SnackBar get workingSnackbar => SnackBar(
        content: Text('Em desenvolvimento.'),
        action: SnackBarAction(
          label: 'Ok',
          onPressed: () {},
        ),
      );
}

class _HomeCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _HomeCard({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppColors.stroke),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        hoverColor: onTap == null ? Colors.transparent : AppColors.middleBlueGreen.withValues(alpha: 0.45),
        onTap: onTap,
        child: SizedBox(
          height: 112,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final String greeting;
  final String today;

  const _GreetingCard({required this.greeting, required this.today});

  @override
  Widget build(BuildContext context) {
    return _HomeCard(
      child: Row(
        children: [
          Icon(Icons.person_outline_rounded, size: 28, color: AppColors.paoloVeroneseGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lexendDeca(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heading,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  today,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lexendDeca(fontSize: 14, color: AppColors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final Future<Object?> future;
  final String Function(Object? value) format;
  final VoidCallback onTap;

  const _MetricCard({
    required this.label,
    required this.future,
    required this.format,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _HomeCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lexendDeca(fontSize: 14, color: AppColors.grey),
                ),
                const SizedBox(height: 6),
                FutureBuilder<Object?>(
                  future: future,
                  builder: (_, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    }
                    return Text(
                      format(snapshot.data),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.lexendDeca(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: AppColors.paoloVeroneseGreen,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.bottleGreen, size: 28),
        ],
      ),
    );
  }
}

class _HomeEntry {
  final String image;
  final String label;
  final Future<void> Function() onTap;

  const _HomeEntry(this.image, this.label, this.onTap);
}
