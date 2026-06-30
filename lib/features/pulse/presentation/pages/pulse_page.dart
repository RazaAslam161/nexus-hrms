import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/pulse_entity.dart';
import '../providers/pulse_provider.dart';

class PulsePage extends ConsumerWidget {
  const PulsePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canPost =
        user != null && (user.can('pulse.respond') || user.can('pulse.manage'));
    final async = ref.watch(pulseProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Pulse'),
        centerTitle: false,
      ),
      floatingActionButton: canPost
          ? FloatingActionButton.extended(
              onPressed: () => _giveRecognition(context, ref),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Give kudos'),
            )
          : null,
      body: AppBackground(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load Pulse',
            subtitle: '$e',
          ),
          data: (entries) {
            if (entries.isEmpty) {
              return const AppEmptyState(
                icon: Icons.auto_awesome_rounded,
                title: 'No recognition yet',
                subtitle:
                    'Celebrate teammates who go above and beyond. Kudos will appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: entries.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                if (i == 0) return _PulseHeader(count: entries.length);
                final entry = entries[i - 1];
                return _PulseCard(
                  entry: entry,
                  uid: user?.uid ?? '',
                  onLike: () =>
                      ref.read(pulseActionProvider.notifier).toggleLike(entry),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _giveRecognition(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    String value = kPulseValues.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Give recognition'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Recipient',
                    hintText: 'e.g. Ayesha Khan',
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: value,
                  decoration: const InputDecoration(labelText: 'Core value'),
                  items: [
                    for (final v in kPulseValues)
                      DropdownMenuItem(value: v, child: Text(v)),
                  ],
                  onChanged: (v) => setLocal(() => value = v ?? value),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    hintText: 'What did they do brilliantly?',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                ref
                    .read(pulseActionProvider.notifier)
                    .give(
                      toName: nameCtrl.text,
                      value: value,
                      message: msgCtrl.text,
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseHeader extends StatelessWidget {
  final int count;
  const _PulseHeader({required this.count});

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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Culture in motion',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count recognitions shared across the team',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseCard extends StatelessWidget {
  final PulseEntity entry;
  final String uid;
  final VoidCallback onLike;

  const _PulseCard({
    required this.entry,
    required this.uid,
    required this.onLike,
  });

  Color get _valueColor {
    switch (entry.value) {
      case 'Innovation':
        return AppColors.accentCyan;
      case 'Ownership':
        return AppColors.warning;
      case 'Customer First':
        return AppColors.success;
      case 'Excellence':
        return AppColors.accentAmber;
      default:
        return AppColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final liked = entry.likedByMe(uid);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                child: Text(
                  _initials(entry.fromName),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 13.5, height: 1.4),
                    children: [
                      TextSpan(
                        text: entry.fromName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text: ' recognised ',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      TextSpan(
                        text: entry.toName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _valueColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _valueColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, size: 14, color: _valueColor),
                const SizedBox(width: 5),
                Text(
                  entry.value,
                  style: TextStyle(
                    color: _valueColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (entry.message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '"${entry.message}"',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onLike,
              style: TextButton.styleFrom(
                foregroundColor: liked
                    ? AppColors.error
                    : AppColors.textTertiary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: Icon(
                liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 18,
              ),
              label: Text('${entry.likes}'),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
