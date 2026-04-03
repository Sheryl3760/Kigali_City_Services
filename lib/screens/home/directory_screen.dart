import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/theme.dart';
import '../../providers/listings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/service_listing.dart';
import '../../widgets/common_widgets.dart';
import 'service_detail_screen.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});
  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingsProvider>();
    final auth = context.watch<AuthProvider>();
    final listings = provider.listings;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.navBg,
        automaticallyImplyLeading: false,
        title: const Text('Kigali Directory'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              style: TextStyle(color: context.primaryText),
              onChanged: provider.setSearch,
              decoration: const InputDecoration(
                hintText: 'Search services...',
                prefixIcon:
                    Icon(Icons.search_rounded, color: AppColors.grey, size: 20),
              ),
            ),
          ),
          // Category chips
          SizedBox(
            height: 44,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: kCategories.length,
              itemBuilder: (_, i) {
                final cat = kCategories[i];
                final selected = provider.selectedCategory == cat;
                return GestureDetector(
                  onTap: () => provider.setCategory(cat),
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.amber : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: selected ? AppColors.amber : context.border),
                    ),
                    child: Center(
                      child: Text(
                        '${kCategoryIcons[cat]} $cat',
                        style: TextStyle(
                          color: selected
                              ? AppColors.navy
                              : context.tertiaryText,
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          // Listings
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.amber))
                : listings.isEmpty
                    ? const EmptyState(
                        title: 'No listings found',
                        subtitle: 'Try a different search or category',
                        icon: Icons.search_off_rounded,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: listings.length,
                        itemBuilder: (_, i) {
                          final l = listings[i];
                          return _ListingCard(
                            listing: l,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ServiceDetailScreen(listing: l))),
                            onBookmark: () =>
                                provider.toggleBookmark(auth.uid, l.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final ServiceListing listing;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const _ListingCard(
      {required this.listing, required this.onTap, required this.onBookmark});

  @override
  Widget build(BuildContext context) {
    final iconBg =
        context.isDark ? AppColors.navyLight : const Color(0xFFECF0F5);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                  child: Text(kCategoryIcons[listing.category] ?? '📍',
                      style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.name,
                      style: TextStyle(
                          color: context.primaryText,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(listing.category,
                      style: const TextStyle(
                          color: AppColors.amber, fontSize: 11)),
                  Text(listing.address,
                      style: TextStyle(
                          color: context.secondaryText, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  if (listing.rating > 0) ...[
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.amber, size: 13),
                      Text(' ${listing.rating.toStringAsFixed(1)}',
                          style: TextStyle(
                              color: context.tertiaryText, fontSize: 11)),
                    ]),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: onBookmark,
              icon: Icon(
                listing.isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_outline_rounded,
                color: listing.isBookmarked
                    ? AppColors.amber
                    : context.secondaryText,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
