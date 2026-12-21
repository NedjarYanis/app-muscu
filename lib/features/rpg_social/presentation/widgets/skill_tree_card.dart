import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../stats_3d/domain/models/muscle_group.dart';
import '../../domain/rpg_engine.dart';
import '../../domain/rpg_models.dart';

/// Filterable muscle Skill Tree card faithful to `docs/stitch/v2_05_profile_rpg.png`.
class SkillTreeCard extends StatefulWidget {
  const SkillTreeCard({super.key, required this.nodes});

  final List<MuscleSkillNode> nodes;

  @override
  State<SkillTreeCard> createState() => _SkillTreeCardState();
}

class _SkillTreeCardState extends State<SkillTreeCard> {
  SkillTreeFilter _filter = SkillTreeFilter.all;

  (Color bg, Color fg) _tierPillColors(String tierKey) => switch (tierKey) {
    'silver' => (AppColors.surfacePill, AppColors.inkPrimary),
    'gold' => (AppColors.semanticStrainSoft, AppColors.semanticStrainText),
    'diamond' => (AppColors.semanticAlignSoft, AppColors.semanticAlignText),
    'mythic' => (AppColors.accentActionSoft, AppColors.accentActionText),
    _ => (const Color(0xFFF6EDE4), const Color(0xFF8A4B12)),
  };

  Color _tierDotColor(String tierKey) => switch (tierKey) {
    'silver' => AppColors.inkSecondary,
    'gold' => AppColors.semanticStrainText,
    'diamond' => AppColors.semanticAlign,
    'mythic' => AppColors.accentActionText,
    _ => const Color(0xFF8A4B12),
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = widget.nodes.where((node) {
      final group = MuscleGroup.fromKey(node.materialKey);
      if (group == null) return _filter == SkillTreeFilter.all;
      return _filter.matches(group);
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Arbre de compétences', style: textTheme.titleLarge),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in SkillTreeFilter.values) ...[
                  _FilterPill(
                    label: filter.labelFr,
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
                  if (filter != SkillTreeFilter.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < filtered.length; i++) ...[
            _SkillNodeRow(
              node: filtered[i],
              isLast: i == filtered.length - 1,
              accentColor: _tierDotColor(filtered[i].tierKey),
              pillColors: _tierPillColors(filtered[i].tierKey),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
      excludeSemantics: true,
      label: 'Filtrer $label',
      child: Material(
        color: selected ? AppColors.inkPrimary : AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
              minWidth: 56,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkillNodeRow extends StatelessWidget {
  const _SkillNodeRow({
    required this.node,
    required this.isLast,
    required this.accentColor,
    required this.pillColors,
  });

  final MuscleSkillNode node;
  final bool isLast;
  final Color accentColor;
  final (Color bg, Color fg) pillColors;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final pct = (node.progress * 100).round();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: node.xp > 0
                        ? accentColor.withValues(alpha: 0.14)
                        : AppColors.surfacePill,
                    border: Border.all(
                      color: node.xp > 0
                          ? accentColor
                          : AppColors.borderHairline,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    node.xp > 0 ? Icons.check_rounded : Icons.circle,
                    size: node.xp > 0 ? 14 : 7,
                    color: node.xp > 0 ? accentColor : AppColors.inkMuted,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.borderHairline,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${node.labelFr} · ${node.tierLabelFr} (Nv. ${node.level})',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ExcludeSemantics(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: pillColors.$1,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusPill,
                            ),
                          ),
                          child: Text(
                            node.tierLabelFr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: pillColors.$2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${node.nextMilestoneLabel} · $pct%',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    child: LinearProgressIndicator(
                      value: node.progress.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: AppColors.surfacePill,
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      semanticsLabel: 'Progression ${node.labelFr}',
                      semanticsValue: '$pct',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${node.xp} XP',
                    style: AppTypography.numeric(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.inkMutedText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
