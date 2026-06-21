import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/shared/data/inventory_providers.dart';
import 'package:wordquest/shared/data/profile_providers.dart';
import 'package:wordquest/shared/models/inventory_models.dart';

class WordQuestInventoryScreen extends ConsumerWidget {
  const WordQuestInventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(inventoryControllerProvider);
    final bool isBusy = inventoryAsync.isLoading;
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        title: const Text('Shop & Inventory'),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(inventoryControllerProvider.notifier).reload(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: inventoryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
        ),
        data: (snapshot) => _InventoryContent(
          snapshot: snapshot,
          isBusy: isBusy,
          onPurchase: (item) => _purchaseItem(context, ref, item),
        ),
      ),
    );
  }

  Future<void> _purchaseItem(
    BuildContext context,
    WidgetRef ref,
    ShopItem item,
  ) async {
    try {
      await ref.read(inventoryControllerProvider.notifier).purchase(item);
      ref.invalidate(profileControllerProvider);
      if (!context.mounted) {
        return;
      }
      AppFeedback.showNotice(context, 'Purchased ${item.name}');
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      AppFeedback.showNotice(context, _purchaseErrorMessage(error));
    }
  }

  String _purchaseErrorMessage(Object error) {
    final String message = error.toString();
    if (message.contains('insufficient_coins')) {
      return 'Not enough coins.';
    }
    if (message.contains('insufficient_gems')) {
      return 'Not enough gems.';
    }
    if (message.contains('item_not_available')) {
      return 'This item is not available.';
    }
    return 'Purchase failed. Please try again.';
  }
}

class _InventoryContent extends StatelessWidget {
  const _InventoryContent({
    required this.snapshot,
    required this.isBusy,
    required this.onPurchase,
  });

  final InventorySnapshot snapshot;
  final bool isBusy;
  final ValueChanged<ShopItem> onPurchase;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _WalletPanel(coins: snapshot.coins, gems: snapshot.gems),
        const SizedBox(height: 24),
        _SectionTitle(
          title: 'Inventory',
          subtitle: '${snapshot.inventory.length} owned items',
        ),
        const SizedBox(height: 12),
        if (snapshot.inventory.isEmpty)
          const _EmptyPanel(text: 'No items owned yet.')
        else
          ...snapshot.inventory.map((entry) => _InventoryTile(entry: entry)),
        const SizedBox(height: 24),
        _SectionTitle(
          title: 'Shop',
          subtitle: '${snapshot.items.length} active items',
        ),
        const SizedBox(height: 12),
        if (snapshot.items.isEmpty)
          const _EmptyPanel(text: 'No shop items configured.')
        else
          ...snapshot.items.map(
            (item) => _ShopItemTile(
              item: item,
              ownedQuantity: snapshot.quantityFor(item.id),
              canAfford:
                  snapshot.coins >= item.priceCoins &&
                  snapshot.gems >= item.priceGems,
              isBusy: isBusy,
              onPurchase: onPurchase,
            ),
          ),
      ],
    );
  }
}

class _WalletPanel extends StatelessWidget {
  const _WalletPanel({required this.coins, required this.gems});

  final int coins;
  final int gems;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _WalletValue(
              icon: Icons.paid_outlined,
              label: 'Coins',
              value: coins,
              color: palette.warning,
            ),
          ),
          Container(width: 1, height: 40, color: palette.border),
          Expanded(
            child: _WalletValue(
              icon: Icons.diamond_outlined,
              label: 'Gems',
              value: gems,
              color: palette.brand,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletValue extends StatelessWidget {
  const _WalletValue({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$value',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            color: palette.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _InventoryTile extends StatelessWidget {
  const _InventoryTile({required this.entry});

  final InventoryEntry entry;

  @override
  Widget build(BuildContext context) {
    return _ItemTile(
      item: entry.item,
      trailing: 'x${entry.quantity}',
      trailingIcon: Icons.inventory_2_outlined,
    );
  }
}

class _ShopItemTile extends StatelessWidget {
  const _ShopItemTile({
    required this.item,
    required this.ownedQuantity,
    required this.canAfford,
    required this.isBusy,
    required this.onPurchase,
  });

  final ShopItem item;
  final int ownedQuantity;
  final bool canAfford;
  final bool isBusy;
  final ValueChanged<ShopItem> onPurchase;

  @override
  Widget build(BuildContext context) {
    final String price = _formatPrice(item);
    return _ItemTile(
      item: item,
      trailing: price,
      trailingIcon: item.priceGems > 0
          ? Icons.diamond_outlined
          : Icons.paid_outlined,
      action: FilledButton(
        onPressed: isBusy || !canAfford ? null : () => onPurchase(item),
        child: const Text('Buy'),
      ),
    );
  }

  String _formatPrice(ShopItem item) {
    final List<String> parts = <String>[];
    if (item.priceCoins > 0) {
      parts.add('${item.priceCoins} coins');
    }
    if (item.priceGems > 0) {
      parts.add('${item.priceGems} gems');
    }
    return parts.isEmpty ? 'Free' : parts.join(' + ');
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.trailing,
    required this.trailingIcon,
    this.action,
  });

  final ShopItem item;
  final String trailing;
  final IconData trailingIcon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: palette.brandSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_iconForType(item.itemType), color: palette.brand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description?.isNotEmpty == true
                      ? item.description!
                      : item.itemType,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(trailingIcon, color: palette.warning, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    trailing,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (action != null) ...[const SizedBox(height: 8), action!],
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'cosmetic':
        return Icons.auto_awesome_outlined;
      case 'powerup':
        return Icons.flash_on_outlined;
      case 'booster':
      default:
        return Icons.rocket_launch_outlined;
    }
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Text(text, style: TextStyle(color: palette.textSecondary)),
    );
  }
}
