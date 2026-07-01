import 'package:flutter/material.dart';

import 'coquette_widgets.dart';

class ProductImage extends StatelessWidget {
  final String productId;
  final String productName;
  final String? imageAsset;
  final String? imageUrl;
  final double iconSize;

  const ProductImage({
    super.key,
    required this.productId,
    required this.productName,
    this.imageAsset,
    this.imageUrl,
    this.iconSize = 58,
  });

  @override
  Widget build(BuildContext context) {
    final visual = _ProductVisual.from(productId, productName);
    final asset = imageAsset?.trim();
    final url = imageUrl?.trim();

    if (asset != null && asset.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _IconProductImage(visual: visual, iconSize: iconSize);
          },
        ),
      );
    }

    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }

            return _IconProductImage(visual: visual, iconSize: iconSize);
          },
          errorBuilder: (context, error, stackTrace) {
            return _IconProductImage(visual: visual, iconSize: iconSize);
          },
        ),
      );
    }

    return _IconProductImage(visual: visual, iconSize: iconSize);
  }
}

class _IconProductImage extends StatelessWidget {
  final _ProductVisual visual;
  final double iconSize;

  const _IconProductImage({required this.visual, required this.iconSize});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [visual.background, Colors.white],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 8,
            right: 9,
            child: Icon(
              Icons.favorite,
              size: iconSize * 0.22,
              color: visual.accent.withValues(alpha: 0.28),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 9,
            child: Icon(
              Icons.auto_awesome,
              size: iconSize * 0.22,
              color: visual.accent.withValues(alpha: 0.24),
            ),
          ),
          Container(
            height: iconSize * 1.42,
            width: iconSize * 1.42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              shape: BoxShape.circle,
              border: Border.all(color: visual.accent.withValues(alpha: 0.18)),
            ),
          ),
          Icon(visual.icon, size: iconSize, color: visual.accent),
        ],
      ),
    );
  }
}

class _ProductVisual {
  final IconData icon;
  final Color background;
  final Color accent;

  const _ProductVisual({
    required this.icon,
    required this.background,
    required this.accent,
  });

