import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../gamification/widgets/daily_quests_card.dart';
import 'path_providers.dart';
import 'widgets/lesson_node.dart';
import 'widgets/lesson_popover.dart';
import 'widgets/path_top_bar.dart';
import 'widgets/unit_banner.dart';

class PathScreen extends ConsumerWidget {
  const PathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unitsAsync = ref.watch(unitsStreamProvider);
    final lessonsAsync = ref.watch(lessonsStreamProvider);
    final compsAsync = ref.watch(completionsStreamProvider);

    return Scaffold(
      appBar: const PathTopBar(),
      body: unitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (units) {
          final lessons = lessonsAsync.valueOrNull ?? const [];
          final comps = compsAsync.valueOrNull ?? const [];
          final compMap = {for (final c in comps) c.lessonId: c};

          // Determine active (first incomplete) lesson
          int? firstIncompleteId;
          for (final l in lessons) {
            if (!compMap.containsKey(l.id)) {
              firstIncompleteId = l.id;
              break;
            }
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: units.length + 1,
            itemBuilder: (context, idx) {
              if (idx == 0) {
                return const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: DailyQuestsCard(),
                );
              }
              final unit = units[idx - 1];
              final unitLessons =
                  lessons.where((l) => l.unitId == unit.id).toList();
              final completedInUnit =
                  unitLessons.where((l) => compMap.containsKey(l.id)).length;
              final unitColor = AppColors.fromHex(unit.colorHex);

              return Column(
                children: [
                  UnitBanner(
                    unit: unit,
                    completedCount: completedInUnit,
                    totalCount: unitLessons.length,
                  ),
                  ...List.generate(unitLessons.length, (i) {
                    final lesson = unitLessons[i];
                    final comp = compMap[lesson.id];
                    final LessonNodeStatus status;
                    if (comp != null && comp.isGold) {
                      status = LessonNodeStatus.gold;
                    } else if (comp != null) {
                      status = LessonNodeStatus.done;
                    } else if (lesson.id == firstIncompleteId || firstIncompleteId == null) {
                      status = LessonNodeStatus.active;
                    } else {
                      status = LessonNodeStatus.locked;
                    }
                    final offset = sin(i * 0.9) * 44;

                    return LessonNode(
                      lesson: lesson,
                      status: status,
                      unitColor: unitColor,
                      offsetX: offset,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                          ),
                          builder: (_) => LessonPopover(
                            lesson: lesson,
                            color: unitColor,
                            isCompleted: comp != null,
                            bestAccuracyPct: comp?.bestAccuracyPct,
                          ),
                        );
                      },
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
