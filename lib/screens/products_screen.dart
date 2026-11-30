import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../widgets/product_tile.dart';
import 'search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) { // 4.
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<ProductsCubit>().load(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          ProductsLoaded(:final products, :final total, :final hasMore) =>
            RefreshIndicator(
              onRefresh: () => context.read<ProductsCubit>().load(),
              child: ListView.builder(
                itemCount: products.length + (hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i < products.length) {
                    return ProductTile(products[i]);
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: OutlinedButton(
                      onPressed: () => context.read<ProductsCubit>().loadMore(),
                      child: Text(
                        'Load more (${products.length} of $total)',
                      ),
                    ),
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}
