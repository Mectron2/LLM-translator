import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TranslationResult extends StatelessWidget {
  final String translatedText;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  const TranslationResult({
    super.key,
    required this.translatedText,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  Future<void> _copyToClipboard(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: translatedText));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Translation copied')));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Text(
                translatedText,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.45,
                  color: Colors.black87,
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(
                      Icons.volume_up_rounded,
                      size: 16,
                      color: Color(0xFF2974FF),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ActionItem(
                icon: Icons.copy_rounded,
                label: 'Copy',
                onTap: () => _copyToClipboard(context),
              ),
              _ActionItem(
                icon: Icons.volume_up_rounded,
                label: 'Listen',
                onTap: () {},
              ),
              _ActionItem(
                icon: isFavorite
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                label: 'Favorite',
                onTap: onToggleFavorite ?? () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF2974FF)),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}
