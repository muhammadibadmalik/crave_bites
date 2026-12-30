
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/menu_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/reusable_widgets.dart';
import 'menu_screen.dart';
 
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
 
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}
 
class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
 
  List<Product> _results(BuildContext context) {
    final q = _query.trim().toLowerCase();
    return context
        .read<MenuProvider>()
        .products
        .where((p) => '${p.name} ${p.category}'.toLowerCase().contains(q))
        .toList();
  }
 
  @override
  Widget build(BuildContext context) {
    final results = _results(context);
 
    return Scaffold(
      body: Column(
        children: [
          const CraveAppBar(title: 'Search', showBack: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                TextField(
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v),
                  style: AppText.body(14),
                  decoration: AppTheme.inputDecoration(
                    hint: 'Try burger or pizza',
                    icon: Icons.search,
                  ),
                ),
                const SizedBox(height: 16),
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Column(
                      children: [
                        const Icon(Icons.search_off,
                            size: 60, color: AppColors.muted),
                        const SizedBox(height: 10),
                        Text('No food found. Try another word.',
                            style: AppText.sub),
                      ],
                    ),
                  )
                else
                  ProductGrid(products: results),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 