import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:cpf_cnpj_validator/cnpj_validator.dart';
import 'package:flutter/material.dart';

class CompanyUnitListTile extends StatelessWidget {
  final CompanyUnit companyUnit;
  final VoidCallback? onTap;

  const CompanyUnitListTile({
    Key? key,
    required this.companyUnit,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${companyUnit.id} - ${companyUnit.socialName}',
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            Text(
              companyUnit.fantasyName,
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              CNPJValidator.format(companyUnit.document),
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              '${companyUnit.city ?? '-'} / ${companyUnit.uf ?? '-'}',
              style: TextStyles.listContent,
            ),
          ],
        ),
      ),
    );
  }
}
