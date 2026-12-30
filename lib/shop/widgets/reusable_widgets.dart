
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
 
/// Food picture that fills its whole rounded box (no side gaps).
class FoodPhoto extends StatelessWidget {
  final Product product;
  final double? height;
  const FoodPhoto(this.product, {super.key, this.height});
 
  @override
  Widget build(BuildContext context) {
    final path = product.imageAsset;
    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias, // crops the photo to the rounded corners
      decoration: BoxDecoration(
        color: product.bg, // only visible if the picture is missing
        borderRadius: BorderRadius.circular(22),
      ),
      child: path == null
          ? const Center(child: Icon(Icons.fastfood, color: AppColors.muted))
          : Image.asset(
              path,
              fit: BoxFit.cover, // fills the box and crops the extra
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => const Center(
                child: Icon(Icons.broken_image_outlined, color: AppColors.muted),
              ),
            ),
    );
  }
}
 
/// Reusable food card (photo, name, price).
class FoodCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  const FoodCard({super.key, required this.product, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 1, child: FoodPhoto(product)),
          const SizedBox(height: 8),
          Text(product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(12, weight: FontWeight.w700)),
          Text(money(product.price), style: AppText.price),
        ],
      ),
    );
  }
}
 
/// Reusable category chip (tinted square with picture + label).
class CategoryChip extends StatelessWidget {
  final String label;
  final String image;
  final Color tint;
  final VoidCallback onTap;
  const CategoryChip({
    super.key,
    required this.label,
    required this.image,
    required this.tint,
    required this.onTap,
  });
 
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias, // crops the photo to the rounded corners
            decoration: BoxDecoration(
                color: tint, borderRadius: BorderRadius.circular(20)),
            child: Image.asset(
              image,
              fit: BoxFit.cover, // fills the whole square
              width: 56,
              height: 56,
              errorBuilder: (_, _, _) =>
                  const Center(child: Icon(Icons.fastfood)),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppText.body(11, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}
 
/// Round +/- button used in product details and cart.
class QuantityButton extends StatelessWidget {
  final bool plus;
  final VoidCallback? onPressed;
  const QuantityButton({super.key, required this.plus, this.onPressed});
 
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: plus ? 'More' : 'Less',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: plus ? AppColors.yellow : AppColors.qtyMinus,
          ),
          child: Icon(plus ? Icons.add : Icons.remove,
              size: 14, color: AppColors.ink),
        ),
      ),
    );
  }
}
 
class QuantityStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const QuantityStepper(
      {super.key, required this.qty, required this.onMinus, required this.onPlus});
 
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      QuantityButton(plus: false, onPressed: onMinus),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text('$qty', style: AppText.body(13, weight: FontWeight.w600)),
      ),
      QuantityButton(plus: true, onPressed: onPlus),
    ]);
  }
}
 
/// Reusable top bar: optional back button, centred title, optional trailing.
/// Place it at the top of a Column (not in Scaffold.appBar) so it can grow with the status bar.
class CraveAppBar extends StatelessWidget {
  final String title;
  final bool showBack;
  final Widget? trailing;
  const CraveAppBar(
      {super.key, required this.title, this.showBack = false, this.trailing});
 
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Row(children: [
          SizedBox(
            width: 36,
            child: showBack
                ? IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: 'Back',
                  )
                : null,
          ),
          Expanded(
              child: Text(title,
                  textAlign: TextAlign.center, style: AppText.heading(17))),
          SizedBox(width: 36, child: trailing),
        ]),
      ),
    );
  }
}
 
class BellButton extends StatelessWidget {
  final Color? background;
  const BellButton({super.key, this.background});
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Messages',
      style: IconButton.styleFrom(backgroundColor: background),
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.notifications_none),
      onPressed: () => context.read<AppState>().goTab(2),
    );
  }
}
 
/// Fake search field that opens the Search screen when tapped.
class SearchLauncher extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;
  final Color borderColor;
  const SearchLauncher(
      {super.key,
      required this.hint,
      required this.onTap,
      this.borderColor = AppColors.line});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(children: [
          const Icon(Icons.search, size: 20, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(child: Text(hint, style: AppText.body(14, color: AppColors.muted))),
        ]),
      ),
    );
  }
}
 
/// Black primary / yellow secondary buttons from the design.
class CraveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool yellow;
  const CraveButton(
      {super.key, required this.label, this.onPressed, this.yellow = false});
 
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: yellow
          ? ElevatedButton.styleFrom(
              backgroundColor: AppColors.yellow, foregroundColor: AppColors.ink)
          : null,
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
 
/// Bottom navigation with yellow pill for the active tab and a cart badge.
class CraveBottomNav extends StatelessWidget {
  const CraveBottomNav({super.key});
 
  static const _items = [
    ('Home', Icons.home_outlined),
    ('Menu', Icons.receipt_long_outlined),
    ('Messages', Icons.chat_bubble_outline),
    ('Cart', Icons.shopping_cart_outlined),
    ('Profile', Icons.person_outline),
  ];
 
  @override
  Widget build(BuildContext context) {
    final tab = context.watch<AppState>().tab;
    final count = context.watch<CartProvider>().count;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(_items.length, (i) {
            final on = i == tab;
            final (label, icon) = _items[i];
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => context.read<AppState>().goTab(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: on ? AppColors.yellow : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Icon(icon,
                          size: 22,
                          color: on ? AppColors.ink : AppColors.navInactive),
                      if (i == 3 && count > 0)
                        Positioned(
                          top: -6,
                          right: -10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                                color: AppColors.ink,
                                borderRadius: BorderRadius.circular(9)),
                            child: Text('$count',
                                style: AppText.body(9,
                                    color: AppColors.yellow,
                                    weight: FontWeight.w700)),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 3),
                    Text(label,
                        style: AppText.body(10,
                            color: on ? AppColors.ink : AppColors.navInactive,
                            weight: on ? FontWeight.w700 : FontWeight.w400)),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}