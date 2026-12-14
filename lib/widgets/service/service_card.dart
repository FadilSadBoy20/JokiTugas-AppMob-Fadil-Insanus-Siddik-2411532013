import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../models/service_model.dart';

class ServiceCard extends StatelessWidget {
  final Service service;
  final String categoryName;
  final String seller;
  final bool isGrid;
  final bool isFavorite;
  final VoidCallback? onFavoritePressed;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.service,
    required this.categoryName,
    required this.seller,
    required this.isGrid,
    this.isFavorite = false,
    this.onFavoritePressed,
    required this.onTap,
  });

  String get _formattedPrice {
    final price = service.price.toString();
    final formatted = price.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  Widget _buildImage({required double width, required double height}) {
    return SizedBox(
      width: width,
      height: height,
      child: service.imageUrl.isEmpty
          ? _imagePlaceholder()
          : Image.network(
              service.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return Container(
                  color: AppColors.background,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return _imagePlaceholder();
              },
            ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.background,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 36,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                categoryName,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onFavoritePressed != null)
              IconButton(
                tooltip: isFavorite
                    ? 'Hapus dari favorit'
                    : 'Simpan ke favorit',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onFavoritePressed,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 20,
                  color: isFavorite ? AppColors.error : AppColors.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          service.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _formattedPrice,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 17),
            const SizedBox(width: 3),
            Text(
              service.ratingAverage.toStringAsFixed(1),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                seller,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: isGrid
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImage(width: double.infinity, height: 130),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: _buildInformation(),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImage(width: 112, height: 145),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _buildInformation(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
