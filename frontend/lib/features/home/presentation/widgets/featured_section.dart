import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../app_router.dart';
import '../../../establishment/data/models/establishment_model.dart';

class FeaturedSection extends StatelessWidget {
  final List<Establishment>? establishments;
  const FeaturedSection({super.key, this.establishments});

  @override
  Widget build(BuildContext context) {
    if (establishments == null || establishments!.isEmpty) {
      return SizedBox(
        height: 180,
        child: Center(child: Text('Aucun établissement à la une', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.white.withOpacity(0.7)))),
      );
    }
    return SizedBox(
      height: 185, // Reduced height
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM, vertical: AppDimens.paddingS),
        scrollDirection: Axis.horizontal,
        itemCount: establishments!.length,
        itemBuilder: (context, index) {
          final e = establishments![index];
          return Padding(
            padding: EdgeInsets.only(right: index < establishments!.length - 1 ? AppDimens.paddingM : 0),
            child: GestureDetector(
              onTap: () => context.push(AppRoutes.establishment.replaceFirst(':id', e.id)),
              child: Container(
                width: AppDimens.featuredCardWidth, // 220
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppDimens.radiusL),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimens.radiusL)),
                      child: e.coverImage != null
                          ? Image.network(e.coverImage!, height: 95, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,o,s) => _buildPlaceholder())
                          : _buildPlaceholder(),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(AppDimens.paddingS),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(child: Text(e.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                            if (e.isVerified) const Icon(Iconsax.verify5, color: AppColors.primaryGreen, size: 14),
                          ]),
                          const SizedBox(height: 2),
                          Row(children: [
                            const Icon(Iconsax.location, color: AppColors.grey500, size: 12),
                            const SizedBox(width: 2),
                            Expanded(child: Text(e.wilaya?.name ?? e.address, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ]),
                          const SizedBox(height: 4),
                          Row(children: [
                            const Icon(Icons.star_rounded, color: AppColors.starFilled, size: 14),
                            const SizedBox(width: 2),
                            Text(e.displayRating, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11)),
                            Text(' (${e.totalReviews})', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey500, fontSize: 10)),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(height: 95, color: AppColors.grey200, child: const Icon(Iconsax.image, color: AppColors.grey400, size: 32));
  }
}
