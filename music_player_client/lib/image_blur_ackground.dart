import 'dart:ui';
import 'package:flutter/material.dart';

class ImageBlurBackground extends StatelessWidget {
  final Widget child;
  final String imageUrl; // Pode ser uma URL de rede ou asset

  const ImageBlurBackground({
    super.key,
    required this.child,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. A Imagem de Fundo
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              // image: NetworkImage(imageUrl,), // Use AssetImage(imageUrl) se for local
              image:
                  (imageUrl.contains("http://") ||
                      imageUrl.contains("https://"))
                  ? NetworkImage(imageUrl) as ImageProvider
                  : AssetImage(imageUrl),
              fit: BoxFit.fill,
            ),
          ),
        ),
        // 2. O Filtro de Desfoque e o Escurecimento
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 3,
              sigmaY: 3,
            ), // Intensidade do blur
            child: Container(
              color: Colors.black.withOpacity(
                0.0,
              ), // Escurece um pouco para dar contraste
            ),
          ),
        ),
        // 3. O Conteúdo (Sua Column)
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}
