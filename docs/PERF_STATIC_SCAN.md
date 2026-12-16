# Static performance scan inventory

Generated on 2026-12-11 from `scripts/perf_check.sh`. This records all literal matches for the script patterns, including benign matches that need human context review. It is not a list of confirmed defects.

## Scroll/list/image/rendering static matches

```text
lib/widgets/app_network_image.dart:33:      child = CachedNetworkImage(
lib/widgets/app_network_image.dart:50:      return ClipRRect(borderRadius: borderRadius!, child: child);
lib/utils/interceptors.dart:755:      child: BackdropFilter(
lib/utils/interceptors.dart:937:          child: SingleChildScrollView(
lib/utils/interceptors.dart:1220:        return AnimatedOpacity(
lib/utils/interceptors.dart:1242:                BoxShadow(
lib/utils/interceptors.dart:1633:              BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 4),
lib/widgets/app_button_widget.dart:123:          boxShadow: [shadow ?? const BoxShadow(color: Colors.transparent)],
lib/utils/extensions.dart:239:              child: Opacity(
lib/utils/extensions.dart:241:                child: Image.network(
lib/utils/app_build_methods.dart:8:Widget buildCachedNetworkImage(
lib/utils/app_build_methods.dart:17:  return CachedNetworkImage(
lib/features/reviews/view/product_reviews_screen.dart:36:      body: ListView(
lib/widgets/glass_surface.dart:55:          BoxShadow(
lib/widgets/glass_surface.dart:62:      child: ClipRRect(
lib/widgets/glass_surface.dart:64:        child: BackdropFilter(
lib/features/settings/view/settings_screen.dart:44:      body: ListView(
lib/features/wishlist/view/wishlist_screen.dart:42:      body: ListView(
lib/features/wishlist/view/wishlist_screen.dart:66:            shrinkWrap: true,
lib/features/wishlist/view/wishlist_screen.dart:68:            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
lib/features/payment/view/payment_screen.dart:74:          body: ListView(
lib/features/products_list/view/products_list_screen.dart:69:        child: SingleChildScrollView(
lib/features/products_list/view/products_list_screen.dart:163:      body: ListView(
lib/features/products_list/view/products_list_screen.dart:194:                            shrinkWrap: true,
lib/features/products_list/view/products_list_screen.dart:197:                                SliverGridDelegateWithFixedCrossAxisCount(
lib/features/home/widgets/home_search_bar.dart:44:                  BoxShadow(
lib/features/home/widgets/home_app_bar.dart:109:      precacheImage(CachedNetworkImageProvider(banner.imageUrl), context);
lib/features/home/widgets/home_app_bar.dart:324:        child: BackdropFilter(
lib/features/home/widgets/home_app_bar.dart:366:                              Opacity(
lib/features/home/widgets/home_app_bar.dart:438:                            child: Opacity(
lib/features/rewards/view/rewards_dashboard_screen.dart:101:              child: ListView(
lib/features/home/widgets/immersive_banner.dart:146:        child: ClipRRect(
lib/features/home/widgets/immersive_banner.dart:223:                  child: ClipRRect(
lib/features/home/widgets/banner_slide.dart:155:    Widget image = Opacity(
lib/features/home/widgets/banner_slide.dart:165:            child: CachedNetworkImage(
lib/features/home/widgets/banner_slide.dart:226:          return Opacity(
lib/features/rewards/view/earn_points_screen.dart:48:              child: ListView(
lib/features/rewards/view/rewards_history_screen.dart:83:              child: ListView(
lib/features/home/widgets/glass_icon_widget.dart:60:                  child: BackdropFilter(
lib/features/home/widgets/home_feed_tab.dart:111:      child: CustomScrollView(
lib/features/home/widgets/home_feed_tab.dart:154:            sliver: SliverList.list(
lib/features/home/widgets/home_feed_tab.dart:233:              return SliverList.builder(
lib/features/search/view/search_screen.dart:98:      body: ListView(
lib/features/search/view/search_screen.dart:246:                              shrinkWrap: true,
lib/features/search/view/search_screen.dart:249:                                  SliverGridDelegateWithFixedCrossAxisCount(
lib/features/home/widgets/location_pill.dart:38:        child: ClipRRect(
lib/features/home/widgets/location_pill.dart:40:          child: BackdropFilter(
lib/features/home/widgets/home_products_section.dart:82:                shrinkWrap: true,
lib/features/home/widgets/home_products_section.dart:85:                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
lib/features/signup/widgets/otp_input_field.dart:101:              Opacity(
lib/features/signup/widgets/otp_input_field.dart:188:                                            BoxShadow(
lib/features/profile/view/edit_profile_screen.dart:58:      body: ListView(
lib/features/signup/view/signup_otp_screen.dart:129:              return SingleChildScrollView(
lib/features/signup/view/signup_otp_screen.dart:223:                                        BoxShadow(
lib/features/signup/view/signup_otp_screen.dart:231:                                    child: ClipRRect(
lib/features/signup/view/signup_otp_screen.dart:234:                                      child: BackdropFilter(
lib/features/product/view/product_detail_screen.dart:153:          body: SingleChildScrollView(
lib/features/product/view/product_detail_screen.dart:162:                    child: CachedNetworkImage(
lib/features/signup/view/signup_profile_screen.dart:81:        child: SingleChildScrollView(
lib/features/splashscreen/view/splashscreen.dart:48:            Opacity(
lib/features/profile/view/profile_screen.dart:31:      body: ListView(
lib/features/checkout/view/checkout_screen.dart:39:          return ListView(
lib/features/orders/view/my_orders_screen.dart:23:      body: ListView(
lib/features/categories/widgets/brands_pane.dart:87:              : ListView(
lib/features/home/sections/category_tile.dart:102:                    child: ClipRRect(
lib/features/home/sections/category_tile.dart:107:                          CachedNetworkImage(
lib/features/product/widgets/product_action_bar.dart:77:          BoxShadow(
lib/features/login/view/login_screen.dart:69:      body: SingleChildScrollView(
lib/features/categories/widgets/category_pane.dart:30:      child: CustomScrollView(
lib/features/categories/widgets/category_pane.dart:35:            sliver: SliverList(
lib/features/categories/widgets/category_pane.dart:73:            sliver: SliverGrid(
lib/features/categories/widgets/category_pane.dart:74:              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
lib/features/categories/widgets/category_pane.dart:112:      child: ClipRRect(
lib/features/product_detail/view/product_detail_screen.dart:122:                  ListView(
lib/features/product_detail/view/product_detail_screen.dart:130:                              ? CachedNetworkImage(
lib/features/home/sections/home_product_card.dart:79:                      child: CachedNetworkImage(
lib/features/home/sections/editorial_journal_section.dart:59:                        child: ClipRRect(
lib/features/home/sections/editorial_journal_section.dart:64:                              CachedNetworkImage(
lib/features/home/sections/editorial_journal_section.dart:77:                                child: ClipRRect(
lib/features/home/sections/editorial_journal_section.dart:80:                                  child: BackdropFilter(
lib/features/home/sections/top_categories_section.dart:88:      precacheImage(CachedNetworkImageProvider(cat.imageUrl), context);
lib/features/notifications/view/notifications_screen.dart:46:      body: ListView(
lib/features/home/sections/wishlist_banner_section.dart:54:                        CachedNetworkImage(
lib/features/home/sections/new_arrivals_promo_section.dart:70:                              CachedNetworkImage(
lib/features/home/sections/category_tiles_section.dart:58:                          child: ClipRRect(
lib/features/home/sections/category_tiles_section.dart:60:                            child: CachedNetworkImage(
lib/features/home/sections/limelight_and_arrivals_section.dart:51:                          child: ClipRRect(
lib/features/home/sections/limelight_and_arrivals_section.dart:53:                            child: CachedNetworkImage(
lib/features/notifications/widgets/notifications_filter_bar.dart:33:          child: SingleChildScrollView(
lib/features/home/sections/brands_to_know_section.dart:62:                            child: ClipRRect(
lib/features/home/sections/brands_to_know_section.dart:64:                              child: CachedNetworkImage(
lib/features/home/sections/trust_service_section.dart:88:                    child: CachedNetworkImage(
lib/features/add_address/view/add_new_address_screen.dart:97:        child: ListView(
```

