import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/reusable_widgets.dart';
import 'product_screen.dart';
import 'search_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  static final tabs = ['All', 'Featured', 'Top of Week', ...kCategories.map((c) => c.$1)];

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AppState>().menuTab;
    final list = kProducts.where((p) {
      switch (current) {
        case 'All':
          return true;
        case 'Featured':
          return p.featured;
        case 'Top of Week':
          return p.top;
        default:
          return p.category == current;
      }
    }).toList();

    return Column(children: [
      const CraveAppBar(title: 'Menu', trailing: BellButton()),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          children: [
            Text('Our Food', style: AppText.sub),
            const SizedBox(height: 2),
            Text('Special For You', style: AppText.heading(20)),
            const SizedBox(height: 12),
            SearchLauncher(
              hint: 'Search your menus',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final t in tabs)
                  GestureDetector(
                    onTap: () => context.read<AppState>().setMenuTab(t),
                    child: Container(
                      margin: const EdgeInsets.only(right: 20),
                      padding: const EdgeInsets.only(bottom: 7),
                      decoration: BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                width: 3,
                                color: t == current
                                    ? AppColors.yellow
                                    : Colors.transparent)),
                      ),
                      child: Text(t,
                          style: AppText.body(13,
                              color: t == current ? AppColors.ink : AppColors.muted,
                              weight: t == current ? FontWeight.w700 : FontWeight.w400)),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 16),
            ProductGrid(products: list),
          ],
        ),
      ),
    ]);
  }
}

/// 2-column grid of FoodCards that opens the product screen on tap.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (_, i) => FoodCard(
        product: products[i],
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ProductScreen(product: products[i]))),
      ),
    );
  }
}
