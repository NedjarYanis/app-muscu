import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai/gemini_interactions_client.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../domain/coach_models.dart';

/// Connected Coach IA service using the shared Gemini Interactions v1 BYOK core
/// with Structured Outputs JSON for 1-tap workout actions and smart local fallback.
class GeminiCoachService {
  GeminiCoachService({required this._apiClient});

  final GeminiInteractionsClient _apiClient;

  static const Map<String, Object?> _coachResponseSchema = {
    'type': 'object',
    'properties': {
      'reply': {
        'type': 'string',
        'description': 'Réponse concise en français (2 à 5 phrases max), directe, pratique et bienveillante.',
      },
      'actions': {
        'type': 'array',
        'description': 'Actions structurées applicables en 1 tap à la séance en cours (0 à 3 max).',
        'items': {
          'type': 'object',
          'properties': {
            'type': {
              'type': 'string',
              'enum': ['swap_exercise', 'deload_15', 'express_35_min'],
            },
            'label': {
              'type': 'string',
              'description': 'Libellé court du bouton (ex: Deload -15 %).',
            },
            'reason': {
              'type': 'string',
              'description': 'Brève justification en 1 phrase.',
            },
            'targetExerciseId': {
              'type': ['string', 'null'],
              'description': 'Obligatoirement un id issu de la liste alts pour swap_exercise, sinon null.',
            },
          },
          'required': ['type', 'label', 'reason'],
        },
      },
    },
    'required': ['reply', 'actions'],
  };

  Future<bool> hasApiKey() => _apiClient.hasApiKey();

  /// Queries Gemini BYOK with compact 30-day context, falling back seamlessly
  /// to local intelligent guidance when offline or missing a BYOK key.
  Future<CoachReply> askCoach({
    required String prompt,
    required CoachMode mode,
    required String compactContextJson,
    required List<ExerciseDefinition> catalog,
    ExerciseDefinition? activeExercise,
    ExercisePhase? activePhase,
    List<ExerciseDefinition> swapCandidates = const [],
  }) async {
    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      return buildLocalFallbackReply(
        prompt: 'Machine prise',
        mode: mode,
        activeExercise: activeExercise,
        activePhase: activePhase,
        swapCandidates: swapCandidates,
      );
    }

    final hasKey = await _apiClient.hasApiKey();
    if (!hasKey) {
      return buildLocalFallbackReply(
        prompt: cleanPrompt,
        mode: mode,
        activeExercise: activeExercise,
        activePhase: activePhase,
        swapCandidates: swapCandidates,
        missingByokKey: true,
      );
    }

    final modeDirective = switch (mode) {
      CoachMode.liveWorkout =>
        'Mode Séance Live. Tu peux proposer 1 à 3 actions parmi swap_exercise '
            '(en utilisant EXCLUSIVEMENT un id de alts), deload_15, ou express_35_min.',
      CoachMode.studio3dPosture =>
        'Mode Studio 3D Posture. Explique clairement la biomécanique, '
            'l\'amplitude et les sensations de la phase active.',
      CoachMode.statsAnalysis =>
        'Mode Analyse Stats & Plateaux. Donne un plan concret court '
            '(récupération, deload -15 %, volume) basé sur le JSON fourni.',
    };

