import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../app_router.dart';
import '../../../establishment/data/models/establishment_model.dart';

class NearbySection extends StatelessWidget {
  final List<Establishment>? establishments;
  const NearbySection({super.key, this.establishments});

  @override
  Widget build(BuildContext context) {
    if (establishments == null || establishments!.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.paddingL),
          decoration: BoxDecoration(color: AppColors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(AppDimens.radiusM)),
          child: Column(children: [
            const Icon(Iconsax.location, size: 40, color: AppColors.white),
            const SizedBox(height: AppDimens.paddingM),
            Text('Activez la localisation', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.white)),
            const SizedBox(height: AppDimens.paddingXS),
            Text('Pour voir les établissements proches', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.white.withOpacity(0.7)), textAlign: TextAlign.center),
          ]),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM, vertical: AppDimens.paddingS),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: establishments!.length,
      itemBuilder: (context, index) {
        final e = establishments![index];
        return Padding(
          padding: EdgeInsets.only(bottom: index < establishments!.length - 1 ? AppDimens.paddingS : 0),
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.establishment.replaceFirst(':id', e.id)),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimens.radiusM),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(children: [
                // Image
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppDimens.radiusM)),
                  child: e.logo != null
                      ? Image.network(e.logo!, width: AppDimens.nearbyImageSize, height: AppDimens.nearbyImageSize, fit: BoxFit.cover, errorBuilder: (c,o,s) => _buildPlaceholder())
                      : _buildPlaceholder(),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.paddingS),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(e.address, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.star_rounded, color: AppColors.starFilled, size: 12),
                          const SizedBox(width: 2),
                          Text(e.displayRating, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 10)),
                          if (e.distance != null) ...[
                            const Spacer(),
                            const Icon(Iconsax.location, size: 10, color: AppColors.grey500),
                            const SizedBox(width: 2),
                            Text('${e.distance!.toStringAsFixed(1)} km', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.grey500, fontSize: 10)),
                          ],
                        ]),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(width: AppDimens.nearbyImageSize, height: AppDimens.nearbyImageSize, color: AppColors.grey200, child: const Icon(Iconsax.image, color: AppColors.grey400, size: 24));
  }
}
