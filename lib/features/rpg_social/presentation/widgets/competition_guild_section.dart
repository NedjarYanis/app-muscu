import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/rpg_social_controller.dart';
import '../../domain/dots_engine.dart';
import '../../domain/rpg_models.dart';

/// Competition podium (DOTS vs Raw Weight), solo & guild quests (50 t/week),
/// live `isAtGym` badges, and paginated `activity_feed`.
class CompetitionGuildSection extends ConsumerWidget {
  const CompetitionGuildSection({
    super.key,
    required this.quests,
    required this.currentUid,
  });

  final List<RpgQuest> quests;
  final String currentUid;

  Future<void> _showCreateGuildDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _CreateGuildDialog(),
    );
  }

  Future<void> _showJoinGuildDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _JoinGuildDialog(),
    );
  }

  Future<void> _generateAndCopyInvite(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final res = await ref
        .read(socialGuildControllerProvider.notifier)
        .generateInviteCode();
    if (!context.mounted) return;
    if (res.token != null) {
      await Clipboard.setData(ClipboardData(text: res.token!));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Code copié (valide 24h, usage unique) : ${res.token}',
            ),
          ),
        );
      }
    } else if (res.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.error!)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final social = ref.watch(socialGuildControllerProvider);
    final notifier = ref.read(socialGuildControllerProvider.notifier);
    final sorted = social.sortedMembers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Quests card (solo + 50-ton guild quest)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quêtes actives', style: textTheme.titleLarge),
              const SizedBox(height: 14),
              for (var i = 0; i < quests.length; i++) ...[
                _QuestTile(quest: quests[i]),
                if (i != quests.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Guild & Podium card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      social.activeGuild?.name ?? 'Podium & Guilde',
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Actualiser le podium',
                    constraints: const BoxConstraints(
                      minWidth: AppTokens.minTouchTarget,
                      minHeight: AppTokens.minTouchTarget,
                    ),
                    onPressed: social.isLoading
                        ? null
                        : () => notifier.load(forceRefresh: true),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (social.activeGuild == null) ...[
                Text(
                  'Crée ou rejoins une guilde pour comparer tes scores DOTS, partager le statut « À la salle » et relever le défi des 50 tonnes.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showCreateGuildDialog(context, ref),
                        child: const Text('Créer'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(
                            double.infinity,
                            AppTokens.primaryCtaHeight,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => _showJoinGuildDialog(context, ref),
                        child: const Text('Rejoindre'),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // DOTS vs Raw Weight segmented toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ToggleSegment(
                          label: 'Force Relative (DOTS)',
                          selected: social.sortMode == LeaderboardSortMode.dots,
                          onTap: () =>
                              notifier.setSortMode(LeaderboardSortMode.dots),
                        ),
                      ),
                      Expanded(
                        child: _ToggleSegment(
                          label: 'Poids brut',
                          selected:
                              social.sortMode == LeaderboardSortMode.rawWeight,
                          onTap: () => notifier.setSortMode(
                            LeaderboardSortMode.rawWeight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < sorted.length; i++) ...[
                  _PodiumRow(
                    rank: i + 1,
                    member: sorted[i],
                    sortMode: social.sortMode,
                    isSelf: sorted[i].uid == currentUid,
                  ),
                  if (i != sorted.length - 1) const Divider(height: 16),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (social.activeGuild!.ownerUid == currentUid)
                      ActionChip(
                        avatar: const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 18,
                        ),
                        label: const Text('Inviter un ami (24h)'),
                        onPressed: () => _generateAndCopyInvite(context, ref),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.key_rounded, size: 18),
                      label: const Text('Rejoindre autre'),
                      onPressed: () => _showJoinGuildDialog(context, ref),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Activity Feed card (paginated, zero permanent listener)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Fil d\'activité', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              if (social.feedItems.isEmpty)
                Text(
                  'Tes nouveaux PR et passages de niveaux apparaîtront ici.',
                  style: textTheme.bodySmall,
                )
              else ...[
                for (var i = 0; i < social.feedItems.length; i++) ...[
                  _FeedRow(event: social.feedItems[i]),
                  if (i != social.feedItems.length - 1)
                    const Divider(height: 16),
                ],
                if (social.hasMoreFeed) ...[
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: social.isLoadingMore
                          ? null
                          : notifier.loadMoreFeed,
                      child: Text(
                        social.isLoadingMore ? 'Chargement...' : 'Charger plus',
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.surfaceCard : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.inkPrimary : AppColors.inkSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PodiumRow extends StatelessWidget {
  const _PodiumRow({
    required this.rank,
    required this.member,
    required this.sortMode,
    required this.isSelf,
  });

  final int rank;
  final GuildMemberSnapshot member;
  final LeaderboardSortMode sortMode;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final atGym = member.isCurrentlyAtGym();
    final scoreLabel = sortMode == LeaderboardSortMode.dots
        ? '${DotsEngine.formatDotsFr(member.dotsScore)} DOTS'
        : '${member.totalBig3Kg.round()} kg';

    return MergeSemantics(
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#$rank',
              style: AppTypography.numeric(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: rank == 1
                    ? AppColors.accentActionText
                    : AppColors.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${member.displayName}${isSelf ? ' (toi)' : ''}',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: isSelf
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (atGym) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.semanticFeelSoft,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusPill,
                          ),
                        ),
                        child: const Text(
                          'À la salle',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.semanticFeelText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  'Note ${member.overallRating} · S/B/D ${member.squatKg.round()}/${member.benchKg.round()}/${member.deadliftKg.round()}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            scoreLabel,
            style: AppTypography.numeric(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestTile extends StatelessWidget {
  const _QuestTile({required this.quest});

  final RpgQuest quest;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = quest.targetValue > 0
        ? (quest.currentValue / quest.targetValue).clamp(0.0, 1.0)
        : 0.0;
    final isGuild = quest.scope == 'weekly_guild';

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: quest.completed
              ? AppColors.semanticFeelSoft
              : (isGuild ? AppColors.accentActionSoft : AppColors.surfacePill),
          borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  quest.completed
                      ? Icons.check_circle_rounded
                      : (isGuild ? Icons.groups_rounded : Icons.flag_rounded),
                  size: 18,
                  color: quest.completed
                      ? AppColors.semanticFeelText
                      : (isGuild
                            ? AppColors.accentActionText
                            : AppColors.inkPrimary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    quest.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '+${quest.xpReward} XP',
                  style: AppTypography.numeric(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: quest.completed
                        ? AppColors.semanticFeelText
                        : AppColors.accentActionText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(quest.description, style: textTheme.bodySmall),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation<Color>(
                  quest.completed
                      ? AppColors.semanticFeelText
                      : (isGuild
                            ? AppColors.accentActionText
                            : AppColors.inkPrimary),
                ),
                semanticsLabel: 'Progression ${quest.title}',
                semanticsValue: '${(progress * 100).round()}',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${quest.currentValue.round()} / ${quest.targetValue.round()} ${quest.unitLabel}',
              style: AppTypography.numeric(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedRow extends StatelessWidget {
  const _FeedRow({required this.event});

  final ActivityFeedEvent event;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (icon, bg, fg) = switch (event.type) {
      'personal_record' => (
        Icons.emoji_events_rounded,
        AppColors.accentActionSoft,
        AppColors.accentActionText,
      ),
      'level_up' => (
        Icons.arrow_upward_rounded,
        AppColors.semanticAlignSoft,
        AppColors.semanticAlignText,
      ),
      'quest_completed' => (
        Icons.verified_rounded,
        AppColors.semanticFeelSoft,
        AppColors.semanticFeelText,
      ),
      _ => (
        Icons.fitness_center_rounded,
        AppColors.surfacePill,
        AppColors.inkPrimary,
      ),
    };

    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: textTheme.titleSmall),
                Text(
                  '${event.authorName} · ${event.subtitle}',
                  style: textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (event.valueLabel != null && event.valueLabel!.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              event.valueLabel!,
              style: AppTypography.numeric(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreateGuildDialog extends ConsumerStatefulWidget {
  const _CreateGuildDialog();

  @override
  ConsumerState<_CreateGuildDialog> createState() => _CreateGuildDialogState();
}

class _CreateGuildDialogState extends ConsumerState<_CreateGuildDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Créer une guilde'),
      content: TextField(
        controller: _controller,
        maxLength: 40,
        decoration: InputDecoration(
          labelText: 'Nom de la guilde',
          hintText: 'Ex : Titanium Crew',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(110, AppTokens.minTouchTarget),
          ),
          onPressed: () async {
            final err = await ref
                .read(socialGuildControllerProvider.notifier)
                .createGuild(_controller.text);
            if (!mounted) return;
            if (err != null) {
              setState(() => _error = err);
              return;
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Créer'),
        ),
      ],
    );
  }
}

class _JoinGuildDialog extends ConsumerStatefulWidget {
  const _JoinGuildDialog();

  @override
  ConsumerState<_JoinGuildDialog> createState() => _JoinGuildDialogState();
}

class _JoinGuildDialogState extends ConsumerState<_JoinGuildDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rejoindre par code'),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Code d\'invitation (22 car.)',
          hintText: 'Colle le code reçu',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(110, AppTokens.minTouchTarget),
          ),
          onPressed: () async {
            final err = await ref
                .read(socialGuildControllerProvider.notifier)
                .joinByInviteCode(_controller.text);
            if (!mounted) return;
            if (err != null) {
              setState(() => _error = err);
              return;
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Rejoindre'),
        ),
      ],
    );
  }
}
