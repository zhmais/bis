import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';

class CustomerListTile extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;

  const CustomerListTile({
    Key? key,
    required this.customer,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = DesktopMetrics.useWideLists(context, availableWidth: constraints.maxWidth);
        if (wide) return _wideTile();
        return _compactTile();
      },
    );
  }

  Widget _wideTile() {
      final alert = customer.quantTitlesDelay != null && customer.quantTitlesDelay! > 0
          ? 'Em atraso'
          : ((customer.quantTitlesDelay == 0 || customer.quantTitlesDelay == null) &&
                  customer.quantTitlesAlert != null &&
                  customer.quantTitlesAlert! > 0
              ? 'Em alerta'
              : null);
      final alertStyle = alert == 'Em atraso' ? TextStyles.listContentLargeDanger : TextStyles.listContentLargeWarning;
      return InkWell(
        onTap: onTap,
        hoverColor: AppColors.middleBlueGreen.withValues(alpha: 0.28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${customer.customerId ?? customer.id} - ${_customerTitle(customer)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.listTitle,
                    ),
                    if (_shouldShowSocialName(customer))
                      Text(
                        customer.socialName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.listContent,
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  _documentLabel(customer),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.listContent,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  '${customer.cityName} / ${customer.uf}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.listContent,
                ),
              ),
              SizedBox(
                width: 96,
                child: alert == null
                    ? const SizedBox.shrink()
                    : Text(alert, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: alertStyle),
              ),
            ],
          ),
        ),
      );
  }

  Widget _compactTile() {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${customer.customerId ?? customer.id} - ${_customerTitle(customer)}',
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            if (_shouldShowSocialName(customer))
              Text(
                customer.socialName,
                style: TextStyles.listContent,
              ),
            SizedBox(height: 2),
            Text(
              _documentLabel(customer),
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              '${customer.cityName} / ${customer.uf}',
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Visibility(
              visible: customer.quantTitlesDelay != null && customer.quantTitlesDelay! > 0,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Em atraso',
                  textAlign: TextAlign.end,
                  style: TextStyles.listContentLargeDanger,
                ),
              ),
            ),
            Visibility(
              visible: (customer.quantTitlesDelay == 0 || customer.quantTitlesDelay == null) && customer.quantTitlesAlert != null && customer.quantTitlesAlert! > 0,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Em alerta',
                  textAlign: TextAlign.end,
                  style: TextStyles.listContentLargeWarning,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _customerTitle(Customer customer) {
    final fantasy = customer.fantasyName.trim();
    final social = customer.socialName.trim();
    if (fantasy.isNotEmpty && fantasy.toUpperCase() != social.toUpperCase()) {
      return fantasy;
    }
    return social.isNotEmpty ? social : fantasy;
  }

  String _documentLabel(Customer customer) {
    final document = customer.document?.toString() ?? '';
    if (document.length == 14 && UtilBrasilFields.isCNPJValido(document)) {
      return UtilBrasilFields.obterCnpj(document);
    }
    if (document.length == 11 && UtilBrasilFields.isCPFValido(document)) {
      return UtilBrasilFields.obterCpf(document);
    }
    return document;
  }

  bool _shouldShowSocialName(Customer customer) {
    final fantasy = customer.fantasyName.trim();
    final social = customer.socialName.trim();
    if (social.isEmpty || fantasy.isEmpty) return false;
    return fantasy.toUpperCase() != social.toUpperCase();
  }
}