## Async/controller/heavy-work static matches

```text
lib/widgets/phone_number_field.dart:19:  final TextEditingController controller;
lib/widgets/glass_nav_bar.dart:42:  late final AnimationController _springController;
lib/widgets/glass_nav_bar.dart:58:    _springController = AnimationController.unbounded(vsync: this)
lib/widgets/glass_nav_bar.dart:59:      ..addListener(() {
lib/widgets/app_custom_switch.dart:24:  late final AnimationController _animController;
lib/widgets/app_custom_switch.dart:30:    _animController = AnimationController(
lib/widgets/lumora_text_field.dart:28:  final TextEditingController? controller;
lib/widgets/app_custom_text_field.dart:15:  final FocusNode? focusNode;
lib/widgets/app_custom_text_field.dart:20:  final TextEditingController? controller;
lib/widgets/otp_code_field.dart:29:  final _controllers = List.generate(6, (_) => TextEditingController());
lib/widgets/otp_code_field.dart:30:  final _nodes = List.generate(6, (_) => FocusNode());
lib/data/mock/data_audit.dart:31:    final bestsellers = mockProducts.where((p) => p.isBestseller).length;
lib/data/mock/data_audit.dart:32:    final newArrivals = mockProducts.where((p) => p.isNewArrival).length;
lib/data/mock/data_audit.dart:33:    final trending = mockProducts.where((p) => p.isTrending).length;
lib/data/mock/data_audit.dart:34:    final featuredBrands = mockBrands.where((b) => b.isFeatured).length;
lib/utils/interceptors.dart:62:    final indexOfFileName = trace.indexOf(RegExp('[A-Za-z]+.dart'));
lib/utils/interceptors.dart:70:    final indexOfFunction = subStr.indexOf(RegExp('[A-Za-z0-9]'));
lib/utils/interceptors.dart:611:  final _scrollController = ScrollController();
lib/utils/interceptors.dart:614:  final _searchController = TextEditingController();
lib/utils/interceptors.dart:626:    _searchController.addListener(_onSearchChanged);
lib/utils/interceptors.dart:1050:                  final visibleEntries = allEntries.where((e) {
lib/utils/interceptors.dart:1313:        AppStackInterceptorBuilder._logEntriesNotifier.value.where((e) {
lib/utils/validators.dart:7:    final digits = raw.replaceAll(RegExp(r'\D'), '');
lib/utils/validators.dart:9:      return RegExp(r'^[6-9]\d{9}$').hasMatch(digits);
lib/utils/validators.dart:11:    return RegExp(r'^\d{7,15}$').hasMatch(digits);
lib/utils/validators.dart:15:    final digits = raw.replaceAll(RegExp(r'\D'), '');
lib/utils/date_picker.dart:51:  final formattedDate = DateFormat('yyyy-MM-dd').format(date ?? DateTime.now());
lib/data/mock/mock_product_detail_repository.dart:18:          .where((product) => product.name != excludeTitle)
lib/utils/extensions.dart:84:  final regexExp = RegExp("[\u0621-\u064A]+");
lib/utils/extensions.dart:664:        return "Today, ${DateFormat(todayTimeFormat).format(this)}";
lib/utils/extensions.dart:667:        return "Yesterday, ${DateFormat(yesterdayTimeFormat).format(this)}";
lib/utils/extensions.dart:669:      return DateFormat(format).format(this);
lib/features/categories/widgets/brands_pane.dart:30:  final _searchController = TextEditingController();
lib/features/categories/widgets/brands_pane.dart:31:  final _scrollController = ScrollController();
lib/data/mock/mock_catalog_repository.dart:32:    final categories = mockCategories.where((c) => c.isParent).toList()
lib/data/mock/mock_catalog_repository.dart:33:      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
lib/data/mock/mock_catalog_repository.dart:57:    return mockCategories.where((c) => c.parentId == parentId).toList()
lib/data/mock/mock_catalog_repository.dart:58:      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
lib/data/mock/mock_catalog_repository.dart:87:    return mockBrands.where((b) => b.isFeatured).toList();
lib/data/mock/mock_catalog_repository.dart:107:    var list = _products.where((p) {
lib/data/mock/mock_catalog_repository.dart:153:        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
lib/data/mock/mock_catalog_repository.dart:155:        list.sort((a, b) => a.price.compareTo(b.price));
lib/data/mock/mock_catalog_repository.dart:157:        list.sort((a, b) => b.price.compareTo(a.price));
lib/data/mock/mock_catalog_repository.dart:159:        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
lib/data/mock/mock_catalog_repository.dart:161:        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
lib/data/mock/mock_catalog_repository.dart:179:        .where((product) => product.isActive)
lib/data/mock/mock_catalog_repository.dart:183:    final categoryProducts = products.where((product) {
lib/data/mock/mock_catalog_repository.dart:188:    final brandProducts = products.where((product) {
lib/data/mock/mock_catalog_repository.dart:199:    final filtered = base.where((product) {
lib/data/mock/mock_catalog_repository.dart:211:        filtered.sort((a, b) => a.price.compareTo(b.price));
lib/data/mock/mock_catalog_repository.dart:213:        filtered.sort((a, b) => b.price.compareTo(a.price));
lib/data/mock/mock_catalog_repository.dart:215:        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
lib/data/mock/mock_catalog_repository.dart:217:        filtered.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
lib/data/mock/mock_catalog_repository.dart:268:    return mockProducts.where((p) => p.isBestseller).toList();
lib/data/mock/mock_catalog_repository.dart:274:    return mockProducts.where((p) => p.isNewArrival).toList();
lib/data/mock/mock_catalog_repository.dart:280:    return mockProducts.where((p) => p.isTrending).toList();
lib/data/mock/mock_catalog_repository.dart:295:        .where((p) =>
lib/data/mock/mock_catalog_repository.dart:347:    return mockProducts.where((p) => p.id != productId).take(2).toList();
lib/features/products_list/view/products_list_screen.dart:124:    final list = products.where((p) {
lib/features/products_list/view/products_list_screen.dart:137:      list.sort((a, b) => a.price.compareTo(b.price));
lib/features/products_list/view/products_list_screen.dart:139:      list.sort((a, b) => b.price.compareTo(a.price));
lib/features/products_list/view/products_list_screen.dart:141:      list.sort((a, b) => b.rating.compareTo(a.rating));
lib/configs/app_configs.dart:23:    final json = jsonDecode(raw) as Map<String, dynamic>;
lib/configs/app_configs.dart:65:      if (hex is! String || !RegExp(r'^#?[0-9A-Fa-f]{6,8}$').hasMatch(hex)) {
lib/features/categories/widgets/category_pane.dart:23:        .where((c) => c.parentId == parentCategory.id)
lib/features/categories/widgets/category_pane.dart:25:      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
lib/features/home/view_model/home_scroll_controller.dart:3:class HomeScrollController {
lib/features/home/view_model/home_scroll_controller.dart:4:  HomeScrollController({ScrollController? scrollController})
lib/features/home/view_model/home_scroll_controller.dart:5:      : scrollController = scrollController ?? ScrollController() {
lib/features/home/view_model/home_scroll_controller.dart:6:    this.scrollController.addListener(_updateProgress);
lib/features/home/view_model/home_scroll_controller.dart:9:  final ScrollController scrollController;
lib/features/splashscreen/widgets/splash_bottom_ritual_section.dart:22:  late final AnimationController _controller;
lib/features/splashscreen/widgets/splash_bottom_ritual_section.dart:27:    _controller = AnimationController(
lib/features/add_address/view/add_new_address_screen.dart:22:  final _pincodeController = TextEditingController();
lib/features/add_address/view/add_new_address_screen.dart:23:  final _houseController = TextEditingController();
lib/features/add_address/view/add_new_address_screen.dart:24:  final _roadController = TextEditingController();
lib/features/add_address/view/add_new_address_screen.dart:25:  final _nameController = TextEditingController();
lib/features/add_address/view/add_new_address_screen.dart:26:  final _phoneController = TextEditingController();
lib/features/add_address/view/add_new_address_screen.dart:69:    required TextEditingController controller,
lib/features/home/sections/category_tile.dart:32:  late final AnimationController _enterController;
lib/features/home/sections/category_tile.dart:39:    _enterController = AnimationController(
lib/features/home/sections/top_categories_section.dart:121:        .where((c) => c.isTopCategory)
lib/features/home/sections/top_categories_section.dart:123:      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
lib/features/login/widgets/login_phone_form.dart:20:  final TextEditingController phoneController;
lib/features/signup/widgets/otp_input_field.dart:20:  final TextEditingController controller;
lib/features/signup/widgets/otp_input_field.dart:21:  final FocusNode focusNode;
lib/features/signup/widgets/otp_input_field.dart:33:  late final AnimationController _shakeController;
lib/features/signup/widgets/otp_input_field.dart:40:    _shakeController = AnimationController(
lib/features/signup/widgets/otp_input_field.dart:45:    widget.focusNode.addListener(_onFocusChange);
lib/features/signup/widgets/otp_input_field.dart:46:    widget.controller.addListener(_onTextChange);
lib/features/login/widgets/login_form_section.dart:24:  final _emailController = TextEditingController();
lib/features/login/widgets/login_form_section.dart:25:  final _passwordController = TextEditingController();
lib/features/categories/view_model/shop_view_model.dart:37:      _catalog.categories.where((c) => c.isParent).toList()
lib/features/categories/view_model/shop_view_model.dart:38:        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
lib/features/categories/view_model/shop_view_model.dart:44:    final list = _catalog.brands.where((b) {
lib/features/categories/view_model/shop_view_model.dart:49:    list.sort((a, b) => a.name.compareTo(b.name));
lib/features/categories/view_model/shop_view_model.dart:67:    _debounce = Timer(const Duration(milliseconds: 250), () {
lib/features/signup/widgets/signup_form_section.dart:22:  final _nameController = TextEditingController();
lib/features/signup/widgets/signup_form_section.dart:23:  final _emailController = TextEditingController();
lib/features/signup/widgets/signup_form_section.dart:24:  final _phoneController = TextEditingController();
lib/features/signup/widgets/signup_form_section.dart:25:  final _passwordController = TextEditingController();
lib/features/signup/widgets/signup_form_section.dart:26:  final _confirmController = TextEditingController();
lib/features/home/widgets/immersive_banner.dart:32:  late final AnimationController _storyController;
lib/features/home/widgets/immersive_banner.dart:41:    _pageController.addListener(_updatePagePosition);
lib/features/home/widgets/immersive_banner.dart:42:    _storyController = AnimationController(
lib/features/home/widgets/immersive_banner.dart:70:    viewModel.activeBannerIndex.addListener(_handleActiveIndexChanged);
lib/features/home/widgets/banner_slide.dart:41:  late final AnimationController _entryController;
lib/features/home/widgets/banner_slide.dart:42:  late final AnimationController _zoomController;
lib/features/home/widgets/banner_slide.dart:51:    _entryController = AnimationController(
lib/features/home/widgets/banner_slide.dart:55:    _zoomController = AnimationController(
lib/features/home/widgets/banner_slide.dart:325:  late final AnimationController _controller;
lib/features/home/widgets/banner_slide.dart:330:    _controller = AnimationController(
lib/features/login/view/login_screen.dart:24:  final _phoneController = TextEditingController();
lib/features/home/widgets/home_feed_tab.dart:39:  final _scrollController = HomeScrollController();
lib/features/home/widgets/home_feed_tab.dart:109:    return PrimaryScrollController(
lib/features/signup/view_model/otp_view_model.dart:14:    _startTimer();
lib/features/signup/view_model/otp_view_model.dart:48:  void _startTimer() {
lib/features/signup/view_model/otp_view_model.dart:53:      syncTimer();
lib/features/signup/view_model/otp_view_model.dart:58:  void syncTimer() {
lib/features/signup/view_model/otp_view_model.dart:72:    final digits = value.replaceAll(RegExp(r'\D'), '');
lib/features/signup/view_model/otp_view_model.dart:137:      _startTimer();
lib/features/signup/view/signup_profile_screen.dart:21:  final _nameController = TextEditingController();
lib/features/signup/view/signup_profile_screen.dart:22:  final _emailController = TextEditingController();
lib/features/signup/view/signup_profile_screen.dart:23:  final _dobController = TextEditingController();
lib/features/signup/view/signup_profile_screen.dart:48:        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
lib/features/signup/view/signup_screen.dart:21:  final _phoneController = TextEditingController();
lib/features/signup/view/signup_otp_screen.dart:33:  late final TextEditingController _controller;
lib/features/signup/view/signup_otp_screen.dart:34:  late final FocusNode _focusNode;
lib/features/signup/view/signup_otp_screen.dart:35:  late final AnimationController _floatController;
lib/features/signup/view/signup_otp_screen.dart:43:    _controller = TextEditingController();
lib/features/signup/view/signup_otp_screen.dart:44:    _focusNode = FocusNode();
lib/features/signup/view/signup_otp_screen.dart:45:    _floatController = AnimationController(
lib/features/signup/view/signup_otp_screen.dart:54:      _vm.syncTimer();
lib/features/payment/view/payment_screen.dart:42:  final _upiController = TextEditingController();
lib/features/rewards/view/rewards_history_screen.dart:198:                                  .where(
lib/features/search/view/search_screen.dart:28:  final _searchController = TextEditingController();
lib/features/demo_listing/view/demo_listing_screen.dart:16:  final ScrollController _scrollController = ScrollController();
lib/features/rewards/view/rewards_dashboard_screen.dart:220:                          .where(
lib/features/profile/view/edit_profile_screen.dart:20:  final _nameController = TextEditingController(text: 'Ananya Sharma');
lib/features/profile/view/edit_profile_screen.dart:22:      TextEditingController(text: 'ananya.sharma@lumora.in');
lib/features/profile/view/edit_profile_screen.dart:23:  final _dobController = TextEditingController(text: '14/08/1997');
lib/features/product_detail/widgets/similar_products_section.dart:29:        .where((p) => p.name != excludeTitle)
lib/features/notifications/view/notifications_screen.dart:63:                      .where(
```

## Largest checked-in assets

```text
96	brands/lumora/assets/splash.jpg
96	assets/images/splash_bg.jpg
16	brands/lumoraAtelier/assets/splash.png
16	assets/images/error-icon.png
12	brands/lumoraAtelier/assets/icon.png
12	brands/lumora/assets/icon.png
4	brands/lumoraAtelier/store/README.md
4	brands/lumoraAtelier/key.properties.example
4	brands/lumoraAtelier/brand.json
4	brands/lumoraAtelier/assets/logo_dark.svg
4	brands/lumoraAtelier/assets/logo.svg
4	brands/lumora/store/README.md
4	brands/lumora/key.properties.example
4	brands/lumora/brand.json
4	brands/lumora/assets/logo_dark.svg
4	brands/lumora/assets/logo.svg
4	brands/clients.json
4	brands/_template/README.md
4	assets/svgs/tick-white.svg
4	assets/svgs/lumora_emblem_dark.svg
4	assets/svgs/lumora_emblem.svg
4	assets/svgs/google_icon.svg
```
