import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/service_listing.dart';
import '../../models/mock_data.dart';
import '../../widgets/common_widgets.dart';

class ReviewsScreen extends StatefulWidget {
  final ServiceListing listing;
  const ReviewsScreen({super.key, required this.listing});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  double _userRating = 0;
  final _reviewCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Reviews'),
        backgroundColor: context.navBg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: context.brightText, size: 17),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildRatingSummary(context),
                const SizedBox(height: 20),
                Text(
                  'All Reviews',
                  style: TextStyle(
                      color: context.primaryText,
                      fontWeight: FontWeight.w600,
                      fontSize: 15),
                ),
                const SizedBox(height: 12),
                ...mockReviews.map((r) => _buildReviewCard(context, r)),
              ],
            ),
          ),
          _buildLeaveReview(context),
        ],
      ),
    );
  }

  /// Matches screenshot 4: "AV. B rating" header, stars + review count
  Widget _buildRatingSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AV. B rating',
            style: TextStyle(
                color: context.tertiaryText,
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              RatingStars(rating: widget.listing.rating, size: 20),
              const SizedBox(width: 10),
              Text(
                '${widget.listing.reviewCount} reviews',
                style: TextStyle(color: context.secondaryText, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Progress bars
          ...List.generate(5, (i) {
            final star = 5 - i;
            final fills = [0.70, 0.50, 0.20, 0.05, 0.02];
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Text('$star',
                      style:
                          TextStyle(color: context.secondaryText, fontSize: 12)),
                  const SizedBox(width: 4),
                  const Icon(Icons.star_rounded,
                      color: AppColors.amber, size: 12),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fills[i],
                        backgroundColor: context.navBg,
                        valueColor:
                            const AlwaysStoppedAnimation(AppColors.amber),
                        minHeight: 7,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildReviewCard(BuildContext context, ReviewModel review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.amber.withValues(alpha: 0.15),
                child: Text(review.authorName[0],
                    style: const TextStyle(
                        color: AppColors.amber, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.authorName,
                        style: TextStyle(
                            color: context.primaryText,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    RatingStars(rating: review.rating, size: 12),
                  ],
                ),
              ),
              Text(review.timeAgo,
                  style: TextStyle(color: context.secondaryText, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"${review.content}"',
            style: TextStyle(
                color: context.tertiaryText,
                fontSize: 13,
                height: 1.5,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveReview(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 14, 16, MediaQuery.of(context).viewInsets.bottom + 14),
      decoration: BoxDecoration(
        color: context.navBg,
        border: Border(
            top: BorderSide(color: context.border.withValues(alpha: 0.5))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Leave a Review',
              style: TextStyle(
                  color: context.primaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: [
              ...List.generate(
                  5,
                  (i) => GestureDetector(
                        onTap: () => setState(() => _userRating = i + 1.0),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            i < _userRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: AppColors.amber,
                            size: 26,
                          ),
                        ),
                      )),
              const Spacer(),
              Text(
                _userRating == 0 ? 'Tap to rate' : '${_userRating.toInt()}/5',
                style: TextStyle(color: context.secondaryText, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _reviewCtrl,
                  style: TextStyle(color: context.primaryText, fontSize: 13),
                  decoration: const InputDecoration(
                      hintText: 'Share your experience...'),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  if (_userRating > 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: const Text('Review submitted!'),
                          backgroundColor: context.cardBg,
                          behavior: SnackBarBehavior.floating),
                    );
                    setState(() {
                      _userRating = 0;
                      _reviewCtrl.clear();
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: AppColors.navy, size: 17),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
