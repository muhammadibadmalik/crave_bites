import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/menu_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/reusable_widgets.dart';
import 'product_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  /// Replace with the logged-in user's name from Module A (FirebaseAuth).
  final String userName;
  const HomeScreen({super.key, this.userName = 'Guest'});

  void _openProduct(BuildContext c, Product p) =>
      Navigator.of(c)
          .push(MaterialPageRoute(builder: (_) => ProductScreen(product: p)));

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final menu = context.watch<MenuProvider>();
    final top = menu.products.where((p) => p.top).toList();

    return Column(
      children: [
        // Yellow hero
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.yellow,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Deliver to ⌄',
                            style: AppText.body(
                              12,
                              color: const Color(0xB3111111),
                            ),
                          ),
                          Text(
                            'Home · House 12, University Road',
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(14, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const BellButton(background: Colors.white),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Good evening, $userName',
                  style: AppText.heading(26)
                      .copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                SearchLauncher(
                  hint: 'Search dishes, burgers, pizza…',
                  borderColor: Colors.white,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Tile(
                      title: 'Restaurants',
                      sub: 'Delivery in 20–30 min',
                      image: 'assets/images/zinger_burger.jpg',
                      color: AppColors.tilePink,
                      onTap: () => app.openMenu('Burgers'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Tile(
                      title: 'Sweets',
                      sub: 'Fresh bakes daily',
                      image: 'assets/images/chocolate_cake.jpg',
                      color: AppColors.tileMint,
                      onTap: () => app.openMenu('Dessert'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < kCategories.length; i++)
                    CategoryChip(
                      label: kCategories[i].$1,
                      image: kCategories[i].$2,
                      tint: AppColors.categoryTints[i],
                      onTap: () => app.openMenu(kCategories[i].$1),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 168,
                child: PageView(
                  children: [
                    _Deal(
                      tag: 'THIS WEEK',
                      title: 'Smash burger week',
                      image: menu.byId(1).imageAsset ?? '',
                      onOrder: () => _openProduct(context, menu.byId(1)),
                    ),
                    _Deal(
                      tag: 'TONIGHT',
                      title: 'Pizza night',
                      image: menu.byId(3).imageAsset ?? '',
                      onOrder: () => _openProduct(context, menu.byId(3)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Top of the week', style: AppText.heading(15)),
                  GestureDetector(
                    onTap: () => app.openMenu('Top of Week'),
                    child: Text(
                      'See all',
                      style: AppText.body(
                        13,
                        color: const Color(0xFFF2B705),
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: top.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => SizedBox(
                    width: 128,
                    child: FoodCard(
                      product: top[i],
                      onTap: () => _openProduct(context, top[i]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final String title, sub, image;
  final Color color;
  final VoidCallback onTap;
  const _Tile({
    required this.title,
    required this.sub,
    required this.image,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        height: 128,
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -22,
              bottom: -26,
              child: Image.asset(
                image,
                width: 90,
                height: 90,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body(16, weight: FontWeight.w800)),
                const SizedBox(height: 4),
                SizedBox(
                  width: 90,
                  child: Text(
                    sub,
                    style: AppText.body(11, color: const Color(0xFF5D5850)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Deal extends StatelessWidget {
  final String tag, title, image;
  final VoidCallback onOrder;
  const _Deal({
    required this.tag,
    required this.title,
    required this.image,
    required this.onOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tag,
                  style: AppText.body(
                    10,
                    color: AppColors.yellow,
                    weight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.5),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  style: AppText.heading(20, color: Colors.white),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: onOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Order now',
                      style: AppText.body(12, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Image.asset(
            image,
            width: 100,
            height: 100,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox(),
          ),
        ],
      ),
    );
  }
}
