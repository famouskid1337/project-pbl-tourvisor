import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/favorite/providers/favorite_provider.dart';
import '../providers/auth_provider.dart';
import 'sign_in_modal.dart';

class FavoriteButton extends ConsumerWidget {
  final int idAkomodasi;

  const FavoriteButton({super.key, required this.idAkomodasi});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref
        .watch(favoriteProvider)
        .favorites
        .any((f) => f.idAkomodasi == idAkomodasi);

    return GestureDetector(
      onTap: () async {
        final isLoggedIn = ref.read(authProvider).isLoggedIn;
        if (!isLoggedIn) {
          showSignInModal(context);
          return;
        }
        await ref.read(favoriteProvider.notifier).toggle(idAkomodasi);
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isFav ? Colors.red : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          size: 18,
          color: isFav ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}
