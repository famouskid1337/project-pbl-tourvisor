import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/home_provider.dart';
import '../../../shared/models/akomodasi_model.dart';
import '../../../shared/models/destinasi_model.dart';
import 'dart:async';
import '../../../shared/widgets/sign_in_modal.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/favorite_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentBannerIndex = 0;
  int _currentYouMightLikeIndex = 0;
  int _currentHighestRatingIndex = 0;
  int _currentDestinationIndex = 0;

  final PageController _bannerController = PageController();
  final PageController _youMightLikeController = PageController();
  final PageController _highestRatingController = PageController();
  final PageController _destinationController = PageController();

  Timer? _bannerTimer;
  Timer? _youMightLikeTimer;
  Timer? _highestRatingTimer;
  Timer? _destinationTimer;

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _youMightLikeTimer?.cancel();
    _highestRatingTimer?.cancel();
    _destinationTimer?.cancel();
    _bannerController.dispose();
    _youMightLikeController.dispose();
    _highestRatingController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _startAutoSlide(
    PageController controller,
    int itemCount,
    Timer? Function() getTimer,
    void Function(Timer) setTimer,
    void Function(int) onIndexChanged,
  ) {
    if (itemCount <= 1) return;
    final timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!controller.hasClients) return;
      int nextPage = (controller.page?.round() ?? 0) + 1;
      if (nextPage >= itemCount) nextPage = 0;
      controller.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
    setTimer(timer);
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomNav(),
      body: homeState.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : homeState.error != null
          ? Center(child: Text('Error: ${homeState.error}'))
          : _buildBody(homeState),
    );
  }

  Widget _buildBody(HomeState state) {
    // Start auto-slide setelah data tersedia (hanya sekali)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_bannerTimer == null && state.destinations.isNotEmpty) {
        _startAutoSlide(
          _bannerController,
          state.destinations.length,
          () => _bannerTimer,
          (t) => _bannerTimer = t,
          (i) => setState(() => _currentBannerIndex = i),
        );
        _startAutoSlide(
          _destinationController,
          state.destinations.length,
          () => _destinationTimer,
          (t) => _destinationTimer = t,
          (i) => setState(() => _currentDestinationIndex = i),
        );
      }
      if (_youMightLikeTimer == null && state.youMightLike.isNotEmpty) {
        _startAutoSlide(
          _youMightLikeController,
          state.youMightLike.length,
          () => _youMightLikeTimer,
          (t) => _youMightLikeTimer = t,
          (i) => setState(() => _currentYouMightLikeIndex = i),
        );
      }
      if (_highestRatingTimer == null && state.highestRating.isNotEmpty) {
        _startAutoSlide(
          _highestRatingController,
          state.highestRating.length,
          () => _highestRatingTimer,
          (t) => _highestRatingTimer = t,
          (i) => setState(() => _currentHighestRatingIndex = i),
        );
      }
    });

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildHeader(),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 24),
              _buildSection(
                title: 'You might like these',
                subtitle: "Whatever you're into, we've got it.",
                child: _buildAkomodasiCarousel(
                  state.youMightLike,
                  _currentYouMightLikeIndex,
                  _youMightLikeController,
                  (index) => setState(() => _currentYouMightLikeIndex = index),
                ),
              ),
              const SizedBox(height: 32),
              _buildSection(
                title: 'Highest rating',
                subtitle: 'Trusted by travelers, loved by everyone.',
                child: _buildAkomodasiCarousel(
                  state.highestRating,
                  _currentHighestRatingIndex,
                  _highestRatingController,
                  (index) => setState(() => _currentHighestRatingIndex = index),
                ),
              ),
              const SizedBox(height: 32),
              _buildExploreDestinations(state.destinations),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Text(
      'Stay somewhere great',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => context.pushNamed('search'),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(Icons.search, color: Colors.grey[500], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Hotel name or destination',
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerCarousel(List<DestinasiModel> destinations) {
    if (destinations.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _bannerController,
            itemCount: destinations.length,
            onPageChanged: (i) => setState(() => _currentBannerIndex = i),
            itemBuilder: (context, index) {
              final dest = destinations[index];
              return GestureDetector(
                onTap: () => context.pushNamed(
                  'destination-detail',
                  pathParameters: {'slug': dest.slug},
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        'http://10.0.2.2:8000/assets/images/destinasi/${dest.heroImage}',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.image,
                            size: 48,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.5),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: Text(
                          dest.desa,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        _buildDotIndicator(
          destinations.length,
          _currentBannerIndex,
          _bannerController,
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _buildAkomodasiCarousel(
    List<AkomodasiModel> list,
    int currentIndex,
    PageController controller,
    Function(int) onPageChanged,
  ) {
    if (list.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 280,
          child: PageView.builder(
            controller: controller,
            itemCount: list.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              return _buildAkomodasiCard(list[index]);
            },
          ),
        ),
        const SizedBox(height: 8),
       _buildDotIndicator(list.length, currentIndex, controller),
      ],
    );
  }

  Widget _buildAkomodasiCard(AkomodasiModel akm) {
    final fotoUrl = akm.foto.isNotEmpty
        ? 'http://10.0.2.2:8000/assets/${akm.foto.first.filename}'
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
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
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
                  // Favorite button
                  Positioned(
                    top: 12,
                    right: 12,
                    child: FavoriteButton(idAkomodasi: akm.id),
                  ),
                ],
              ),
            ),
            // Info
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
                            ? '${akm.avgRating!.toStringAsFixed(1)} (${akm.totalReviews} reviews)'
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

  Widget _buildExploreDestinations(List<DestinasiModel> destinations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explore destinations',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Uncover unique places and stories across Badung Regency.',
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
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
        Column(
          children: [
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _destinationController,
                itemCount: destinations.length,
                onPageChanged: (i) =>
                    setState(() => _currentDestinationIndex = i),
                itemBuilder: (context, index) {
                  final dest = destinations[index];
                  return GestureDetector(
                    onTap: () => context.pushNamed(
                      'destination-detail',
                      pathParameters: {'slug': dest.slug},
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            'http://10.0.2.2:8000/assets/images/destinasi/${dest.heroImage}',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.image,
                                size: 48,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.5),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 16,
                            child: Text(
                              dest.desa,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            _buildDotIndicator(
              destinations.length,
              _currentDestinationIndex,
              _destinationController,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDotIndicator(
    int count,
    int currentIndex,
    PageController controller,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return GestureDetector(
          onTap: () {
            controller.animateToPage(
              index,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 6),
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

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', true),
              _buildNavItem(
                Icons.location_on_outlined,
                'Destinations',
                false,
                onTap: () => context.pushNamed('destinations'),
              ),
              _buildNavItem(
                Icons.search,
                'Search',
                false,
                onTap: () => context.pushNamed('search'),
              ),
              _buildNavItem(
                Icons.person_outline,
                'Account',
                false,
                onTap: () {
                  final isLoggedIn = ref.read(authProvider).isLoggedIn;
                  if (isLoggedIn) {
                    context.pushNamed(
                      'account',
                    ); 
                  } else {
                    showSignInModal(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.black : Colors.grey[400],
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? Colors.black : Colors.grey[400],
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
