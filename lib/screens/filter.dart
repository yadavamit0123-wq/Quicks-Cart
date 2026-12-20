

import 'package:active_ecommerce_cms_demo_app/custom/btn.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/reg_ex_inpur_formatter.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/brand_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/category_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/product_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/shop_repository.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/brand_square_card.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/product_card.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/shop_square_card.dart';
import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:one_context/one_context.dart';

import '../repositories/search_repository.dart';

class WhichFilter {
  final String optionKey;
  final String name;

  WhichFilter(this.optionKey, this.name);

  static List<WhichFilter> getWhichFilterList() {
    return <WhichFilter>[
      WhichFilter(
        'product',
        AppLocalizations.of(OneContext().context!)!.product_ucf,
      ),
      WhichFilter(
        'sellers',
        AppLocalizations.of(OneContext().context!)!.sellers_ucf,
      ),
      WhichFilter(
        'brands',
        AppLocalizations.of(OneContext().context!)!.brands_ucf,
      ),
    ];
  }
}

class Filter extends StatefulWidget {
  const Filter({super.key, this.selectedFilter = "product"});

  final String selectedFilter;

  @override
  State<Filter> createState() => _FilterState();
}

class _FilterState extends State<Filter> {
  final _amountValidator = RegExInputFormatter.withRegex(
    '^\$|^(0|([1-9][0-9]{0,}))(\\.[0-9]{0,})?\$',
  );

  final ScrollController _productScrollController = ScrollController();
  final ScrollController _brandScrollController = ScrollController();
  final ScrollController _shopScrollController = ScrollController();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  WhichFilter? _selectedFilter;
  String? _givenSelectedFilterOptionKey;
  String? _selectedSort = "";

  final List<WhichFilter> _whichFilterList = WhichFilter.getWhichFilterList();
  List<DropdownMenuItem<WhichFilter>>? _dropdownWhichFilterItems;

  final List<dynamic> _selectedCategories = [];
  final List<dynamic> _selectedBrands = [];

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  final List<dynamic> _filterBrandList = [];
  final List<dynamic> _filterCategoryList = [];

  final List<dynamic> _searchSuggestionList = [];
  String? _searchKey = "";

  final List<dynamic> _productList = [];
  bool _isProductInitial = true;
  int _productPage = 1;
  int? _totalProductData = 0;
  bool _showProductLoadingContainer = false;

  final List<dynamic> _brandList = [];
  bool _isBrandInitial = true;
  int _brandPage = 1;
  int? _totalBrandData = 0;
  bool _showBrandLoadingContainer = false;

  final List<dynamic> _shopList = [];
  bool _isShopInitial = true;
  int _shopPage = 1;
  int? _totalShopData = 0;
  bool _showShopLoadingContainer = false;

