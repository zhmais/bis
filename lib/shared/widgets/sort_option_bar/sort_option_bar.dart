import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Barra clicável de ordenação (sem caixa de seleção).
/// Abre um bottom sheet com as opções disponíveis.
class SortOptionBar<T> extends StatelessWidget {
  final String currentLabel;
  final List<T> options;
  final String Function(T option) labelOf;
  final bool Function(T option) isSelected;
  final ValueChanged<T> onSelected;

  const SortOptionBar({
    Key? key,
    required this.currentLabel,
    required this.options,
    required this.labelOf,
    required this.isSelected,
    required this.onSelected,
  }) : super(key: key);

  Future<void> _open(BuildContext context) async {
    final media = MediaQuery.of(context);
    // No shell desktop o sheet vive no Navigator (acima do rodapé).
    // Usa a altura útil, não a janela cheia — senão o conteúdo “vaza” para baixo.
    final footerReserve = DesktopMetrics.active ? 52.0 : 0.0;
    final usableHeight = media.size.height - media.padding.vertical - footerReserve;
    final maxHeight = (usableHeight * 0.7).clamp(160.0, 360.0);

    final selected = await showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: maxHeight,
        maxWidth: 560,
      ),
      builder: (context) {
        return SizedBox(
          height: maxHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Ordenar por', style: TextStyles.inputTitle),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final option in options)
                      ListTile(
                        leading: Icon(
                          isSelected(option) ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: isSelected(option) ? AppColors.paoloVeroneseGreen : AppColors.grey,
                        ),
                        title: Text(
                          labelOf(option),
                          style: TextStyles.listContent.copyWith(
                            fontWeight: isSelected(option) ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected(option) ? AppColors.paoloVeroneseGreen : AppColors.heading,
                          ),
                        ),
                        onTap: () => Navigator.pop(context, option),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) onSelected(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.sort, color: AppColors.paoloVeroneseGreen, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ordenar: $currentLabel',
                  style: TextStyles.listContent.copyWith(
                    color: AppColors.paoloVeroneseGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.paoloVeroneseGreen),
            ],
          ),
        ),
      ),
    );
  }
}

int compareText(String? a, String? b) =>
    (a ?? '').toLowerCase().compareTo((b ?? '').toLowerCase());

int compareNum(num? a, num? b) => (a ?? 0).compareTo(b ?? 0);

int compareDate(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return a.compareTo(b);
}