    try {
      final rawJson = await _apiClient.createInteraction(
        systemInstruction:
            'Tu es le Coach sportif IA d\'App Muscu (expert musculation & biomécanique). '
            'Réponds UNIQUEMENT en JSON conforme au schéma fourni. '
            'Style Apple minimaliste : précis, actionnable, 2 à 4 phrases max. '
            'Ne donne jamais de diagnostic médical. $modeDirective',
        input: [
          {
            'type': 'text',
            'text':
                'Contexte 30j (JSON compact) : $compactContextJson\n\n'
                'Demande : $cleanPrompt',
          },
        ],
        responseSchema: _coachResponseSchema,
      );
      return parseStructuredReply(
        rawJson,
        catalog: catalog,
        allowedSwapCandidates: swapCandidates,
      );
    } on MissingByokKeyException {
      return buildLocalFallbackReply(
        prompt: cleanPrompt,
        mode: mode,
        activeExercise: activeExercise,
        activePhase: activePhase,
        swapCandidates: swapCandidates,
        missingByokKey: true,
      );
    } on GeminiApiException catch (e) {
      return buildLocalFallbackReply(
        prompt: cleanPrompt,
        mode: mode,
        activeExercise: activeExercise,
        activePhase: activePhase,
        swapCandidates: swapCandidates,
        errorMessage: e.message,
      );
    } catch (_) {
      return buildLocalFallbackReply(
        prompt: cleanPrompt,
        mode: mode,
        activeExercise: activeExercise,
        activePhase: activePhase,
        swapCandidates: swapCandidates,
        errorMessage: 'Coach hors-ligne : suggestion locale activée.',
      );
    }
  }

  /// Parses & strictly validates Gemini JSON output against the real catalog
  /// so hallucinated exercise IDs can never corrupt a workout.
  static CoachReply parseStructuredReply(
    String rawJson, {
    required List<ExerciseDefinition> catalog,
    List<ExerciseDefinition> allowedSwapCandidates = const [],
  }) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const GeminiApiException('Réponse Coach IA invalide.');
    }

    final replyText = (decoded['reply']?.toString().trim() ?? '');
    if (replyText.isEmpty) {
      throw const GeminiApiException('Réponse Coach IA vide.');
    }

    final catalogById = {for (final ex in catalog) ex.id: ex};
    final allowedIds = allowedSwapCandidates.isEmpty
        ? catalogById.keys.toSet()
        : allowedSwapCandidates.map((e) => e.id).toSet();

    final actions = <CoachAction>[];
    final rawActions = decoded['actions'];
    if (rawActions is List) {
      for (final raw in rawActions) {
        if (raw is! Map) continue;
        final type = CoachActionTypeWire.fromWire(raw['type']?.toString());
        if (type == null) continue;

        final reason = raw['reason']?.toString().trim() ?? '';
        var label = raw['label']?.toString().trim() ?? '';

        if (type == CoachActionType.swapExercise) {
          final targetId = raw['targetExerciseId']?.toString().trim();
          if (targetId == null ||
              !allowedIds.contains(targetId) ||
              !catalogById.containsKey(targetId)) {
            // Skip hallucinated or disallowed exercise swap IDs safely.
            continue;
          }
          final target = catalogById[targetId]!;
          if (label.isEmpty) label = 'Remplacer · ${target.nameFr}';
          actions.add(
            CoachAction(
              type: type,
              label: label,
              reason: reason,
              targetExerciseId: target.id,
              targetExerciseName: target.nameFr,
            ),
          );
        } else if (type == CoachActionType.deload15) {
          actions.add(
            CoachAction(
              type: type,
              label: label.isEmpty ? 'Deload -15 %' : label,
              reason: reason,
            ),
          );
        } else if (type == CoachActionType.express35Min) {
          actions.add(
            CoachAction(
              type: type,
              label: label.isEmpty ? 'Séance Express 35 min' : label,
              reason: reason,
            ),
          );
        }
        if (actions.length >= 3) break;
      }
    }

    return CoachReply(message: replyText, actions: actions);
  }

  /// Intelligent offline fallback matching Live Workout, Studio 3D & Stats needs.
  static CoachReply buildLocalFallbackReply({
    required String prompt,
    required CoachMode mode,
    ExerciseDefinition? activeExercise,
    ExercisePhase? activePhase,
    List<ExerciseDefinition> swapCandidates = const [],
    bool missingByokKey = false,
    String? errorMessage,
  }) {
    final lower = prompt.toLowerCase();
    final exName = activeExercise?.nameFr ?? 'cet exercice';

    if (mode == CoachMode.studio3dPosture && activeExercise != null) {
      final phase =
          activePhase ??
          (activeExercise.phases.isNotEmpty
              ? activeExercise.phases.first
              : null);
      final cueLine = phase != null
          ? 'Phase ${phase.step} (${phase.title}) : ${phase.description} '
                'À sentir : ${phase.feelCue} · À éviter : ${phase.avoidCue}'
          : 'Garde un alignement neutre et contrôle la descente sur $exName.';
      return CoachReply(
        message: cueLine,
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    final isExpress =
        lower.contains('express') ||
        lower.contains('35') ||
        lower.contains('pressé') ||
        lower.contains('vite') ||
        lower.contains('temps');
    final isDeload =
        lower.contains('deload') ||
        lower.contains('fatigue') ||
        lower.contains('plateau') ||
        lower.contains('stagn') ||
        lower.contains('lourd');
    final isPain =
        lower.contains('mal') ||
        lower.contains('gêne') ||
        lower.contains('douleur') ||
        lower.contains('épaule') ||
        lower.contains('genou') ||
        lower.contains('dos') ||
        lower.contains('coude');

    if (mode == CoachMode.statsAnalysis) {
      return CoachReply(
        message:
            'Sur un plateau de 3 séances, essaie un deload -15 % pendant 1 séance, '
            'puis remonte progressivement en visant +1 rep avant d\'ajouter de la charge. '
            'Vérifie aussi tes protéines et ton sommeil sur 48 h.',
        actions: const [
          CoachAction(
            type: CoachActionType.deload15,
            label: 'Deload -15 %',
            reason: 'Relance la progression et réduit la fatigue nerveuse.',
          ),
        ],
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    if (isExpress) {
      return CoachReply(
        message:
            'Mode Express activé : on garde l\'essentiel de la séance (4 exos max, '
            'séries ajustées et 60 s de repos) pour boucler en ~35 min.',
        actions: const [
          CoachAction(
            type: CoachActionType.express35Min,
            label: 'Séance Express 35 min',
            reason: 'Condense les exercices restants et passe le repos à 60 s.',
          ),
        ],
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    if (isDeload) {
      return CoachReply(
        message:
            'Fatigue ou plateau détecté sur $exName. Un allègement de -15 % sur '
            'les séries restantes permet de garder une technique propre.',
        actions: [
          const CoachAction(
            type: CoachActionType.deload15,
            label: 'Deload -15 %',
            reason: 'Réduit la charge de 15 % (arrondi au 1,25 kg).',
          ),
          if (swapCandidates.isNotEmpty)
            CoachAction(
              type: CoachActionType.swapExercise,
              label: 'Remplacer · ${swapCandidates.first.nameFr}',
              reason: 'Variante plus fraîche sur le même groupe musculaire.',
              targetExerciseId: swapCandidates.first.id,
              targetExerciseName: swapCandidates.first.nameFr,
            ),
        ],
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    if (isPain) {
      return CoachReply(
        message:
            'Gêne signalée sur $exName. Réduis la charge ou bascule vers une '
            'variante plus douce. Stoppe immédiatement en cas de douleur vive.',
        actions: [
          for (final alt in swapCandidates.take(2))
            CoachAction(
              type: CoachActionType.swapExercise,
              label: 'Remplacer · ${alt.nameFr}',
              reason: 'Alternative sollicitant les mêmes muscles différemment.',
              targetExerciseId: alt.id,
              targetExerciseName: alt.nameFr,
            ),
          const CoachAction(
            type: CoachActionType.deload15,
            label: 'Deload -15 %',
            reason: 'Soulage l\'articulation tout en continuant à bouger.',
          ),
        ].take(3).toList(),
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // Default: machine taken / swap
    return CoachReply(
      message:
          'Poste occupé ? Remplace $exName en 1 tap par un équivalent ciblant '
          'le même muscle, ou passe en format Express si la salle est bondée.',
      actions: [
        for (final alt in swapCandidates.take(2))
          CoachAction(
            type: CoachActionType.swapExercise,
            label: 'Remplacer · ${alt.nameFr}',
            reason: 'Équivalent direct du catalogue local.',
            targetExerciseId: alt.id,
            targetExerciseName: alt.nameFr,
          ),
        const CoachAction(
          type: CoachActionType.express35Min,
          label: 'Séance Express 35 min',
          reason: 'Format court pour éviter l\'attente.',
        ),
      ].take(3).toList(),
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
    );
  }
}

final geminiCoachServiceProvider = Provider<GeminiCoachService>((ref) {
  return GeminiCoachService(
    apiClient: ref.watch(geminiInteractionsClientProvider),
  );
});
