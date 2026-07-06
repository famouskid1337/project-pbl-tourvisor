import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/destinasi_provider.dart';
import '../../../shared/models/destinasi_model.dart';
import '../../../shared/widgets/sign_in_modal.dart';
import '../../../shared/providers/auth_provider.dart';

class DestinationListScreen extends ConsumerStatefulWidget {
  const DestinationListScreen({super.key});

  @override
  ConsumerState<DestinationListScreen> createState() =>
      _DestinationListScreenState();
}

class _DestinationListScreenState extends ConsumerState<DestinationListScreen> {
  int _currentBannerIndex = 0;
  int _currentCardIndex = 0;

  final PageController _bannerController = PageController();
  final PageController _cardController = PageController();

  Timer? _bannerTimer;
  Timer? _cardTimer;

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _cardTimer?.cancel();
    _bannerController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  void _startBannerAutoSlide(int itemCount) {
    print(
      '🔥 _startBannerAutoSlide called, itemCount: $itemCount, timer null: ${_bannerTimer == null}',
    );
    if (itemCount <= 1 || _bannerTimer != null) return;
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      print(
        '⏰ Timer tick, hasClients: ${_bannerController.hasClients}, currentPage: ${_bannerController.hasClients ? _bannerController.page : "N/A"}',
      );
      if (!_bannerController.hasClients) return;
      int nextPage = (_bannerController.page?.round() ?? 0) + 1;
      if (nextPage >= itemCount) nextPage = 0;
      print('➡️ Moving to page: $nextPage');
      _bannerController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  void _startCardAutoSlide(int itemCount) {
    if (itemCount <= 1 || _cardTimer != null) return;
    _cardTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!_cardController.hasClients) return;
      int nextPage = (_cardController.page?.round() ?? 0) + 1;
      if (nextPage >= itemCount) nextPage = 0;
      _cardController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(destinasiListProvider);

    ref.listen(destinasiListProvider, (previous, next) {
      if (_bannerTimer == null && next.destinations.isNotEmpty) {
        _startBannerAutoSlide(next.destinations.length);
      }
      if (_cardTimer == null && next.destinations.isNotEmpty) {
        _startCardAutoSlide(next.destinations.length);
      }
    });

    if (_bannerTimer == null && state.destinations.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _bannerTimer == null) {
          _startBannerAutoSlide(state.destinations.length);
        }
        if (mounted && _cardTimer == null) {
          _startCardAutoSlide(state.destinations.length);
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomNav(),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : state.error != null
          ? Center(child: Text('Error: ${state.error}'))
          : _buildBody(state.destinations),
    );
  }

  Widget _buildBody(List<DestinasiModel> destinations) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'Destinations',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              _buildBannerCarousel(destinations),
              const SizedBox(height: 32),
              const Text(
                'Explore Destinations',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose your destination to see the accommodations available there.',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              _buildDestinationCardCarousel(destinations),
              const SizedBox(height: 32),
            ],
          ),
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
              return ClipRRect(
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
                  ],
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

  Widget _buildDestinationCardCarousel(List<DestinasiModel> destinations) {
    if (destinations.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 360,
          child: PageView.builder(
            controller: _cardController,
            itemCount: destinations.length,
            onPageChanged: (i) => setState(() => _currentCardIndex = i),
            itemBuilder: (context, index) {
              return _buildDestinationCard(destinations[index]);
            },
          ),
        ),
        const SizedBox(height: 8),
        _buildDotIndicator(
          destinations.length,
          _currentCardIndex,
          _cardController,
        ),
      ],
    );
  }

  Widget _buildDestinationCard(DestinasiModel dest) {
    return Container(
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
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: Image.network(
              'http://10.0.2.2:8000/assets/images/destinasi/${dest.heroImage}',
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 160,
                color: Colors.grey[200],
                child: const Icon(Icons.image, size: 48, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dest.desa,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dest.deskripsi ?? '',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.pushNamed(
                    'destination-detail',
                    pathParameters: {'slug': dest.slug},
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'See Details',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
            padding: const EdgeInsets.all(6), // memperbesar area tap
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
              _buildNavItem(
                Icons.home_outlined,
                'Home',
                false,
                onTap: () => context.goNamed('home'),
              ),
              _buildNavItem(Icons.location_on, 'Destinations', true),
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
