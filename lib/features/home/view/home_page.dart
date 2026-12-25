import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:stockpilot/core/enums/products_status.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/product.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../cart/bloc/cart_bloc.dart';
import '../../products/bloc/products_bloc.dart';
import '../../products/view/product_actions.dart';
import 'widgets/home_category_rail.dart';
import 'widgets/home_featured_rail.dart';
import 'widgets/home_hero_carousel.dart';
import 'widgets/home_popular_tile.dart';
import 'widgets/home_skeleton.dart';

/// Signed-in landing tab with a curated storefront:
/// search shortcut, auto-playing deal carousel, summary stats, category
/// carousel, promo banner, featured rail and popular list.
///
/// The curated feed lives in [ProductsBloc]'s independent `home*` state so
/// searching/filtering the Products tab never alters Home. Pull-to-refresh or
/// the header refresh button dispatches [ProductsRefreshed], reloading Home,
/// the catalogue list and categories together.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  bool _refreshing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ProductsBloc get _productsBloc => context.read<ProductsBloc>();

  Future<void> _refresh() async {
    final completer = Completer<void>();
    _productsBloc.add(ProductsRefreshed(completer: completer));
    await completer.future;
  }

  Future<void> _refreshFromButton() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await _refresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  void _submitSearch(String value) {
    FocusScope.of(context).unfocus();
    _productsBloc.add(ProductsQueryChanged(value.trim()));
    context.go(AppRoutes.products);
  }

  void _openCategory(String slug) {
    _productsBloc.add(ProductsCategoryChanged(slug));
    context.go(AppRoutes.products);
  }

  void _browseAll() {
    _productsBloc.add(const ProductsQueryChanged(''));
    context.go(AppRoutes.products);
  }

  void _openProduct(Product product) => openProductDetail(context, product);

  void _addToCart(Product product) {
    // RBAC: only shopper accounts can add to cart; UI hides this for admins.
    if (context.read<AuthBloc>().state.isAdmin) return;
    context.read<CartBloc>().add(CartItemAdded(product));
  }

  List<HomeCategoryEntry> _categories(ProductsState state) {
    if (state.categories.isNotEmpty) {
      return [
        for (final category in state.categories)
          (slug: category.slug, name: category.name),
      ];
    }
    // Fallback if the categories endpoint failed: derive from loaded products.
    final seen = <String>{};
    return [
      for (final product in state.homeProducts)
        if (seen.add(product.category))
          (slug: product.category, name: product.categoryLabel),
    ];
  }

  List<Product> _deals(List<Product> products) {
    final sorted = [...products]..sort((a, b) {
      final aDiscount = a.hasDiscount ? a.discountPercentage : -1.0;
      final bDiscount = b.hasDiscount ? b.discountPercentage : -1.0;
      final byDiscount = bDiscount.compareTo(aDiscount);
      if (byDiscount != 0) return byDiscount;
      final byRating = b.rating.compareTo(a.rating);
      if (byRating != 0) return byRating;
      return b.stock.compareTo(a.stock);
    });
    return sorted.take(4).toList();
  }

  List<Product> _featured(List<Product> products) {
    final sorted = [...products]..sort((a, b) {
      double score(Product p) =>
          p.rating * (p.hasDiscount ? 1.18 : 1.0) + (p.stock > 0 ? 0.25 : -1);
      return score(b).compareTo(score(a));
    });
    return sorted.take(8).toList();
  }

  List<Product> _popular(List<Product> products) {
    final sorted = [...products]..sort((a, b) {
      final byRating = b.rating.compareTo(a.rating);
      if (byRating != 0) return byRating;
      return b.stock.compareTo(a.stock);
    });
    return sorted.take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final padding = AppLayout.gutter;
    final isAdmin = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isAdmin,
    );

    return AppPageFrame(
      child: BlocBuilder<ProductsBloc, ProductsState>(
        builder: (context, state) {
          switch (state.homeStatus) {
            case ProductsStatus.initial:
            case ProductsStatus.loading:
              return RefreshIndicator(
                onRefresh: _refresh,
                child: HomeSkeleton(padding: padding),
              );

            case ProductsStatus.failure:
              return _refreshableState(
                EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: "Couldn't load Home",
                  subtitle: state.homeError,
                  action: FilledButton.icon(
                    onPressed: _refreshFromButton,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try again'),
                  ),
                ),
              );

            case ProductsStatus.success:
              if (state.homeProducts.isEmpty) {
                return _refreshableState(
                  EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'No products yet',
                    subtitle: isAdmin
                        ? 'Add a product or pull down to refresh the catalogue.'
                        : 'Pull down to refresh and check back soon.',
                    action: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10.w,
                      runSpacing: 10.h,
                      children: [
                        FilledButton.icon(
                          onPressed: _refreshFromButton,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Refresh'),
                        ),
                        if (isAdmin)
                          OutlinedButton.icon(
                            onPressed: () => openProductForm(context),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add product'),
                          ),
                      ],
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: _buildContent(context, state, padding, isAdmin),
              );
          }
        },
      ),
    );
  }

  Widget _refreshableState(Widget child) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ProductsState state,
    double padding,
    bool isAdmin,
  ) {
    final products = state.homeProducts;
    final categories = _categories(state);
    final deals = _deals(products);
    final featured = _featured(products);
    final popular = _popular(products);
    final avgRating = products.isEmpty
        ? 0.0
        : products.fold<double>(0, (sum, p) => sum + p.rating) /
              products.length;

    return CustomScrollView(
      key: const PageStorageKey<String>('home-scroll'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(padding, 8.h, padding, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HomeIntro(
                  controller: _searchController,
                  refreshing: _refreshing,
                  onRefresh: _refreshFromButton,
                  onSearch: _submitSearch,
                ),
                SizedBox(height: 16.h),
                HomeHeroCarousel(
                  deals: deals,
                  onOpenProduct: _openProduct,
                ),
                SizedBox(height: 18.h),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.inventory_2_outlined,
                        label: 'Products',
                        value: '${max(state.homeTotal, products.length)}',
                        accent: AppColors.accentPalette[0],
                        tint: AppColors.accentSoftPalette[0],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.grid_view_rounded,
                        label: 'Categories',
                        value: '${categories.length}',
                        accent: AppColors.accentPalette[2],
                        tint: AppColors.accentSoftPalette[2],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.star_rounded,
                        label: 'Avg rating',
                        value: avgRating.toStringAsFixed(1),
                        accent: AppColors.accentPalette[3],
                        tint: AppColors.accentSoftPalette[3],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (categories.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AppSectionHeader(
              title: 'Shop by category',
              subtitle: 'Find your aisle',
              actionLabel: 'All products',
              onAction: _browseAll,
              padding: EdgeInsets.fromLTRB(padding, 22.h, padding, 10.h),
            ),
          ),
          SliverToBoxAdapter(
            child: HomeCategoryRail(
              categories: categories.take(12).toList(),
              padding: padding,
              onSelected: _openCategory,
            ),
          ),
        ],
        SliverPadding(
          padding: EdgeInsets.fromLTRB(padding, 22.h, padding, 0),
          sliver: SliverToBoxAdapter(
            child: _PromoBanner(onShop: _browseAll),
          ),
        ),
        if (featured.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AppSectionHeader(
              title: 'Featured for you',
              subtitle: 'Hand-picked favourites',
              actionLabel: 'See all',
              onAction: _browseAll,
              padding: EdgeInsets.fromLTRB(padding, 24.h, padding, 10.h),
            ),
          ),
          SliverToBoxAdapter(
            child: HomeFeaturedRail(
              products: featured,
              padding: padding,
              onOpenProduct: _openProduct,
              // Only shopper accounts can add to cart.
              onAddToCart: isAdmin ? null : _addToCart,
            ),
          ),
        ],
        if (popular.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AppSectionHeader(
              title: 'Popular right now',
              subtitle: 'Loved by shoppers',
              actionLabel: 'Browse all',
              onAction: _browseAll,
              padding: EdgeInsets.fromLTRB(padding, 24.h, padding, 10.h),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            sliver: SliverList.builder(
              itemCount: popular.length,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: HomePopularTile(
                  product: popular[index],
                  rank: index + 1,
                  onTap: () => _openProduct(popular[index]),
                  onAdd: () => _addToCart(popular[index]),
                ),
              ),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(padding, 8.h, padding, 108.h),
            child: Column(
              children: [
                Text(
                  "That's today's curated shelf.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 10.h),
                OutlinedButton.icon(
                  onPressed: _browseAll,
                  icon: const Icon(Icons.storefront_outlined),
                  label: const Text('Browse all products'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeIntro extends StatelessWidget {
  const _HomeIntro({
    required this.controller,
    required this.refreshing,
    required this.onRefresh,
    required this.onSearch,
  });

  final TextEditingController controller;
  final bool refreshing;
  final VoidCallback onRefresh;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'What are you shopping for?',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            IconButton.filledTonal(
              tooltip: 'Refresh Home',
              onPressed: refreshing ? null : onRefresh,
              icon: refreshing
                  ? SizedBox.square(
                      dimension: 18.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: scheme.primary,
                      ),
                    )
                  : Icon(Icons.refresh_rounded, size: 21.r),
              style: IconButton.styleFrom(
                minimumSize: Size(42.w, 42.h),
                maximumSize: Size(42.w, 42.h),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          onSubmitted: onSearch,
          decoration: InputDecoration(
            hintText: 'Search products, brands and more',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton(
              tooltip: 'Search',
              onPressed: () => onSearch(controller.text),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Icon(icon, color: accent, size: 16.r),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onShop});

  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.brandAccentGradient,
        ),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 18.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14.w,
            bottom: -22.h,
            child: IgnorePointer(
              child: Icon(
                Icons.local_shipping_rounded,
                size: 124.r,
                color: AppColors.onBrandTint,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 9.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.onBrandTintStrong,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        color: colors.onBrand,
                        size: 13.r,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'LIMITED TIME',
                        style: TextStyle(
                          color: colors.onBrand,
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Season of savings',
                  style: TextStyle(
                    color: colors.onBrand,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Up to 40% off top-rated tech, style picks and everyday '
                  'essentials.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onBrandMuted,
                    fontSize: 12.sp,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 12.h),
                FilledButton.icon(
                  onPressed: onShop,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.onBrand,
                    foregroundColor: AppColors.logoNavy,
                    minimumSize: Size(0, 36.h),
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  icon: Icon(Icons.local_offer_rounded, size: 14.r),
                  label: const Text('Browse deals'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
