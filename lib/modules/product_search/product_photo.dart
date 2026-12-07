import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/app_bottom_bar/app_bottom_bar.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProductPhotoPage extends StatelessWidget {
  final String link;

  const ProductPhotoPage({Key? key, required this.link}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final viewer = InteractiveViewer(
      minScale: 0.1,
      maxScale: 4.0,
      child: Image.network(
        BisHttp.resolveMediaUrl(link),
        errorBuilder: (context, exception, stackTrace) {
          return const Center(child: Text('Não foi possível carregar a imagem'));
        },
      ),
    );

    if (kIsWeb) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Foto do produto'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: viewer,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: viewer,
                  ),
                ),
              ),
              AppBottomBar(
                children: [
                  SetLabelButtons(
                    labelPrimary: '✅ OK',
                    onTapPrimary: () => Navigator.pop(context, false),
                    showSecondary: false,
                    enableSecondaryColor: false,
                    labelSecondary: '',
                    onTapSecondary: () => {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
