import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/customer_search/customer_search_controller.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:bis/shared/widgets/customer_list_tile/customer_list_tile.dart';
import 'package:bis/shared/widgets/sort_option_bar/sort_option_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomerSearchPage extends StatefulWidget {
  final CustomerSearchArguments? arguments;
  const CustomerSearchPage({Key? key, this.arguments}) : super(key: key);

  @override
  _CustomerSearchPageState createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends State<CustomerSearchPage> {
  final controller = CustomerSearchController();

  @override
  void initState() {
    controller.query();
    super.initState();
  }

  @override
  void dispose() {
    controller.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBarWidget(title: 'Clientes'),
      // appBar: AppBar(title: Text('Clientes')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              DesktopMetrics.active ? 20 : 16,
              DesktopMetrics.active ? 8 : 16,
              DesktopMetrics.active ? 20 : 16,
              12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller.queryController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Id, razão social ou nome fantasia',
                    suffixIcon: IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () => controller.clearSearch(),
                      icon: AppIcons.clearSearch,
                    ),
                  ),
                  onSubmitted: (value) => controller.query(query: value),
                ),
                // Folga para o rótulo flutuante de Estado/Cidade não invadir o campo acima.
                const SizedBox(height: DesktopMetrics.floatingLabelGap),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _FilterPickerField(
                        label: 'Estado',
                        controller: controller.estateController,
                        onPick: () async {
                          await controller.searchEstate(context);
                          setState(() {});
                        },
                        onClear: () => controller.clearEstate(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _FilterPickerField(
                        label: 'Cidade',
                        controller: controller.cityController,
                        onPick: () async {
                          await controller.searchCity(context);
                          setState(() {});
                        },
                        onClear: () => controller.clearCity(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: SortOptionBar<CustomerSortOption>(
              currentLabel: controller.sortOption.label,
              options: CustomerSortOption.values,
              labelOf: (option) => option.label,
              isSelected: (option) => option == controller.sortOption,
              onSelected: (option) {
                controller.setSortOption(option);
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Customer>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? Column(
                          children: [
                            const DesktopTableHeader(cells: [
                              DesktopHeaderCell('Cliente', flex: 4),
                              DesktopHeaderCell('Documento', flex: 2),
                              DesktopHeaderCell('Cidade', flex: 2),
                              DesktopHeaderCell('Situação', width: 110),
                            ]),
                            Expanded(
                              child: ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => Divider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index] as Customer;
                            return CustomerListTile(
                              customer: e,
                              onTap: () async => controller.select(
                                context,
                                e,
                                route: widget.arguments?.onSelectPushToRoute,
                                companyUnit: widget.arguments?.companyUnit,
                                items: widget.arguments?.items,
                              ),
                            );
                          },
                        ),
                            ),
                          ],
                        )
                      : Center(child: Text('Nenhum cliente encontrado para a busca', style: TextStyles.emptyListText));
                } else {
                  return Center(child: isIOS ? CupertinoActivityIndicator(radius: 22) : CircularProgressIndicator());
                }
              },
            ),
          )
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: Visibility(
        visible: widget.arguments?.showAddButton ?? true,
        child: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: FloatingActionButton(
            mini: true,
            backgroundColor: AppColors.middleBlueGreen,
            foregroundColor: AppColors.caribbeanGreen,
            child: Icon(Icons.add_rounded),
            onPressed: () async {
              await Navigator.pushNamed(context, '/customer_register');
              setState(() {});
            },
          ),
        ),
      ),
    );
  }
}

/// Campo de filtro selecionável (Estado/Cidade), sem Stack sobre o TextField.
class _FilterPickerField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Future<void> Function() onPick;
  final VoidCallback onClear;

  const _FilterPickerField({
    required this.label,
    required this.controller,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      enableInteractiveSelection: false,
      onTap: onPick,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        suffixIcon: IconButton(
          tooltip: 'Limpar $label',
          onPressed: onClear,
          icon: AppIcons.clearSearch,
        ),
      ),
    );
  }
}
