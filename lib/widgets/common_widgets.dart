import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../models/service_listing.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return Icon(Icons.star_rounded, color: AppColors.amber, size: size);
        } else if (i < rating) {
          return Icon(Icons.star_half_rounded,
              color: AppColors.amber, size: size);
        } else {
          return Icon(Icons.star_outline_rounded,
              color: AppColors.grey, size: size);
        }
      }),
    );
  }
}

/// Matches screenshot: plain row with name + rating on top line,
/// stars on second line, distance below — no card background.
class ServiceCard extends StatelessWidget {
  final ServiceListing listing;
  final VoidCallback onTap;
  final VoidCallback? onBookmark;

  const ServiceCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.rowDivider, width: 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon box
            Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.border),
              ),
              child: Center(
                child: Text(
                  kCategoryIcons[listing.category] ?? '📍',
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + rating on same row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          listing.name,
                          style: TextStyle(
                            color: context.primaryText,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${listing.rating}',
                        style: TextStyle(
                          color: context.primaryText,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.star_rounded,
                          color: AppColors.amber, size: 15),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Stars row
                  RatingStars(rating: listing.rating, size: 14),
                  const SizedBox(height: 4),
                  // Distance
                  Text(
                    '${listing.distanceKm} km',
                    style: TextStyle(color: context.secondaryText, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (onBookmark != null)
              GestureDetector(
                onTap: onBookmark,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: Icon(
                    listing.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    color:
                        listing.isBookmarked ? AppColors.amber : context.secondaryText,
                    size: 22,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chip matching screenshot: outlined, fills amber when selected
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.amber : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.amber : context.border,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.navy : context.primaryText,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// Search bar matching screenshot exactly
class KigaliSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final String hint;

  const KigaliSearchBar({
    super.key,
    required this.onChanged,
    this.hint = 'Search for a service',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        onChanged: onChanged,
        style: TextStyle(color: context.primaryText, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon:
              const Icon(Icons.search_rounded, color: AppColors.grey, size: 20),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          if (actionText != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionText!,
                style: const TextStyle(
                    color: AppColors.amber,
                    fontSize: 13,
                    fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.border),
            ),
            child: Icon(icon, color: context.secondaryText, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
                color: context.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(color: context.secondaryText, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
