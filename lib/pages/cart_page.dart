import 'package:flutter/material.dart';

import '../models/product.dart';

class CartPage extends StatefulWidget {
  final List<Product> items;

  const CartPage({super.key, required this.items});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late List<_CartEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = _groupProducts(widget.items);
  }

  List<_CartEntry> _groupProducts(List<Product> products) {
    final Map<int, _CartEntry> grouped = {};

    for (final product in products) {
      grouped.update(
        product.id,
        (existing) => existing.copyWith(quantity: existing.quantity + 1),
        ifAbsent: () => _CartEntry(product: product, quantity: 1),
      );
    }

    return grouped.values.toList();
  }

  List<Product> _flattenEntries() {
    final List<Product> flattened = [];

    for (final entry in _entries) {
      for (var i = 0; i < entry.quantity; i++) {
        flattened.add(entry.product);
      }
    }

    return flattened;
  }

  double get _totalPrice {
    return _entries.fold(
      0,
      (sum, entry) => sum + (entry.product.priceValue * entry.quantity),
    );
  }

  int get _itemCount {
    return _entries.fold(0, (sum, entry) => sum + entry.quantity);
  }

  void _increase(_CartEntry entry) {
    setState(() {
      final index = _entries.indexOf(entry);
      _entries[index] = entry.copyWith(quantity: entry.quantity + 1);
    });
  }

  void _decrease(_CartEntry entry) {
    setState(() {
      final index = _entries.indexOf(entry);
      if (entry.quantity <= 1) {
        _entries.removeAt(index);
      } else {
        _entries[index] = entry.copyWith(quantity: entry.quantity - 1);
      }
    });
  }

  Future<bool> _handleBack() async {
    Navigator.pop(context, _flattenEntries());
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sepetim'),
          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
        ),
        body: _entries.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 56,
                      color: Colors.black.withValues(alpha: 0.35),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sepetin su an bos',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      itemCount: _entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final entry = _entries[index];

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    entry.product.image,
                                    width: 68,
                                    height: 68,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        entry.product.displayPrice,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _decrease(entry),
                                      icon: const Icon(
                                        Icons.remove_circle_outline_rounded,
                                      ),
                                    ),
                                    Text(
                                      '${entry.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _increase(entry),
                                      icon: const Icon(
                                        Icons.add_circle_outline_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 12,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Urun: $_itemCount adet'),
                                const SizedBox(height: 4),
                                Text(
                                  'Toplam: \$${_totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Odeme Yapildi'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.lock_outline_rounded),
                            label: const Text('Odeme'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _CartEntry {
  final Product product;
  final int quantity;

  const _CartEntry({required this.product, required this.quantity});

  _CartEntry copyWith({Product? product, int? quantity}) {
    return _CartEntry(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
