import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

typedef List<T> FavoriteItems<T>(List<T> items);

class DropdownSearchWidget<T> extends StatelessWidget {
  final List<T>? items;
  final T? selectedItem;
  final String title;
  final String popupTitle;
  final String hint;
  final DropdownSearchItemAsString<T>? itemAsString;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final bool? enabled;

  const DropdownSearchWidget(
      {Key? key,
      required this.items,
      required this.selectedItem,
      required this.title,
      required this.popupTitle,
      required this.hint,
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
          // Text(
          //   title,
          //   style: TextStyles.inputTitle,
          // ),
          DropdownSearch<T>(
            enabled: enabled ?? true,
            mode: Mode.DIALOG,
            items: items,
            selectedItem: selectedItem,
            itemAsString: itemAsString,
            hint: hint,
            onChanged: onChanged,
            validator: validator,
            showSelectedItem: true,
            showSearchBox: true,
            compareFn: (item, selectedItem) => item == selectedItem,
            dropdownSearchDecoration: InputDecoration(
              border: UnderlineInputBorder(),
            ),
            popupTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              child: Text(
                popupTitle,
                style: TextStyles.dialogTitle,
              ),
            ),
            emptyBuilder: (_, __) => Center(
              child: Text('Nenhum resultado para a busca'),
            ),
          ),
        ],
      ),
    );
  }
}
