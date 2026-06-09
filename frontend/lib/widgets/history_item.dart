import 'package:flutter/material.dart';
import 'package:frontend/models/translation.dart';
import 'package:intl/intl.dart';

class HistoryItem extends StatelessWidget {
  final TranslationHistory translation;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const HistoryItem({
    super.key,
    required this.translation,
    required this.onToggleFavorite,
    required this.onCopy,
    required this.onDelete,
  });

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOf = DateTime(date.year, date.month, date.day);
    final difference = today.difference(dateOf).inDays;

    if (difference == 0) {
      return 'Today, ${DateFormat('HH:mm').format(date)}';
    } else if (difference == 1) {
      return 'Yesterday, ${DateFormat('HH:mm').format(date)}';
    } else if (difference < 7) {
      return DateFormat('MMM d, HH:mm').format(date);
    } else {
      return DateFormat('MMM d, HH:mm').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                translation.sourceLanguage,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                translation.targetLanguage,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                _formatDate(translation.timestamp),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onToggleFavorite,
                child: Icon(
                  translation.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 20,
                  color: translation.isFavorite
                      ? const Color(0xFF2974FF)
                      : Colors.grey.shade400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            translation.sourceText,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            translation.targetText,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF2974FF),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _HistoryActionIcon(icon: Icons.copy_rounded, onTap: onCopy),
              const SizedBox(width: 20),
              _HistoryActionIcon(icon: Icons.volume_up_rounded, onTap: () {}),
              const Spacer(),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HistoryActionIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: Colors.grey.shade600),
      ),
    );
  }
}
