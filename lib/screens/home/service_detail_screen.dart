import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../utils/theme.dart';
import '../../models/service_listing.dart';
import '../../providers/listings_provider.dart';
import '../../providers/auth_provider.dart';
import 'reviews_screen.dart';

class ServiceDetailScreen extends StatelessWidget {
  final ServiceListing listing;

  const ServiceDetailScreen({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImagePlaceholder(context),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitleRow(context),
                      const SizedBox(height: 14),
                      _buildDescription(context),
                      const SizedBox(height: 20),
                      _buildRateButton(context),
                      const SizedBox(height: 20),
                      _buildInfoRow(context),
                      const SizedBox(height: 20),
                      _buildMapSection(context),
                      const SizedBox(height: 20),
                      _buildReviewsSection(context),
                      const SizedBox(height: 20),
                      _buildDirectionsButton(context),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: context.navBg,
      title: Text(
        listing.name,
        style: TextStyle(
            color: context.brightText,
            fontWeight: FontWeight.w600,
            fontSize: 17),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded,
            color: context.brightText, size: 17),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Consumer<ListingsProvider>(
          builder: (context, prov, _) {
            final cur = prov.listings
                .firstWhere((l) => l.id == listing.id, orElse: () => listing);
            return IconButton(
              onPressed: () {
                final uid = context.read<AuthProvider>().uid;
                prov.toggleBookmark(uid, listing.id);
              },
              icon: Icon(
                cur.isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_outline_rounded,
                color: cur.isBookmarked ? AppColors.amber : context.brightText,
                size: 22,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    final outerColor = context.isDark
        ? const Color(0xFF2A3A4A)
        : const Color(0xFFD8E4EF);
    final innerColor = context.isDark
        ? const Color(0xFF3A4A5A)
        : const Color(0xFFC4D4E0);
    final iconColor = context.isDark
        ? const Color(0xFF6A8A9A)
        : const Color(0xFF8A9AAA);
    return Container(
      width: double.infinity,
      height: 200,
      color: outerColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: innerColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.image_outlined, color: iconColor, size: 36),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          listing.name,
          style: TextStyle(
            color: context.brightText,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.amber, size: 16),
            const SizedBox(width: 4),
            Text(
              listing.category,
              style: TextStyle(color: context.tertiaryText, fontSize: 13),
            ),
            const SizedBox(width: 6),
            Container(
              width: 3,
              height: 3,
              decoration: BoxDecoration(
                color: context.secondaryText,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${listing.distanceKm} km',
              style: TextStyle(color: context.tertiaryText, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      listing.description,
      style: TextStyle(
          color: context.tertiaryText, fontSize: 14, height: 1.6),
    );
  }

  Widget _buildRateButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ReviewsScreen(listing: listing)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.navy,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text(
          'Rate this service',
          style: TextStyle(
              fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.navy),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _infoTile(context, Icons.phone_outlined, listing.contactNumber)),
        const SizedBox(width: 10),
        Expanded(
            child: _infoTile(
                context, Icons.location_on_outlined, listing.address,
                maxLines: 1)),
      ],
    );
  }

  Widget _infoTile(BuildContext context, IconData icon, String text,
      {int maxLines = 1}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.amber, size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(color: context.primaryText, fontSize: 12),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(BuildContext context) {
    final point = LatLng(listing.latitude, listing.longitude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Location',
            style: TextStyle(
                color: context.brightText,
                fontWeight: FontWeight.w600,
                fontSize: 15)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 180,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 15,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.kigaliapp',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.amber.withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.location_on_rounded,
                            color: AppColors.navy, size: 22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection(BuildContext context) {
    final reviews = <ReviewModel>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reviews (${listing.reviewCount})',
              style: TextStyle(
                  color: context.brightText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ReviewsScreen(listing: listing))),
              child: const Text('See all',
                  style: TextStyle(
                      color: AppColors.amber,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...reviews.map((r) => _ReviewTile(review: r)),
      ],
    );
  }

  Widget _buildDirectionsButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final url = Uri.parse(
              'https://www.google.com/maps/dir/?api=1&destination=${listing.latitude},${listing.longitude}');
          if (await canLaunchUrl(url)) {
            launchUrl(url, mode: LaunchMode.externalApplication);
          }
        },
        icon: const Icon(Icons.directions_rounded,
            color: AppColors.amber, size: 18),
        label: const Text('Get Directions',
            style:
                TextStyle(color: AppColors.amber, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 13),
          side: const BorderSide(color: AppColors.amber),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.amber.withValues(alpha: 0.2),
                child: Text(review.authorName[0],
                    style: const TextStyle(
                        color: AppColors.amber, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Text(review.authorName,
                  style: TextStyle(
                      color: context.brightText,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
              const Spacer(),
              Text(review.timeAgo,
                  style:
                      TextStyle(color: context.secondaryText, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.content,
              style: TextStyle(
                  color: context.tertiaryText, fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}
