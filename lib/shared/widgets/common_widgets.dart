import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_models.dart';
import '../../core/utils/formatters.dart';
import '../../theme/app_theme.dart';

IconData iconForTravelTheme(TravelTheme theme) {
  return switch (theme) {
    TravelTheme.culinary => Icons.restaurant_rounded,
    TravelTheme.nature => Icons.landscape_rounded,
    TravelTheme.heritage => Icons.account_balance_rounded,
    TravelTheme.artisan => Icons.handyman_rounded,
    TravelTheme.cycling => Icons.pedal_bike_rounded,
    TravelTheme.adventure => Icons.terrain_rounded,
  };
}

IconData iconForCategory(PlaceCategory category) {
  return switch (category) {
    PlaceCategory.accommodation => Icons.hotel_rounded,
    PlaceCategory.restaurant => Icons.lunch_dining_rounded,
    PlaceCategory.artisan => Icons.palette_rounded,
    PlaceCategory.activity => Icons.explore_rounded,
    PlaceCategory.museum => Icons.museum_rounded,
    PlaceCategory.nature => Icons.forest_rounded,
    PlaceCategory.transport => Icons.directions_car_filled_rounded,
  };
}

Color colorForTravelTheme(TravelTheme theme) {
  return switch (theme) {
    TravelTheme.culinary => AppColors.terracotta,
    TravelTheme.nature => AppColors.olive,
    TravelTheme.heritage => AppColors.deepBlue,
    TravelTheme.artisan => const Color(0xFF9B6A53),
    TravelTheme.cycling => const Color(0xFF18887B),
    TravelTheme.adventure => const Color(0xFFCC7B2E),
  };
}

class HKeyetnaImage extends StatelessWidget {
  const HKeyetnaImage({
    super.key,
    required this.path,
    this.height,
    this.width,
    this.borderRadius = 24,
    this.fit = BoxFit.cover,
  });

  final String path;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        path,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE8F3FF),
                  AppColors.sand,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.image_rounded,
                color: AppColors.mediterraneanBlue,
                size: 36,
              ),
            ),
          );
        },
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(subtitle, style: textTheme.bodyMedium),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? AppColors.deepBlue;
    final bg = backgroundColor ?? AppColors.sand;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.mediterraneanBlue),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class GovernorateCard extends StatelessWidget {
  const GovernorateCard({
    super.key,
    required this.governorate,
    required this.placeCount,
  });

  final Governorate governorate;
  final int placeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => context.push('/governorate/${governorate.slug}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  HKeyetnaImage(
                    path: governorate.heroImage,
                    height: 160,
                    width: double.infinity,
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: InfoPill(
                      icon: Icons.place_rounded,
                      label: governorate.name,
                      backgroundColor: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                governorate.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  InfoPill(
                    icon: Icons.explore_rounded,
                    label: '$placeCount places',
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.mediterraneanBlue,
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

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.governorateName,
    required this.isFavorite,
    required this.onFavoriteToggle,
    this.showGovernorate = true,
  });

  final Place place;
  final String governorateName;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final bool showGovernorate;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => context.push('/place/${place.id}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  HKeyetnaImage(
                    path: place.imageUrl,
                    height: 180,
                    width: double.infinity,
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.85),
                      ),
                      onPressed: onFavoriteToggle,
                      icon: Icon(
                        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isFavorite ? Colors.redAccent : AppColors.deepBlue,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: InfoPill(
                      icon: iconForCategory(place.category),
                      label: place.category.label,
                      backgroundColor: Colors.white.withOpacity(0.92),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      place.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 12),
                  InfoPill(
                    icon: Icons.star_rounded,
                    label: place.rating.toStringAsFixed(1),
                    backgroundColor: const Color(0xFFFFE9C7),
                    foregroundColor: const Color(0xFF9A5B00),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                place.shortDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (showGovernorate)
                    InfoPill(
                      icon: Icons.location_on_rounded,
                      label: governorateName,
                    ),
                  InfoPill(
                    icon: Icons.payments_rounded,
                    label: formatCurrency(place.averagePrice),
                    backgroundColor: AppColors.mist,
                  ),
                  if (place.isLocalPartner)
                    const InfoPill(
                      icon: Icons.handshake_rounded,
                      label: 'Local partner',
                      backgroundColor: Color(0xFFE8F4E4),
                      foregroundColor: AppColors.olive,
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

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                color: AppColors.sand,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                color: AppColors.mediterraneanBlue,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
