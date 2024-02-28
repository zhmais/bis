//import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

typedef List<T> FavoriteItems<T>(List<T> items);

class DropdownSearchWidget<T> extends StatelessWidget {
  final List<T>? items;
  final T? selectedItem;
  final String? label;
  final String? title;
  final String? popupTitle;
  final String? hint;
  final Mode? mode;
  final DropdownSearchItemAsString<T>? itemAsString;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final bool? enabled;

  const DropdownSearchWidget(
      {Key? key,
      required this.items,
      required this.selectedItem,
      this.label,
      this.title,
      this.popupTitle,
      this.hint,
      this.mode,
      required this.itemAsString,
      required this.onChanged,
      this.validator,
      this.enabled})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownSearch<T>(
            //label: label,
            enabled: enabled ?? true,
            //mode: mode ?? Mode.MENU,
            items: items!,
            selectedItem: selectedItem,
            itemAsString: itemAsString,
            //hint: hint,
            onChanged: onChanged,
            validator: validator,
            //showSelectedItem: true,
            //showSearchBox: true,
            compareFn: (item, selectedItem) => item == selectedItem,
            /*dropdownSearchDecoration: InputDecoration(
              border: UnderlineInputBorder(),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: TextStyles.input,
            ),
            */
            // popupTitle: Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            //   child: Text(
            //     popupTitle,
            //     style: TextStyles.dialogTitle,
            //   ),
            // ),
            /*emptyBuilder: (_, __) => Center(
              child: Material(child: Text('Nenhum resultado para a busca')),
            ),*/
          ),
        ],
      ),
    );
  }
}
