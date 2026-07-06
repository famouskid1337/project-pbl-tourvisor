import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/detail_reviews_provider.dart';
import '../../../shared/models/review_model.dart';

class DetailReviewsScreen extends ConsumerStatefulWidget {
  final String slug;
  const DetailReviewsScreen({super.key, required this.slug});

  @override
  ConsumerState<DetailReviewsScreen> createState() =>
      _DetailReviewsScreenState();
}

class _DetailReviewsScreenState extends ConsumerState<DetailReviewsScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(detailReviewsProvider(widget.slug));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: state.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.black),
              )
            : state.error != null
            ? Center(child: Text('Error: ${state.error}'))
            : _buildBody(context, state),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DetailReviewsState state) {
    final reviews = state.reviews;
    final avgRating = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    final breakdown = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviews) {
      final key = r.rating.round().clamp(1, 5);
      breakdown[key] = (breakdown[key] ?? 0) + 1;
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Back button
            IconButton(
              onPressed: () => context.pop(),
              icon: Transform.translate(
                offset: const Offset(-18, 0),
                child: const Icon(Icons.arrow_back, color: Colors.black),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(height: 12),

            const Text(
              'Reviews',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Rating summary
            _buildRatingSummary(avgRating, reviews.length, breakdown),
            const SizedBox(height: 20),
            Divider(color: Colors.grey[200]),
            const SizedBox(height: 8),

            // All reviews header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All reviews (${reviews.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await context.pushNamed(
                      'write-review',
                      pathParameters: {'slug': widget.slug},
                    );
                    ref.invalidate(detailReviewsProvider(widget.slug));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Write review',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Review list
            if (reviews.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No reviews yet',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              )
            else
              ...reviews.map((r) => _buildReviewItem(r)),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSummary(double avg, int total, Map<int, int> breakdown) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            Text(
              avg.toStringAsFixed(1),
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            Row(
              children: List.generate(5, (i) {
                return Icon(
                  i < avg.round() ? Icons.star : Icons.star_border,
                  size: 16,
                  color: const Color(0xFFFFC107),
                );
              }),
            ),
          ],
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            children: [5, 4, 3, 2, 1].map((star) {
              final count = breakdown[star] ?? 0;
              final ratio = total == 0 ? 0.0 : count / total;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: Colors.grey[200],
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewItem(ReviewModel review) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey[200],
                backgroundImage: review.avatarUser != null
                    ? NetworkImage(review.avatarUser!)
                    : null,
                child: review.avatarUser == null
                    ? const Icon(Icons.person, color: Colors.grey)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.namaUser ?? 'Anonymous',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _timeAgo(review.tanggalUlasan),
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  ...List.generate(5, (i) {
                    return Icon(
                      i < review.rating.round()
                          ? Icons.star
                          : Icons.star_border,
                      size: 14,
                      color: const Color(0xFFFFC107),
                    );
                  }),
                  const SizedBox(width: 4),
                  Text(
                    review.rating.toStringAsFixed(1),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.komentar,
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          if (review.foto.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: review.foto.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        'http://10.0.2.2:8000/storage/${review.foto[index]}',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, color: Colors.grey),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: Colors.grey[200]),
        ],
      ),
    );
  }

  String _timeAgo(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(date);
      if (diff.inDays > 60) return '${(diff.inDays / 30).floor()} months ago';
      if (diff.inDays > 30) return '1 month ago';
      if (diff.inDays > 0) return '${diff.inDays} days ago';
      if (diff.inHours > 0) return '${diff.inHours} hours ago';
      return 'Just now';
    } catch (_) {
      return '';
    }
  }
}
