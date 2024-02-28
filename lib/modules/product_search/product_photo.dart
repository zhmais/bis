import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../shared/themes/app_colors.dart';
import '../../shared/widgets/set_buttons/set_label_buttons.dart';

class ProductPhotoPage extends StatelessWidget {
  final String link;

  const ProductPhotoPage({Key? key, required this.link}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Column(
            children: [
              Expanded(
                flex: 9,
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: InteractiveViewer(
                      minScale: 0.1,
                      maxScale: 4.0,
                      child: Image.network(link, errorBuilder: (context, exception, stackTrace) {
                        return Center(child: Text('Erro ao carregar imagem'));
                      },),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: SetLabelButtons(
                  labelPrimary: '✅ OK',
                  onTapPrimary: () => Navigator.pop(context, false),
                  showSecondary: false,
                  enableSecondaryColor: false,
                  labelSecondary: '',
                  onTapSecondary: () => {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
