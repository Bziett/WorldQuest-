import 'package:flutter/material.dart';

import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/shared/data/world_map_repository.dart';
import 'package:wordquest/shared/models/world_models.dart';

class WordQuestBattlePlaceholderScreen extends StatefulWidget {
  const WordQuestBattlePlaceholderScreen({
    super.key,
    required this.world,
    required this.node,
    this.nextWorldId,
  });

  final World world;
  final WorldNode node;
  final String? nextWorldId;

  @override
  State<WordQuestBattlePlaceholderScreen> createState() =>
      _WordQuestBattlePlaceholderScreenState();
}

class _WordQuestBattlePlaceholderScreenState
    extends State<WordQuestBattlePlaceholderScreen> {
  final WorldMapRepository _repository = const WorldMapRepository();
  bool _isSubmitting = false;

  Future<void> _completeNode() async {
    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _repository.completeNode(
        worldId: widget.world.id,
        nodeId: widget.node.id,
        isBoss: widget.node.nodeType == NodeType.boss,
        nextWorldId: widget.nextWorldId,
      );

      if (!mounted) {
        return;
      }

      AppFeedback.showNotice(context, 'Node completed.');
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      AppFeedback.showNotice(
        context,
        'Unable to update progress: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isBoss = widget.node.nodeType == NodeType.boss;
    final String title = isBoss ? 'Boss Challenge' : 'Battle Quiz';
    final String nodeLabel = widget.node.title ?? 'Node ${widget.node.orderIndex}';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.world.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(nodeLabel, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(
              isBoss
                  ? 'This is the boss node. Completing this will unlock the next world.'
                  : 'This is the battle node. Once completed, the progress will be updated.',
            ),
            const Spacer(),
            FilledButton(
              onPressed: _isSubmitting ? null : _completeNode,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Completing node'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Return to map'),
            ),
          ],
        ),
      ),
    );
  }
}
