import 'package:flutter_test/flutter_test.dart';
import 'package:wordquest/features/battle/presentation/controllers/battle_rules.dart';
import 'package:wordquest/shared/models/world_models.dart';

void main() {
  group('Battle rules', () {
    const world = World(
      id: 'world-1',
      code: 'greetings',
      name: 'Greetings',
      orderIndex: 1,
      themeKey: 'social',
    );

    test('regular round uses 7 questions', () {
      const node = WorldNode(
        id: 'node-1',
        worldId: 'world-1',
        nodeType: NodeType.battle,
        orderIndex: 1,
        unlockLevel: 1,
      );

      final setup = resolveBattleSetup(world: world, node: node);

      expect(setup.limit, 7);
      expect(setup.categoryCode, 'vocab');
      expect(setup.isBoss, isFalse);
    });

    test('boss uses 15 questions and passes at 11 correct answers', () {
      const node = WorldNode(
        id: 'node-7',
        worldId: 'world-1',
        nodeType: NodeType.boss,
        orderIndex: 7,
        unlockLevel: 1,
      );

      final setup = resolveBattleSetup(world: world, node: node);
      final passing = resolveBattleOutcome(
        isBoss: true,
        totalQuestions: setup.limit,
        correctCount: 11,
        hearts: 0,
      );
      final failing = resolveBattleOutcome(
        isBoss: true,
        totalQuestions: setup.limit,
        correctCount: 10,
        hearts: 3,
      );

      expect(setup.limit, 15);
      expect(setup.isBoss, isTrue);
      expect(passing.passed, isTrue);
      expect(failing.passed, isFalse);
    });
  });
}
