import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../domain/entities/review_entity.dart';
import '../providers/review_provider.dart';

class PerformancePage extends ConsumerWidget {
  const PerformancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(reviewsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Performance'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load reviews',
            subtitle: '$e',
          ),
          data: (reviews) {
            if (reviews.isEmpty) {
              return const AppEmptyState(
                icon: Icons.trending_up_rounded,
                title: 'No reviews yet',
                subtitle:
                    'Performance cycles, ratings and goals will be tracked here.',
              );
            }
            final avg = reviews.where((r) => r.rating > 0).isEmpty
                ? 0.0
                : reviews
                          .where((r) => r.rating > 0)
                          .map((r) => r.rating)
                          .reduce((a, b) => a + b) /
                      reviews.where((r) => r.rating > 0).length;
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              itemCount: reviews.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return _PerfHeader(
                    cycles: reviews.length,
                    avgRating: avg,
                    completed: reviews
                        .where((r) => r.status == 'completed')
                        .length,
                  );
                }
                return _ReviewCard(review: reviews[i - 1]);
              },
            );
          },
        ),
      ),
    );
  }
}

class _PerfHeader extends StatelessWidget {
  final int cycles;
  final double avgRating;
  final int completed;
  const _PerfHeader({
    required this.cycles,
    required this.avgRating,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: LinearGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.22),
          AppColors.secondary.withValues(alpha: 0.08),
        ],
      ),
      child: Row(
        children: [
          _Metric(value: '$cycles', label: 'Cycles'),
          _divider(),
          _Metric(value: avgRating.toStringAsFixed(1), label: 'Avg rating'),
          _divider(),
          _Metric(value: '$completed', label: 'Completed'),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 34,
    color: Colors.white.withValues(alpha: 0.15),
  );
}

class _Metric extends StatelessWidget {
  final String value;
  final String label;
  const _Metric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewEntity review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.employeeName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${review.period}  ·  Reviewer: ${review.reviewerName.isEmpty ? "—" : review.reviewerName}',
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: _statusLabel(review.status),
                type: _statusType(review.status),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Stars(rating: review.rating),
          if (review.goals.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Goals',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            for (final g in review.goals) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            g.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          '${g.progress}%',
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: g.progress / 100,
                        minHeight: 6,
                        backgroundColor: AppColors.surface,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          if (review.strengths.isNotEmpty) ...[
            const SizedBox(height: 6),
            _Note(
              icon: Icons.thumb_up_alt_outlined,
              color: AppColors.success,
              label: 'Strengths',
              text: review.strengths,
            ),
          ],
          if (review.focus.isNotEmpty) ...[
            const SizedBox(height: 10),
            _Note(
              icon: Icons.flag_outlined,
              color: AppColors.warning,
              label: 'Focus areas',
              text: review.focus,
            ),
          ],
        ],
      ),
    );
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'completed':
        return 'COMPLETED';
      case 'draft':
        return 'DRAFT';
      default:
        return 'IN PROGRESS';
    }
  }

  StatusType _statusType(String s) {
    switch (s) {
      case 'completed':
        return StatusType.success;
      case 'draft':
        return StatusType.neutral;
      default:
        return StatusType.info;
    }
  }
}

class _Stars extends StatelessWidget {
  final double rating;
  const _Stars({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : (rating >= i - 0.5
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded),
            color: AppColors.accentAmber,
            size: 22,
          ),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String text;
  const _Note({
    required this.icon,
    required this.color,
    required this.label,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, height: 1.45),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: text,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