  static _ProductVisual from(String id, String name) {
    final text = '${id.toLowerCase()} ${name.toLowerCase()}';

    if (text.contains('tv')) {
      return const _ProductVisual(
        icon: Icons.tv_outlined,
        background: Color(0xFFE5EEFF),
        accent: Color(0xFF4A72D8),
      );
    }
    if (text.contains('fone')) {
      return const _ProductVisual(
        icon: Icons.headphones_outlined,
        background: Color(0xFFE9E7FF),
        accent: Color(0xFF6D62C9),
      );
    }
    if (text.contains('caixa') || text.contains('som')) {
      return const _ProductVisual(
        icon: Icons.speaker_outlined,
        background: Color(0xFFE8F3FF),
        accent: Color(0xFF4A8FD8),
      );
    }
    if (text.contains('air') ||
        text.contains('panela') ||
        text.contains('liquidificador') ||
        text.contains('cafeteira')) {
      return const _ProductVisual(
        icon: Icons.soup_kitchen_outlined,
        background: Color(0xFFFFE4D8),
        accent: Color(0xFFC56B48),
      );
    }
    if (text.contains('secador')) {
      return const _ProductVisual(
        icon: Icons.air_outlined,
        background: Color(0xFFFFEBDD),
        accent: Color(0xFFE68A52),
      );
    }
    if (text.contains('maquiagem')) {
      return const _ProductVisual(
        icon: Icons.brush_outlined,
        background: Color(0xFFFFE1EC),
        accent: CoquetteColors.accent,
      );
    }
    if (text.contains('cama') || text.contains('jogo de cama')) {
      return const _ProductVisual(
        icon: Icons.bed_outlined,
        background: Color(0xFFE9F8EC),
        accent: Color(0xFF62A76B),
      );
    }
    if (text.contains('luminaria')) {
      return const _ProductVisual(
        icon: Icons.light_outlined,
        background: Color(0xFFFFF0BA),
        accent: Color(0xFFD49A1A),
      );
    }
    if (text.contains('bolsa')) {
      return const _ProductVisual(
        icon: Icons.shopping_bag_outlined,
        background: Color(0xFFFFE1EC),
        accent: CoquetteColors.accent,
      );
    }
    if (text.contains('garrafa')) {
      return const _ProductVisual(
        icon: Icons.water_drop_outlined,
        background: Color(0xFFE4F5FF),
        accent: Color(0xFF4AA8D8),
      );
    }
    if (text.contains('skincare') || text.contains('necessaire')) {
      return const _ProductVisual(
        icon: Icons.spa_outlined,
        background: Color(0xFFFFEBDD),
        accent: Color(0xFFE68A52),
      );
    }
    if (text.contains('moletom') || text.contains('tenis')) {
      return const _ProductVisual(
        icon: Icons.checkroom_outlined,
        background: Color(0xFFE9E7FF),
        accent: Color(0xFF7D65D8),
      );
    }
    if (text.contains('caderno') || text.contains('caneta')) {
      return const _ProductVisual(
        icon: Icons.edit_note,
        background: Color(0xFFFFF0BA),
        accent: Color(0xFFD49A1A),
      );
    }
    if (text.contains('mochila')) {
      return const _ProductVisual(
        icon: Icons.backpack_outlined,
        background: Color(0xFFE5EEFF),
        accent: Color(0xFF4A72D8),
      );
    }
    if (text.contains('organizador') ||
        text.contains('almofada') ||
        text.contains('tapete')) {
      return const _ProductVisual(
        icon: Icons.weekend_outlined,
        background: Color(0xFFE9F8EC),
        accent: Color(0xFF62A76B),
      );
    }
    if (text.contains('vela')) {
      return const _ProductVisual(
        icon: Icons.local_fire_department_outlined,
        background: Color(0xFFFFE7C7),
        accent: Color(0xFFE07B3F),
      );
    }
    if (text.contains('joias') || text.contains('porta joias')) {
      return const _ProductVisual(
        icon: Icons.diamond_outlined,
        background: Color(0xFFF7D7FF),
        accent: Color(0xFFB052C7),
      );
    }
    if (text.contains('caneca') ||
        text.contains('forma') ||
        text.contains('pote')) {
      return const _ProductVisual(
        icon: Icons.local_cafe_outlined,
        background: Color(0xFFFFE4D8),
        accent: Color(0xFFC56B48),
      );
    }
    if (text.contains('pet') ||
        text.contains('brinquedo') ||
        text.contains('cama-pet') ||
        text.contains('coleira') ||
        text.contains('comedouro')) {
      return const _ProductVisual(
        icon: Icons.pets,
        background: Color(0xFFE3F3FF),
        accent: Color(0xFF4E91C8),
      );
    }
    if (text.contains('yoga') ||
        text.contains('halter') ||
        text.contains('garrafa')) {
      return const _ProductVisual(
        icon: Icons.fitness_center_outlined,
        background: Color(0xFFE4FBF3),
        accent: Color(0xFF3EA985),
      );
    }
    if (text.contains('aspirador')) {
      return const _ProductVisual(
        icon: Icons.cleaning_services_outlined,
        background: Color(0xFFE4F5FF),
        accent: Color(0xFF4AA8D8),
      );
    }
    if (text.contains('ventilador')) {
      return const _ProductVisual(
        icon: Icons.mode_fan_off_outlined,
        background: Color(0xFFE4F5FF),
        accent: Color(0xFF4AA8D8),
      );
    }
    if (text.contains('cadeira') ||
        text.contains('mesa') ||
        text.contains('estante')) {
      return const _ProductVisual(
        icon: Icons.chair_outlined,
        background: Color(0xFFE9F8EC),
        accent: Color(0xFF62A76B),
      );
    }

    return const _ProductVisual(
      icon: Icons.shopping_basket_outlined,
      background: CoquetteColors.soft,
      accent: CoquetteColors.accent,
    );
  }
}
