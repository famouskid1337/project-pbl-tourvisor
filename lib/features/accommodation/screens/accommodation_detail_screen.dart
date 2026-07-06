import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/akomodasi_detail_provider.dart';
import '../../../shared/models/akomodasi_detail_model.dart';
import '../../../shared/models/akomodasi_model.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../shared/widgets/sign_in_modal.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/favorite_button.dart';
import '../../../features/favorite/providers/favorite_provider.dart';
import 'package:share_plus/share_plus.dart';

class AccommodationDetailScreen extends ConsumerStatefulWidget {
  final String slug;
  const AccommodationDetailScreen({super.key, required this.slug});

  @override
  ConsumerState<AccommodationDetailScreen> createState() =>
      _AccommodationDetailScreenState();
}

class _AccommodationDetailScreenState
    extends ConsumerState<AccommodationDetailScreen> {
  int _youMayLikeIndex = 0;
  final PageController _youMayLikeController = PageController();

  @override
  void dispose() {
    _youMayLikeController.dispose();
    super.dispose();
  }

  String _imageUrl(String filename) => 'http://10.0.2.2:8000/assets/$filename';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(akomodasiDetailProvider(widget.slug));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: state.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.black),
              )
            : state.error != null
            ? Center(child: Text('Error: ${state.error}'))
            : state.data == null
            ? const SizedBox.shrink()
            : _buildBody(state.data!),
      ),
    );
  }

  Widget _buildBody(AkomodasiDetailModel akm) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildHeader(akm),
            const SizedBox(height: 16),
            _buildPhotoGallery(akm),
            const SizedBox(height: 24),
            _buildPricesCard(akm),
            const SizedBox(height: 20),
            _buildFacilitiesCard(akm),
            const SizedBox(height: 20),
            _buildReviewsCard(akm),
            const SizedBox(height: 20),
            _buildLocationCard(akm),
            const SizedBox(height: 24),
            const Text(
              'You may also like',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildYouMayLikeCarousel(akm.youMayLike),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AkomodasiDetailModel akm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                akm.nama,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => _showActionMenu(akm),
              icon: const Icon(Icons.menu, color: Colors.black),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Row(
              children: List.generate(5, (i) {
                return Icon(
                  i < akm.avgRating.round() ? Icons.star : Icons.star_border,
                  size: 16,
                  color: const Color(0xFFFFC107),
                );
              }),
            ),
            const SizedBox(width: 6),
            Text(
              '${akm.avgRating.toStringAsFixed(1)} (${akm.totalReviews} reviews)',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                akm.alamat,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showActionMenu(AkomodasiDetailModel akm) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionMenuItem(
                      Icons.edit_outlined,
                      'Review',
                      () async {
                        Navigator.pop(context);
                        await context.pushNamed(
                          'write-review',
                          pathParameters: {'slug': akm.slug},
                        );
                        await ref
                            .read(akomodasiDetailProvider(widget.slug).notifier)
                            .fetchDetail(widget.slug);
                      },
                    ),
                    _buildActionMenuItem(Icons.ios_share_outlined, 'Share', () {
                      Navigator.pop(context);
                      final shareText =
                          '${akm.nama}\n${akm.alamat}\n\nCheck it out on Tourvisor!';
                      Share.share(shareText);
                    }),
                    _buildActionMenuItem(
                      ref
                              .watch(favoriteProvider)
                              .favorites
                              .any((f) => f.idAkomodasi == akm.idAkomodasi)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      'Favorite',
                      () async {
                        Navigator.pop(context);
                        final isLoggedIn = ref.read(authProvider).isLoggedIn;
                        if (!isLoggedIn) {
                          showSignInModal(context);
                          return;
                        }
                        final akm = ref
                            .read(akomodasiDetailProvider(widget.slug))
                            .data;
                        if (akm != null) {
                          await ref
                              .read(favoriteProvider.notifier)
                              .toggle(akm.idAkomodasi);
                        }
                      },
                      iconColor:
                          ref
                              .watch(favoriteProvider)
                              .favorites // ← tambah di sini
                              .any((f) => f.idAkomodasi == akm.idAkomodasi)
                          ? Colors.red
                          : Colors.black,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionMenuItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color iconColor = Colors.black,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 26, color: iconColor),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGallery(AkomodasiDetailModel akm) {
    if (akm.foto.isEmpty) return const SizedBox.shrink();

    final mainPhoto = akm.foto.first;
    final smallPhotos = akm.foto.length > 1
        ? akm.foto.sublist(1, akm.foto.length.clamp(1, 3))
        : [];

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.network(
            _imageUrl(mainPhoto.filename),
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 220,
              color: Colors.grey[200],
              child: const Icon(Icons.image, size: 48, color: Colors.grey),
            ),
          ),
        ),
        if (smallPhotos.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: List.generate(smallPhotos.length, (i) {
              final f = smallPhotos[i];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == smallPhotos.length - 1 ? 0 : 10,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      _imageUrl(f.filename),
                      height: 110,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 110,
                        color: Colors.grey[200],
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(30),
      ),
      child: child,
    );
  }

  Widget _buildPricesCard(AkomodasiDetailModel akm) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'View prices for your travel dates',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey[200]),
          ...akm.hargaOta.asMap().entries.map((entry) {
            final index = entry.key;
            final h = entry.value;
            final isLast = index == akm.hargaOta.length - 1;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          _otaDisplayName(h.namaOta),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Rp ${_formatPrice(h.harga)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _launchUrl(h.linkBooking),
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
                          'View deal',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast) Divider(height: 1, color: Colors.grey[200]),
              ],
            );
          }),
        ],
      ),
    );
  }

  String _otaDisplayName(String key) {
    switch (key) {
      case 'booking':
        return 'Booking.com';
      case 'agoda':
        return 'Agoda';
      case 'traveloka':
        return 'Traveloka';
      case 'trip':
        return 'Trip.com';
      default:
        return key;
    }
  }

  String _formatPrice(double price) {
    final str = price.toInt().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildFacilitiesCard(AkomodasiDetailModel akm) {
    final property = akm.fasilitas
        .where((f) => f.kategori == 'property')
        .toList();
    final room = akm.fasilitas.where((f) => f.kategori == 'room').toList();

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Facilities',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey[200]),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildFacilityColumn('Property amenities', property),
              ),
              const SizedBox(width: 16),
              Expanded(child: _buildFacilityColumn('Room features', room)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFacilityColumn(String title, List<FasilitasModel> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ...items.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(_facilityIcon(f.icon), size: 16, color: Colors.black87),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    f.nama,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  IconData _facilityIcon(String key) {
    const map = {
      'pool': Icons.pool,
      'local_parking': Icons.local_parking,
      'wifi': Icons.wifi,
      'restaurant': Icons.restaurant,
      'spa': Icons.spa,
      'fitness_center': Icons.fitness_center,
      'local_bar': Icons.local_bar,
      'support_agent': Icons.support_agent,
      'concierge': Icons.room_service,
      'airport_shuttle': Icons.airport_shuttle,
      'ac_unit': Icons.ac_unit,
      'tv': Icons.tv,
      'bathroom': Icons.bathroom,
      'lock': Icons.lock,
      'liquor': Icons.liquor,
      'balcony': Icons.balcony,
      'kitchen': Icons.kitchen,
      'bathtub': Icons.bathtub,
    };
    return map[key] ?? Icons.check_circle_outline;
  }

  Widget _buildReviewsCard(AkomodasiDetailModel akm) {
    final preview = akm.ulasan.isNotEmpty ? akm.ulasan.first : null;

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Reviews',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton(
                onPressed: () async {
                  await context.pushNamed(
                    'detail-reviews',
                    pathParameters: {'slug': akm.slug},
                  );
                  await ref
                      .read(akomodasiDetailProvider(widget.slug).notifier)
                      .fetchDetail(widget.slug);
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
                  'See all reviews',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey[200]),
          const SizedBox(height: 8),
          if (preview != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: preview.user.avatar != null
                      ? NetworkImage(preview.user.avatar!)
                      : null,
                  child: preview.user.avatar == null
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preview.user.nama,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _timeAgo(preview.tanggalUlasan),
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(5, (i) {
                    return Icon(
                      i < preview.rating ? Icons.star : Icons.star_border,
                      size: 14,
                      color: const Color(0xFFFFC107),
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              preview.komentar,
              style: const TextStyle(fontSize: 13, height: 1.4),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ],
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

  Widget _buildLocationCard(AkomodasiDetailModel akm) {
    final coords = _extractCoords(akm.linkMaps);

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Location',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Divider(color: Colors.grey[200]),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: Colors.black,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(akm.alamat, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          coords != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      SizedBox(
                        height: 150,
                        child: IgnorePointer(
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(coords.$1, coords.$2),
                              initialZoom: 15,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.none,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.example.tourvisor',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: LatLng(coords.$1, coords.$2),
                                    child: const Icon(
                                      Icons.location_pin,
                                      color: Colors.red,
                                      size: 36,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(onTap: () => _launchUrl(akm.linkMaps)),
                        ),
                      ),
                    ],
                  ),
                )
              : GestureDetector(
                  onTap: () => _launchUrl(akm.linkMaps),
                  child: _mapFallback(akm.linkMaps),
                ),
        ],
      ),
    );
  }

  Widget _mapFallback(String linkMaps) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, size: 36, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              'Tap to open in Maps',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  (double, double)? _extractCoords(String url) {
    try {
      final patterns = [
        RegExp(r'[?&]q=(-?\d+\.?\d*),(-?\d+\.?\d*)'),
        RegExp(r'@(-?\d+\.?\d*),(-?\d+\.?\d*)'),
        RegExp(r'll=(-?\d+\.?\d*),(-?\d+\.?\d*)'),
      ];
      for (final pattern in patterns) {
        final match = pattern.firstMatch(url);
        if (match != null) {
          return (double.parse(match.group(1)!), double.parse(match.group(2)!));
        }
      }
    } catch (_) {}
    return null;
  }

  Widget _buildYouMayLikeCarousel(List<AkomodasiModel> list) {
    if (list.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 280,
          child: PageView.builder(
            controller: _youMayLikeController,
            itemCount: list.length,
            onPageChanged: (i) => setState(() => _youMayLikeIndex = i),
            itemBuilder: (context, index) => _buildAkomodasiCard(list[index]),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(list.length, (index) {
            return GestureDetector(
              onTap: () => _youMayLikeController.animateToPage(
                index,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 6),
                width: _youMayLikeIndex == index ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _youMayLikeIndex == index
                      ? Colors.black
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildAkomodasiCard(AkomodasiModel akm) {
    final fotoUrl = akm.foto.isNotEmpty
        ? _imageUrl(akm.foto.first.filename)
        : null;

    return GestureDetector(
      onTap: () {
        context.pushReplacementNamed(
          'accommodation-detail',
          pathParameters: {'slug': akm.slug},
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
                      top: Radius.circular(16),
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
}
