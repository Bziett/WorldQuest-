class ShopItem {
  const ShopItem({
    required this.id,
    required this.code,
    required this.name,
    required this.itemType,
    required this.priceCoins,
    required this.priceGems,
    required this.isActive,
    this.description,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final String itemType;
  final int priceCoins;
  final int priceGems;
  final bool isActive;

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      itemType: json['item_type'] as String? ?? '',
      priceCoins: _toInt(json['price_coins']),
      priceGems: _toInt(json['price_gems']),
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class InventoryEntry {
  const InventoryEntry({required this.item, required this.quantity});

  final ShopItem item;
  final int quantity;

  factory InventoryEntry.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> itemJson =
        (json['items'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    return InventoryEntry(
      item: ShopItem.fromJson(itemJson),
      quantity: _toInt(json['quantity'], fallback: 1),
    );
  }
}

class InventorySnapshot {
  const InventorySnapshot({
    required this.items,
    required this.inventory,
    required this.coins,
    required this.gems,
  });

  final List<ShopItem> items;
  final List<InventoryEntry> inventory;
  final int coins;
  final int gems;

  int quantityFor(String itemId) {
    for (final InventoryEntry entry in inventory) {
      if (entry.item.id == itemId) {
        return entry.quantity;
      }
    }
    return 0;
  }
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