  double get _topSpace => 132.h;

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  void dispose() {
    _productScrollController.dispose();
    _brandScrollController.dispose();
    _shopScrollController.dispose();
    _searchController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  init() {
    _givenSelectedFilterOptionKey = widget.selectedFilter;
    _dropdownWhichFilterItems = buildDropdownWhichFilterItems(_whichFilterList);
    _selectedFilter = _dropdownWhichFilterItems![0].value;

    for (int x = 0; x < _dropdownWhichFilterItems!.length; x++) {
      if (_dropdownWhichFilterItems![x].value!.optionKey ==
          _givenSelectedFilterOptionKey) {
        _selectedFilter = _dropdownWhichFilterItems![x].value;
      }
    }

    fetchFilteredCategories();
    fetchFilteredBrands();

    if (_selectedFilter!.optionKey == "sellers") {
      fetchShopData();
    } else if (_selectedFilter!.optionKey == "brands") {
      fetchBrandData();
    } else {
      fetchProductData();
    }

    _productScrollController.addListener(() {
      if (_productScrollController.position.pixels >=
          _productScrollController.position.maxScrollExtent) {
        if ((_totalProductData ?? 0) > _productList.length &&
            !_showProductLoadingContainer) {
          setState(() {
            _productPage++;
            _showProductLoadingContainer = true;
          });
          fetchProductData();
        }
      }
    });

    _brandScrollController.addListener(() {
      if (_brandScrollController.position.pixels >=
          _brandScrollController.position.maxScrollExtent) {
        if ((_totalBrandData ?? 0) > _brandList.length &&
            !_showBrandLoadingContainer) {
          setState(() {
            _brandPage++;
            _showBrandLoadingContainer = true;
          });
          fetchBrandData();
        }
      }
    });

    _shopScrollController.addListener(() {
      if (_shopScrollController.position.pixels >=
          _shopScrollController.position.maxScrollExtent) {
        if ((_totalShopData ?? 0) > _shopList.length &&
            !_showShopLoadingContainer) {
          setState(() {
            _shopPage++;
            _showShopLoadingContainer = true;
          });
          fetchShopData();
        }
      }
    });
  }

  fetchFilteredBrands() async {
    var filteredBrandResponse = await BrandRepository().getFilterPageBrands();
    if (!mounted) return;
    _filterBrandList.addAll(filteredBrandResponse.brands!);
    setState(() {});
  }

  fetchFilteredCategories() async {
    var filteredCategoriesResponse =
    await CategoryRepository().getFilterPageCategories();
    if (!mounted) return;
    _filterCategoryList.addAll(filteredCategoriesResponse.categories!);
    setState(() {});
  }

  fetchProductData() async {
    var productResponse = await ProductRepository().getFilteredProducts(
      page: _productPage,
      name: _searchKey,
      sortKey: _selectedSort,
      brands: _selectedBrands.join(",").toString(),
      categories: _selectedCategories.join(",").toString(),
      max: _maxPriceController.text.toString(),
      min: _minPriceController.text.toString(),
    );

    if (!mounted) return;

    _productList.addAll(productResponse.products!);
    _isProductInitial = false;
    _totalProductData = productResponse.meta!.total;
    _showProductLoadingContainer = false;
    setState(() {});
  }

  fetchBrandData() async {
    var brandResponse = await BrandRepository().getBrands(
      page: _brandPage,
      name: _searchKey,
    );

    if (!mounted) return;

    _brandList.addAll(brandResponse.brands!);
    _isBrandInitial = false;
    _totalBrandData = brandResponse.meta!.total;
    _showBrandLoadingContainer = false;
    setState(() {});
  }

  fetchShopData() async {
    var shopResponse = await ShopRepository().getShops(
      page: _shopPage,
      name: _searchKey,
    );

    if (!mounted) return;

    _shopList.addAll(shopResponse.shops);
    _isShopInitial = false;
    _totalShopData = shopResponse.meta.total;
    _showShopLoadingContainer = false;
    setState(() {});
  }

  reset() {
    _searchSuggestionList.clear();
    setState(() {});
  }

  resetProductList() {
    _productList.clear();
    _isProductInitial = true;
    _totalProductData = 0;
    _productPage = 1;
    _showProductLoadingContainer = false;
    setState(() {});
  }

  resetBrandList() {
    _brandList.clear();
    _isBrandInitial = true;
    _totalBrandData = 0;
    _brandPage = 1;
    _showBrandLoadingContainer = false;
    setState(() {});
  }

  resetShopList() {
    _shopList.clear();
    _isShopInitial = true;
    _totalShopData = 0;
    _shopPage = 1;
    _showShopLoadingContainer = false;
    setState(() {});
  }

  Future<void> _onProductListRefresh() async {
    reset();
    resetProductList();
    fetchProductData();
  }

  Future<void> _onBrandListRefresh() async {
    reset();
    resetBrandList();
    fetchBrandData();
  }

  Future<void> _onShopListRefresh() async {
    reset();
    resetShopList();
    fetchShopData();
  }

  _applyProductFilter() {
    reset();
    resetProductList();
    fetchProductData();
    Navigator.of(context).pop();
  }

  _onSearchSubmit() {
    reset();

    if (_selectedFilter!.optionKey == "sellers") {
      resetShopList();
      fetchShopData();
    } else if (_selectedFilter!.optionKey == "brands") {
      resetBrandList();
      fetchBrandData();
    } else {
      resetProductList();
      fetchProductData();
    }
  }

  _onSortChange() {
    reset();
    resetProductList();
    fetchProductData();
  }

  _onWhichFilterChange() {
    if (_selectedFilter!.optionKey == "sellers") {
      resetShopList();
      fetchShopData();
    } else if (_selectedFilter!.optionKey == "brands") {
      resetBrandList();
      fetchBrandData();
    } else {
      resetProductList();
      fetchProductData();
    }
  }

  List<DropdownMenuItem<WhichFilter>> buildDropdownWhichFilterItems(
      List whichFilterList,
      ) {
    List<DropdownMenuItem<WhichFilter>> items = [];

    for (WhichFilter whichFilterItem
    in whichFilterList as Iterable<WhichFilter>) {
      items.add(
        DropdownMenuItem(
          value: whichFilterItem,
          child: Text(
            whichFilterItem.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
      app_language_rtl.$! ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        endDrawer: buildFilterDrawer(),
        key: _scaffoldKey,
        backgroundColor: MyTheme.bgColour,
        body: Stack(
          children: [
            _selectedFilter!.optionKey == 'product'
                ? buildProductList()
                : (_selectedFilter!.optionKey == 'brands'
                ? buildBrandList()
                : buildShopList()),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: buildAppBar(context),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _selectedFilter!.optionKey == 'product'
                  ? buildProductLoadingContainer()
                  : (_selectedFilter!.optionKey == 'brands'
                  ? buildBrandLoadingContainer()
                  : buildShopLoadingContainer()),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAppBar(BuildContext context) {
    return Container(
      color: MyTheme.bgColour.withValues(alpha: .95),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildTopAppbar(context),
              SizedBox(height: 8.h),
              buildBottomAppBar(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTopAppbar(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: TypeAheadField(
        suggestionsCallback: (pattern) async {
          var suggestions =
          await SearchRepository().getSearchSuggestionListResponse(
            queryKey: pattern,
            type: _selectedFilter!.optionKey,
          );
          return suggestions;
        },
        loadingBuilder: (context) {
          return Container(
            height: 40.h,
            color: Colors.white,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.loading_suggestions,
                style: TextStyle(
                  color: MyTheme.medium_grey,
                  fontSize: 12.sp,
                ),
              ),
            ),
          );
        },
        itemBuilder: (context, dynamic suggestion) {
          var subtitle =
              "${AppLocalizations.of(context)!.searched_for_all_lower} ${suggestion.count} ${AppLocalizations.of(context)!.times_all_lower}";

          if (suggestion.type != "search") {
            subtitle =
            "${suggestion.typeString} ${AppLocalizations.of(context)!.found_all_lower}";
          }

          return ListTile(
            tileColor: Colors.white,
            dense: true,
            title: Text(
              suggestion.query,
              style: TextStyle(
                fontSize: 13.sp,
                color: suggestion.type != "search"
                    ? MyTheme.accent_color
                    : MyTheme.font_grey,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(
                fontSize: 11.sp,
                color: suggestion.type != "search"
                    ? MyTheme.font_grey
                    : MyTheme.medium_grey,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
        onSelected: (dynamic suggestion) {
          _searchController.text = suggestion.query;
          _searchKey = suggestion.query;
          setState(() {});
          _onSearchSubmit();
        },
        builder: (context, controller, focusNode) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            style: TextStyle(fontSize: 13.sp),
            decoration: InputDecoration(
              prefixIcon: IconButton(
                padding: EdgeInsets.zero,
                icon: UsefulElements.backButton(context),
                onPressed: () => Navigator.of(context).pop(),
              ),
              filled: true,
              fillColor: MyTheme.white,
              suffixIcon: Icon(
                Icons.search,
                color: MyTheme.medium_grey,
                size: 20.r,
              ),
              hintText: AppLocalizations.of(context)!.search_here_ucf,
              hintStyle: TextStyle(
                fontSize: 12.sp,
                color: MyTheme.textfield_grey,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: MyTheme.mainColor,
                  width: 1.5.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: MyTheme.noColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 8.h,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildBottomAppBar(BuildContext context) {
    return Row(
      children: [
        Expanded(child: buildFilterTypeDropdown()),
        SizedBox(width: 1.w),
        Expanded(child: buildFilterButton()),
        SizedBox(width: 1.w),
        Expanded(child: buildSortButton()),
      ],
    );
  }

  Widget buildFilterTypeDropdown() {
    return Container(
      height: 36.h,
      decoration: _bottomBoxDecoration(),
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: DropdownButton<WhichFilter>(
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
        icon: Icon(
          Icons.expand_more,
          color: Colors.black54,
          size: 16.r,
        ),
        hint: Text(
          AppLocalizations.of(context)!.products_ucf,
          style: TextStyle(color: Colors.black, fontSize: 12.sp),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: TextStyle(color: Colors.black, fontSize: 12.sp),
        iconSize: 14.r,
        underline: const SizedBox(),
        value: _selectedFilter,
        items: _dropdownWhichFilterItems,
        isExpanded: true,
        onChanged: (WhichFilter? selectedFilter) {
          setState(() {
            _selectedFilter = selectedFilter;
          });
          _onWhichFilterChange();
        },
      ),
    );
  }

  Widget buildFilterButton() {
    return InkWell(
      onTap: () {
        _selectedFilter!.optionKey == "product"
            ? _scaffoldKey.currentState!.openEndDrawer()
            : ToastComponent.showDialog(
          AppLocalizations.of(context)!
              .you_can_use_sorting_while_searching_for_products,
        );
      },
      child: Container(
        height: 36.h,
        decoration: _bottomBoxDecoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_alt_outlined, size: 14.r),
            SizedBox(width: 3.w),
            Flexible(
              child: Text(
                AppLocalizations.of(context)!.filter_ucf,
                style: TextStyle(color: Colors.black, fontSize: 12.sp),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSortButton() {
    return InkWell(
      onTap: () {
        _selectedFilter!.optionKey == "product"
            ? showSortDialog()
            : ToastComponent.showDialog(
          AppLocalizations.of(context)!
              .you_can_use_filters_while_searching_for_products,
        );
      },
      child: Container(
        height: 36.h,
        decoration: _bottomBoxDecoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.swap_vert, size: 15.r),
            SizedBox(width: 3.w),
            Flexible(
              child: Text(
                AppLocalizations.of(context)!.sort_ucf,
                style: TextStyle(color: Colors.black, fontSize: 12.sp),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _bottomBoxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      border: Border.symmetric(
        vertical: BorderSide(color: MyTheme.light_grey, width: .5.w),
        horizontal: BorderSide(color: MyTheme.light_grey, width: 1.w),
      ),
    );
  }

  void showSortDialog() {
    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: app_language_rtl.$!
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: AlertDialog(
          contentPadding: EdgeInsets.fromLTRB(2.w, 16.h, 2.w, 2.h),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return RadioGroup<String>(
                groupValue: _selectedSort,
                onChanged: (value) {
                  setState(() {
                    _selectedSort = value!;
                  });
                  _onSortChange();
                  Navigator.pop(context);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Text(
                        AppLocalizations.of(context)!.sort_products_by_ucf,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                    _radioItem(
                      context,
                      value: "",
                      text: AppLocalizations.of(context)!.def_ault_ucf,
                    ),
                    _radioItem(
                      context,
                      value: "price_high_to_low",
                      text: AppLocalizations.of(context)!.price_high_to_low,
                    ),
                    _radioItem(
                      context,
                      value: "price_low_to_high",
                      text: AppLocalizations.of(context)!.price_low_to_high,
                    ),
                    _radioItem(
                      context,
                      value: "new_arrival",
                      text: AppLocalizations.of(context)!.new_arrival_ucf,
                    ),
                    _radioItem(
                      context,
                      value: "popularity",
                      text: AppLocalizations.of(context)!.popularity_ucf,
                    ),
                    _radioItem(
                      context,
                      value: "top_rated",
                      text: AppLocalizations.of(context)!.top_rated_ucf,
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            Btn.basic(
              child: Text(
                AppLocalizations.of(context)!.close_all_capital,
                style: TextStyle(
                  color: MyTheme.medium_grey,
                  fontSize: 13.sp,
                ),
              ),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _radioItem(
      BuildContext context, {
        required String value,
        required String text,
      }) {
    return RadioListTile<String>(
      dense: true,
      value: value,
      activeColor: MyTheme.font_grey,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        text,
        style: TextStyle(fontSize: 13.sp),
      ),
    );
  }

  Widget buildProductList() {
    if (_isProductInitial && _productList.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: _topSpace),
        child: ShimmerHelper().buildProductGridShimmer(
          scontroller: _productScrollController,
        ),
      );
    }

    if (_productList.isEmpty && _totalProductData == 0) {
      return _emptyList(AppLocalizations.of(context)!.no_product_is_available);
    }

    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: MyTheme.accent_color,
      onRefresh: _onProductListRefresh,
      child: CustomScrollView(
        controller: _productScrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              18.w,
              _topSpace + 10.h,
              18.w,
              _showProductLoadingContainer ? 52.h : 10.h,
            ),
            sliver: SliverMasonryGrid.count(
              childCount: _productList.length,
              crossAxisCount: 2,
              mainAxisSpacing: 14.h,
              crossAxisSpacing: 14.w,
              itemBuilder: (context, index) {
                return ProductCard(
                  id: _productList[index].id,
                  slug: _productList[index].slug,
                  image: _productList[index].thumbnailImage,
                  name: _productList[index].name,
                  mainPrice: _productList[index].mainPrice,
                  strokedPrice: _productList[index].strokedPrice,
                  hasDiscount: _productList[index].hasDiscount,
                  discount: _productList[index].discount,
                  isWholesale: _productList[index].isWholesale,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBrandList() {
    if (_isBrandInitial && _brandList.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: _topSpace),
        child: ShimmerHelper().buildSquareGridShimmer(
          scontroller: _brandScrollController,
        ),
      );
    }

    if (_brandList.isEmpty && _totalBrandData == 0) {
      return _emptyList(AppLocalizations.of(context)!.no_brand_is_available);
    }

    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: MyTheme.accent_color,
      onRefresh: _onBrandListRefresh,
      child: GridView.builder(
        controller: _brandScrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        itemCount: _brandList.length,
        padding: EdgeInsets.fromLTRB(
          18.w,
          _topSpace + 20.h,
          18.w,
          _showBrandLoadingContainer ? 52.h : 10.h,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14.w,
          mainAxisSpacing: 14.h,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          return BrandSquareCard(
            id: _brandList[index].id,
            slug: _brandList[index].slug,
            image: _brandList[index].logo,
            name: _brandList[index].name,
          );
        },
      ),
    );
  }

  Widget buildShopList() {
    if (_isShopInitial && _shopList.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: _topSpace),
        child: ShimmerHelper().buildSquareGridShimmer(
          scontroller: _shopScrollController,
        ),
      );
    }

    if (_shopList.isEmpty && _totalShopData == 0) {
      return _emptyList(AppLocalizations.of(context)!.no_shop_is_available);
    }

    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: MyTheme.accent_color,
      onRefresh: _onShopListRefresh,
      child: GridView.builder(
        controller: _shopScrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        itemCount: _shopList.length,
        padding: EdgeInsets.fromLTRB(
          18.w,
          _topSpace + 0.h,
          18.w,
          _showShopLoadingContainer ? 52.h : 0.h,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14.w,
          mainAxisSpacing: 14.h,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) {
          return ShopSquareCard(
            id: _shopList[index].id,
            shopSlug: _shopList[index].slug,
            image: _shopList[index].logo,
            name: _shopList[index].name,
            stars: double.parse(_shopList[index].rating.toString()),
          );
        },
      ),
    );
  }

  Widget _emptyList(String text) {
    return RefreshIndicator(
      onRefresh: _selectedFilter!.optionKey == 'product'
          ? _onProductListRefresh
          : (_selectedFilter!.optionKey == 'brands'
          ? _onBrandListRefresh
          : _onShopListRefresh),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: Padding(
                padding: EdgeInsets.only(top: _topSpace),
                child: Center(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: MyTheme.font_grey,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildProductLoadingContainer() {
    return _bottomLoading(
      visible: _showProductLoadingContainer,
      text: _totalProductData == _productList.length
          ? AppLocalizations.of(context)!.no_more_products_ucf
          : AppLocalizations.of(context)!.loading_more_products_ucf,
    );
  }

  Widget buildBrandLoadingContainer() {
    return _bottomLoading(
      visible: _showBrandLoadingContainer,
      text: _totalBrandData == _brandList.length
          ? AppLocalizations.of(context)!.no_more_brands_ucf
          : AppLocalizations.of(context)!.loading_more_brands_ucf,
    );
  }

  Widget buildShopLoadingContainer() {
    return _bottomLoading(
      visible: _showShopLoadingContainer,
      text: _totalShopData == _shopList.length
          ? AppLocalizations.of(context)!.no_more_shops_ucf
          : AppLocalizations.of(context)!.loading_more_shops_ucf,
    );
  }

  Widget _bottomLoading({
    required bool visible,
    required String text,
  }) {
    return Container(
      height: visible ? 36.h : 0,
      width: double.infinity,
      color: Colors.white,
      child: Center(
        child: Text(
          text,
          style: TextStyle(fontSize: 12.sp, color: MyTheme.font_grey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget buildFilterDrawer() {
    return Directionality(
      textDirection:
      app_language_rtl.$! ? TextDirection.rtl : TextDirection.ltr,
      child: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.price_range_ucf,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _priceField(
                            controller: _minPriceController,
                            hint:
                            AppLocalizations.of(context)!.minimum_ucf,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          child: Text(
                            "-",
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ),
                        Expanded(
                          child: _priceField(
                            controller: _maxPriceController,
                            hint:
                            AppLocalizations.of(context)!.maximum_ucf,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _drawerTitle(AppLocalizations.of(context)!.categories_ucf),
                    _filterCategoryList.isEmpty
                        ? _drawerEmpty(
                      AppLocalizations.of(context)!
                          .no_category_is_available,
                    )
                        : buildFilterCategoryList(),
                    _drawerTitle(AppLocalizations.of(context)!.brands_ucf),
                    _filterBrandList.isEmpty
                        ? _drawerEmpty(
                      AppLocalizations.of(context)!
                          .no_brand_is_available,
                    )
                        : buildFilterBrandsList(),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          minimumSize: Size(double.infinity, 42.h),
                        ),
                        onPressed: () {
                          _minPriceController.clear();
                          _maxPriceController.clear();
                          setState(() {
                            _selectedCategories.clear();
                            _selectedBrands.clear();
                          });
                        },
                        child: Text(
                          AppLocalizations.of(context)!.clear_all_capital,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          minimumSize: Size(double.infinity, 42.h),
                        ),
                        onPressed: () {
                          var min = _minPriceController.text.toString();
                          var max = _maxPriceController.text.toString();
                          bool apply = true;

                          if (min != "" && max != "") {
                            final minValue = double.tryParse(min) ?? 0;
                            final maxValue = double.tryParse(max) ?? 0;

                            if (maxValue < minValue) {
                              ToastComponent.showDialog(
                                AppLocalizations.of(context)!
                                    .filter_screen_min_max_warning,
                              );
                              apply = false;
                            }
                          }

                          if (apply) {
                            _applyProductFilter();
                          }
                        },
                        child: Text(
                          AppLocalizations.of(context)!.apply_all_capital,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priceField({
    required TextEditingController controller,
    required String hint,
  }) {
    return SizedBox(
      height: 34.h,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [_amountValidator],
        style: TextStyle(fontSize: 12.sp),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 12.sp,
            color: MyTheme.textfield_grey,
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: MyTheme.textfield_grey,
              width: 1.w,
            ),
            borderRadius: BorderRadius.all(Radius.circular(4.r)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: MyTheme.textfield_grey,
              width: 1.5.w,
            ),
            borderRadius: BorderRadius.all(Radius.circular(4.r)),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
        ),
      ),
    );
  }

  Widget _drawerTitle(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 4.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _drawerEmpty(String text) {
    return SizedBox(
      height: 80.h,
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: MyTheme.font_grey,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }

  Widget buildFilterBrandsList() {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      children: <Widget>[
        ..._filterBrandList.map(
              (brand) => CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            title: Text(
              brand.name,
              style: TextStyle(fontSize: 13.sp),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            value: _selectedBrands.contains(brand.id),
            onChanged: (bool? value) {
              if (value!) {
                setState(() {
                  _selectedBrands.add(brand.id);
                });
              } else {
                setState(() {
                  _selectedBrands.remove(brand.id);
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget buildFilterCategoryList() {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      children: <Widget>[
        ..._filterCategoryList.map(
              (category) => CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            title: Text(
              category.name,
              style: TextStyle(fontSize: 13.sp),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            value: _selectedCategories.contains(category.id),
            onChanged: (bool? value) {
              if (value!) {
                setState(() {
                  _selectedCategories.clear();
                  _selectedCategories.add(category.id);
                });
              } else {
                setState(() {
                  _selectedCategories.remove(category.id);
                });
              }
            },
          ),
        ),
      ],
    );
  }
}