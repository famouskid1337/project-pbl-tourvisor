import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/destinasi_detail_provider.dart';
import '../../../shared/models/akomodasi_model.dart';
import '../../../shared/models/destinasi_model.dart';
import '../../../shared/widgets/sign_in_modal.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/weather_card.dart';
import '../../../shared/widgets/favorite_button.dart';

class DestinationDetailScreen extends ConsumerStatefulWidget {
  final String slug;
  const DestinationDetailScreen({super.key, required this.slug});

  @override
  ConsumerState<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState
    extends ConsumerState<DestinationDetailScreen> {
  int _photoIndex = 0;
  int _akomodasiIndex = 0;
  int _otherDestIndex = 0;
  bool _expanded = false;

  final PageController _photoController = PageController();
  final PageController _akomodasiController = PageController();
  final PageController _otherDestController = PageController();

  Timer? _otherDestTimer;

  @override
  void dispose() {
    _photoController.dispose();
    _akomodasiController.dispose();
    _otherDestController.dispose();
    _otherDestTimer?.cancel();
    super.dispose();
  }

  String _imageUrl(String path) =>
      'http://10.0.2.2:8000/assets/images/destinasi/$path';

  String _akmImageUrl(String filename) =>
      'http://10.0.2.2:8000/assets/$filename';

  void _startOtherDestTimer(int count) {
    if (_otherDestTimer != null || count <= 1) return;
    _otherDestTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_otherDestController.hasClients) return;
      int next = (_otherDestController.page?.round() ?? 0) + 1;
      if (next >= count) next = 0;
      _otherDestController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(destinasiDetailProvider(widget.slug));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: state.isLoading && state.data == null
            ? const Center(
                child: CircularProgressIndicator(color: Colors.black),
              )
            : state.error != null && state.data == null
            ? Center(child: Text('Error: ${state.error}'))
            : state.data == null
            ? const SizedBox.shrink()
            : _buildBody(state),
      ),
    );
  }

  Widget _buildBody(DestinasiDetailState state) {
    final dest = state.data!.destinasi;
    final akomodasi = state.data!.akomodasi;
    final others = state.data!.otherDestinations;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startOtherDestTimer(others.length);
    });

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Back arrow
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

            // Title
            Text(
              dest.desa,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Photo carousel
            if (dest.heroImage != null) _buildPhotoCarousel(dest),
            const SizedBox(height: 16),

            // Description
            if (dest.deskripsi != null) _buildDescription(dest.deskripsi!),
            const SizedBox(height: 24),

            // Weather card — tampil hanya kalau ada koordinat
            if (dest.lat != null && dest.lon != null)
              WeatherCard(lat: dest.lat!, lon: dest.lon!),
            const SizedBox(height: 24),
            
            // Filter label
            const Text(
              'Pick a category to filter your recs',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Filter chips
            _buildFilterChips(state.activeFilter),
            const SizedBox(height: 20),

            // Accommodation carousel
            if (state.isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.black),
              )
            else if (akomodasi.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No accommodations found',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              )
            else
              _buildAkomodasiCarousel(akomodasi),
            const SizedBox(height: 32),

            // Explore other destinations
            _buildOtherDestinations(others),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCarousel(DestinasiModel dest) {
    // Satu foto saja dari heroImage
    final photos = [dest.heroImage!];

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _photoController,
            itemCount: photos.length,
            onPageChanged: (i) => setState(() => _photoIndex = i),
            itemBuilder: (context, index) => ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.network(
                _imageUrl(photos[index]),
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.image, size: 48, color: Colors.grey),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildDotIndicator(photos.length, _photoIndex, _photoController),
      ],
    );
  }

  Widget _buildDescription(String desc) {
    final isLong = desc.length > 120;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _expanded || !isLong ? desc : '${desc.substring(0, 120)}...',
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Colors.black87,
          ),
        ),
        if (isLong)
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Text(
                    _expanded ? 'Read less' : 'Read more',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChips(String activeFilter) {
    final filters = [
      ('rating', 'Highest rating'),
      ('hotel', 'Hotel'),
      ('villa', 'Villa'),
      ('budget', 'Budget'),
      ('luxury', 'Luxury'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filters.map((f) {
        final isActive = activeFilter == f.$1;
        return GestureDetector(
          onTap: () {
            final newFilter = isActive ? 'all' : f.$1;
            ref
                .read(destinasiDetailProvider(widget.slug).notifier)
                .fetch(filter: newFilter);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isActive ? Colors.black : Colors.grey[300]!,
              ),
            ),
            child: Text(
              f.$2,
              style: TextStyle(
                fontSize: 13,
                color: isActive ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAkomodasiCarousel(List<AkomodasiModel> list) {
    return Column(
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _akomodasiController,
            itemCount: list.length,
            onPageChanged: (i) => setState(() => _akomodasiIndex = i),
            itemBuilder: (context, index) => _buildAkomodasiCard(list[index]),
          ),
        ),
        const SizedBox(height: 8),
        _buildDotIndicator(list.length, _akomodasiIndex, _akomodasiController),
      ],
    );
  }

  Widget _buildAkomodasiCard(AkomodasiModel akm) {
    final fotoUrl = akm.foto.isNotEmpty
        ? _akmImageUrl(akm.foto.first.filename)
        : null;

    return GestureDetector(
      onTap: () => context.pushNamed(
        'accommodation-detail',
        pathParameters: {'slug': akm.slug},
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                    child: fotoUrl != null
                        ? Image.network(
                            fotoUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.image,
                                size: 48,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.image,
                              size: 48,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: FavoriteButton(idAkomodasi: akm.id),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    akm.nama,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: Color(0xFFFFC107),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        akm.avgRating != null
                            ? '${akm.avgRating} (${akm.totalReviews} reviews)'
                            : 'No reviews yet',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherDestinations(List<DestinasiModel> others) {
    if (others.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explore other destinations',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => context.pushNamed('destinations'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: const Text(
            'See all destinations',
            style: TextStyle(fontSize: 13),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _otherDestController,
            itemCount: others.length,
            onPageChanged: (i) => setState(() => _otherDestIndex = i),
            itemBuilder: (context, index) => _buildOtherDestCard(others[index]),
          ),
        ),
        const SizedBox(height: 8),
        _buildDotIndicator(
          others.length,
          _otherDestIndex,
          _otherDestController,
        ),
      ],
    );
  }

  Widget _buildOtherDestCard(DestinasiModel dest) {
    return GestureDetector(
      onTap: () => context.pushReplacementNamed(
        'destination-detail',
        pathParameters: {'slug': dest.slug},
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (dest.heroImage != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                child: Image.network(
                  _imageUrl(dest.heroImage!),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 150,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.image,
                      size: 48,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dest.desa,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (dest.deskripsi != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      dest.deskripsi!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => context.pushReplacementNamed(
                      'destination-detail',
                      pathParameters: {'slug': dest.slug},
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'See Details',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDotIndicator(
    int count,
    int currentIndex,
    PageController controller,
  ) {
    if (count <= 1) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return GestureDetector(
          onTap: () => controller.animateToPage(
            index,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: currentIndex == index ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: currentIndex == index ? Colors.black : Colors.grey[300],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }
}
