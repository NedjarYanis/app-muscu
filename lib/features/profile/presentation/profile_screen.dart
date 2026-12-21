import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/data/auth_repository.dart';
import '../../rpg_social/application/rpg_social_controller.dart';
import '../../rpg_social/domain/dots_engine.dart';
import '../../rpg_social/domain/rpg_engine.dart';
import '../../rpg_social/domain/rpg_models.dart';
import '../../rpg_social/presentation/widgets/competition_guild_section.dart';
import '../../rpg_social/presentation/widgets/skill_tree_card.dart';
import '../../rpg_social/presentation/widgets/titanium_pr_card.dart';
import 'widgets/profile_settings_sheet.dart';

enum _ProfileSectionTab { skills, guild }

/// Profile RPG, Apple Titanium PR Card & Social Podium screen faithful to
/// `docs/stitch/v2_05_profile_rpg.png` and `DESIGN.md` V2 (Apple Kinetic).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _cardRepaintKey = GlobalKey();
  _ProfileSectionTab _activeTab = _ProfileSectionTab.skills;
  bool _sharing = false;

  String _formatSpacedInt(int value) {
    final raw = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final posFromEnd = raw.length - i;
      buffer.write(raw[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  Future<void> _shareTitaniumCard(RpgProfileSnapshot snapshot) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final dots = DotsEngine.formatDotsFr(snapshot.dotsScore);
    final ok = await captureAndShareTitaniumCard(
      repaintKey: _cardRepaintKey,
      context: context,
      shareText:
          'Ma carte Titanium App Muscu : ${snapshot.overallRating} (${snapshot.tierLabelFr}) · $dots DOTS',
    );
    if (mounted) {
      setState(() => _sharing = false);
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de partager la carte pour le moment.'),
          ),
        );
      }
    }
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ProfileSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(currentProfileProvider).value;
    final snapshot =
        ref.watch(rpgSnapshotProvider).value ?? const RpgProfileSnapshot();
    final displayName = (profile?.displayName.trim().isNotEmpty ?? false)
        ? profile!.displayName
        : 'Athlète';
    final currentUid = profile?.uid ?? 'local-preview';
    final nextLevelLabel = snapshot.level >= RpgEngine.maxLevel
        ? 'MAX'
        : '${snapshot.level + 1}';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.screenX,
          16,
          AppTokens.screenX,
          120,
        ),
        children: [
          // Top Header: Title + Share + Settings Gear
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Profil', style: textTheme.headlineLarge),
                ),
              ),
              IconButton.filled(
                tooltip: 'Partager la carte PR',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceCard,
                  foregroundColor: AppColors.inkPrimary,
                  minimumSize: const Size(
                    AppTokens.minTouchTarget,
                    AppTokens.minTouchTarget,
                  ),
                ),
                onPressed: _sharing ? null : () => _shareTitaniumCard(snapshot),
                icon: Icon(
                  Icons.ios_share_rounded,
                  color: _sharing ? AppColors.inkMuted : AppColors.inkPrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Réglages',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceCard,
                  foregroundColor: AppColors.inkPrimary,
                  minimumSize: const Size(
                    AppTokens.minTouchTarget,
                    AppTokens.minTouchTarget,
                  ),
                ),
                onPressed: _openSettings,
                icon: const Icon(Icons.settings_outlined, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Apple Titanium FIFA-Style PR Card (RepaintBoundary)
          TitaniumPrCard(
            displayName: displayName,
            snapshot: snapshot,
            repaintKey: _cardRepaintKey,
          ),
          const SizedBox(height: 16),

          // XP & DOTS Progress Card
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
                Text(
                  'Niveau ${snapshot.level} → $nextLevelLabel',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  child: LinearProgressIndicator(
                    value: snapshot.levelProgress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.surfacePill,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.accentActionText,
                    ),
                    semanticsLabel:
                        'Progression niveau ${snapshot.level} vers $nextLevelLabel',
                    semanticsValue:
                        '${(snapshot.levelProgress.clamp(0.0, 1.0) * 100).round()}',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_formatSpacedInt(snapshot.xp)} / ${_formatSpacedInt(snapshot.nextLevelXp)} XP',
                  style: AppTypography.numeric(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.semanticFeelSoft,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Text(
                    '${DotsEngine.formatDotsFr(snapshot.dotsScore)} DOTS'
                    '${snapshot.isEstimatedDots && snapshot.dotsScore > 0 ? ' (est.)' : ''}',
                    style: AppTypography.numeric(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.semanticFeelText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Segmented control: Compétences <-> Guilde & Podium
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SectionTabButton(
                    label: 'Compétences',
                    selected: _activeTab == _ProfileSectionTab.skills,
                    onTap: () =>
                        setState(() => _activeTab = _ProfileSectionTab.skills),
                  ),
                ),
                Expanded(
                  child: _SectionTabButton(
                    label: 'Guilde & Podium',
                    selected: _activeTab == _ProfileSectionTab.guild,
                    onTap: () =>
                        setState(() => _activeTab = _ProfileSectionTab.guild),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_activeTab == _ProfileSectionTab.skills)
            SkillTreeCard(nodes: snapshot.skillTree)
          else
            CompetitionGuildSection(
              quests: snapshot.quests,
              currentUid: currentUid,
            ),
        ],
      ),
    );
  }
}

class _SectionTabButton extends StatelessWidget {
  const _SectionTabButton({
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
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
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
