import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/sign_in_modal.dart';
import '../../../shared/services/auth_service.dart';
import '../providers/my_reviews_provider.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final String slug;
  final int? reviewId; // ← tambah
  final double? initialRating; // ← tambah
  final String? initialComment; // ← tambah
  final List<String> existingPhotos;

  const ReviewScreen({
    super.key,
    required this.slug,
    this.reviewId, // ← tambah
    this.initialRating, // ← tambah
    this.initialComment, // ← tambah
    this.existingPhotos = const [],
  });

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialRating != null) _rating = widget.initialRating!;
    if (widget.initialComment != null) {
      _commentController.text = widget.initialComment!;
    }
    _existingPhotos = List.from(widget.existingPhotos);
  }
  double _rating = 0;
  final _commentController = TextEditingController();
  final List<File> _photos = [];
  bool _isSubmitting = false;
  String? _error;
  late List<String> _existingPhotos;

  final _picker = ImagePicker();
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    if (_photos.length >= 4) {
      _showSnackbar('Maximum 4 photos allowed');
      return;
    }

    final remaining = 4 - _photos.length;
    final picked = await _picker.pickMultiImage(imageQuality: 85);

    if (picked.isEmpty) return;

    final toAdd = picked.take(remaining).toList();
    final List<File> valid = [];

    for (final xfile in toAdd) {
      final file = File(xfile.path);
      final size = await file.length();
      if (size > 5 * 1024 * 1024) {
        _showSnackbar('${xfile.name} exceeds 5MB limit');
        continue;
      }
      valid.add(file);
    }

    setState(() => _photos.addAll(valid));
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    // Cek login
    final isLoggedIn = ref.read(authProvider).isLoggedIn;
    if (!isLoggedIn) {
      showSignInModal(context);
      return;
    }

    // Validasi
    if (_rating == 0) {
      setState(() => _error = 'Please select a rating');
      return;
    }
    if (_commentController.text.trim().isEmpty) {
      setState(() => _error = 'Please write your review');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final token = await AuthService.getToken();
      final formData = FormData.fromMap({
        'rating': _rating.toInt(),
        'komentar': _commentController.text.trim(),
        if (widget.reviewId != null) 'review_id': widget.reviewId,
        // Foto yang dihapus user
        if (widget.existingPhotos.isNotEmpty)
          'deleted_photos': widget.existingPhotos
              .where((p) => !_existingPhotos.contains(p))
              .join(','),
        if (_photos.isNotEmpty)
          'photos[]': await Future.wait(
            _photos.map(
              (f) async => await MultipartFile.fromFile(
                f.path,
                filename: f.path.split('/').last,
              ),
            ),
          ),
      });

      print(
        'DELETED PHOTOS: ${widget.existingPhotos.where((p) => !_existingPhotos.contains(p)).join(',')}',
      );
      print('EXISTING PHOTOS: $_existingPhotos');
      print('ORIGINAL PHOTOS: ${widget.existingPhotos}');
      await _dio.post(
        '/accommodations/${widget.slug}/reviews',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (mounted) {
        _showSnackbar('Review submitted successfully!');
        context.pop();
        ref.invalidate(myReviewsProvider);
      }
    } catch (e) {
      setState(() => _error = 'Failed to submit review. Please try again.');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Close button
              GestureDetector(
                onTap: () => context.pop(),
                child: const Icon(Icons.close, size: 24, color: Colors.black),
              ),
              const SizedBox(height: 24),

              // Title
              const Text(
                'Tell us, how was\nyour stay?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 24),

              // Form card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[200]!),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rating
                    const Text(
                      'How would you rate your experience?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RatingBar.builder(
                      initialRating: _rating,
                      minRating: 1,
                      allowHalfRating: false,
                      itemCount: 5,
                      itemSize: 36,
                      unratedColor: Colors.grey[300],
                      itemBuilder: (context, _) =>
                          const Icon(Icons.star, color: Color(0xFFFFC107)),
                      onRatingUpdate: (r) => setState(() => _rating = r),
                    ),
                    const SizedBox(height: 20),

                    // Comment
                    const Text(
                      'Write your review',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _commentController,
                        maxLines: 5,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          hintText: 'Share your experience...',
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(12),
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Photos
                    const Text(
                      'Add some photos',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Text(
                      '*Optional',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),

                    // Foto lama dari server
                    if (_existingPhotos.isNotEmpty) ...[
                      SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _existingPhotos.length,
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      'http://10.0.2.2:8000/storage/${_existingPhotos[index]}',
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 10,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _existingPhotos.removeAt(index),
                                    ),
                                    child: Container(
                                      width: 20,
                                      height: 20,
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Photo grid / picker
                    if (_photos.isEmpty)
                      GestureDetector(
                        onTap: _pickPhotos,
                        child: Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 32,
                                color: Colors.grey[500],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Click to add photos',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                            itemCount: _photos.length < 4
                                ? _photos.length + 1
                                : _photos.length,
                            itemBuilder: (context, index) {
                              if (index == _photos.length &&
                                  _photos.length < 4) {
                                // Add more button
                                return GestureDetector(
                                  onTap: _pickPhotos,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                );
                              }
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      _photos[index],
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: GestureDetector(
                                      onTap: () => _removePhoto(index),
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),

                    // Error
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(fontSize: 12, color: Colors.red[600]),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Continue',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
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
                onTap: () => context.pushNamed('account'),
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
