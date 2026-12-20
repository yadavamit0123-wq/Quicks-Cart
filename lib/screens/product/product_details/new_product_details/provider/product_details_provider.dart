import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/product_details_response.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/widget_for_product_details/product_media.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/product_queries_response.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';

import '../../../../../custom/loading.dart';
import '../../../../../custom/toast_component.dart';
import '../../../../../helpers/shared_value_helper.dart';
import '../../../../../helpers/system_config.dart';
import '../../../../../presenter/cart_counter.dart';
import '../../../../../repositories/cart_repository.dart';
import '../../../../../repositories/chat_repository.dart';
import '../../../../../repositories/product_repository.dart';
import '../../../../../repositories/wishlist_repository.dart';
import '../../../../chat/chat.dart';
import '../../../../checkout/cart.dart';


class ProductDetailsProvider extends ChangeNotifier {
  final String slug;

  ProductDetailsProvider(this.slug);

  // State Variables
  bool showCopied = false;
  String appbarPriceString = ". . .";
  int currentImage = 0;
  bool isInWishList = false;
  DetailedProduct? productDetails;
  final List<ProductMedia> mediaList = [];
  final List<dynamic> productImageList = [];
  final List<dynamic> colorList = [];
  int selectedColorIndex = 0;
  final List<dynamic> selectedChoices = [];
  String choiceString = "";
  String? variant = "";
  String totalPrice = "...";
  var singlePriceString;
  int quantity = 1;
  int stock = 0;
  var stockTxt;
  
  final List<dynamic> relatedProducts = [];
  bool relatedProductInit = false;
  final List<dynamic> productFromSeller = [];
  bool topProductInit = false;
  
  // Frequently Bought and Last Viewed
  final List<dynamic> frequentlyBoughtProducts = [];
  bool frequentlyBoughtInit = false;
  final List<dynamic> lastViewedProducts = [];
  bool lastViewedInit = false;

  // Product Queries
  final List<ProductQuery> productQueries = [];
  bool productQueriesInit = false;

  // Controllers that handle business logic
  final CarouselSliderController carouselController = CarouselSliderController();
  TextEditingController quantityText = TextEditingController(text: "1");
  TextEditingController sellerChatTitleController = TextEditingController();
  TextEditingController sellerChatMessageController = TextEditingController();
  TextEditingController queryController = TextEditingController();

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    quantityText.dispose();
    sellerChatTitleController.dispose();
    sellerChatMessageController.dispose();
    queryController.dispose();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  // Helper Methods
  String formatPrice(String? price) {
    if (price == null || price.isEmpty) return '';
    if (SystemConfig.systemCurrency != null) {
      return price.replaceAll(
        SystemConfig.systemCurrency!.code!,
        SystemConfig.systemCurrency!.symbol!,
      );
    }
    return price;
  }

  // API Call Methods
  void fetchAll(BuildContext context) {
    fetchProductDetails();
    if (is_logged_in.$ == true) {
      fetchWishListCheckInfo();
      fetchLastViewedProducts();
    }
    fetchRelatedProducts();
    fetchFrequentlyBoughtProducts();
    fetchProductFromSeller();
    fetchProductQueries();
  }

  fetchProductDetails() async {
    var productDetailsResponse = await ProductRepository().getProductDetails(
      slug: slug,
      userId: user_id.$,
    );

    if (_isDisposed) return;

    if (productDetailsResponse.detailedProducts!.isNotEmpty) {
      productDetails = productDetailsResponse.detailedProducts![0];
      sellerChatTitleController.text =
      productDetailsResponse.detailedProducts![0].name!;
    }
    setProductDetailValues();
    notifyListeners();
  }

  fetchRelatedProducts() async {
    var relatedProductResponse =
    await ProductRepository().getRelatedProducts(slug: slug);
    if (_isDisposed) return;
    relatedProducts.clear();
    relatedProducts.addAll(relatedProductResponse.products!);
    relatedProductInit = true;
    notifyListeners();
  }

  fetchProductFromSeller() async {
    var topProductResponse =
    await ProductRepository().getTProductsFromSeller(slug: slug);
    if (_isDisposed) return;
    productFromSeller.clear();
    productFromSeller.addAll(topProductResponse.products!);
    topProductInit = true;
    notifyListeners();
  }

  fetchFrequentlyBoughtProducts() async {
    var response =
    await ProductRepository().getFrequentlyBoughProducts(slug: slug);
    if (_isDisposed) return;
    frequentlyBoughtProducts.clear();
    frequentlyBoughtProducts.addAll(response.products!);
    frequentlyBoughtInit = true;
    notifyListeners();
  }

  fetchLastViewedProducts() async {
    var response = await ProductRepository().lastViewProduct();
    if (_isDisposed) return;
    lastViewedProducts.clear();
    lastViewedProducts.addAll(response.products!);
    lastViewedInit = true;
    notifyListeners();
  }

  fetchProductQueries() async {
    var response = await ProductRepository().getProductQueries(slug: slug);
    if (_isDisposed) return;
    productQueries.clear();
    if (response.data != null) {
      productQueries.addAll(response.data!);
    }
    productQueriesInit = true;
    notifyListeners();
  }

  setProductDetailValues() {
    if (productDetails != null) {
      appbarPriceString = productDetails!.priceHighLow!;
      singlePriceString = productDetails!.mainPrice;
      stock = productDetails!.currentStock!;
      mediaList.clear();

      if (productDetails!.photos != null) {
        for (var photo in productDetails!.photos!) {
          mediaList.add(ProductMedia(type: 'image', url: photo.path!));
        }
      }
      if (productDetails!.videos != null) {
        for (var video in productDetails!.videos!) {
          String? thumbnail = video.thumbnail;
          if (thumbnail == null || thumbnail.isEmpty) {
            thumbnail = productDetails!.thumbnailImage;
          }
          mediaList.add(
            ProductMedia(
              type: 'hosted_video',
              url: video.path!,
              thumbnail: video.thumbnail,
            ),
          );
        }
      }
      if (productDetails!.videoLink != null) {
        for (var ytLink in productDetails!.videoLink!) {
          String? videoId = YoutubePlayer.convertUrlToId(ytLink);
          if (videoId != null && videoId.isNotEmpty) {
            bool isShort = ytLink.toString().contains('/shorts/');
            mediaList.add(
              ProductMedia(
                type: 'youtube_video',
                url: ytLink,
                thumbnail: YoutubePlayer.getThumbnail(videoId: videoId),
                isShort: isShort,
              ),
            );
          }
        }
      }

      for (var choiceOpiton in productDetails!.choiceOptions!) {
        selectedChoices.add(choiceOpiton.options![0]);
      }
      for (var color in productDetails!.colors!) {
        colorList.add(color);
      }
      setChoiceString();
      fetchAndSetVariantWiseInfo();
      notifyListeners();
    }
  }

  setChoiceString() {
    choiceString = selectedChoices.join(",").toString();
    notifyListeners();
  }

  fetchWishListCheckInfo() async {
    var wishListCheckResponse =
    await WishListRepository().isProductInUserWishList(productSlug: slug);

    if (_isDisposed) return;
    if (wishListCheckResponse.isInWishlist != null) {
      isInWishList = wishListCheckResponse.isInWishlist!;
    } else {
      isInWishList = false;
    }
    notifyListeners();
  }

  addToWishList() async {
    var wishListCheckResponse =
    await WishListRepository().add(productSlug: slug);
    isInWishList = wishListCheckResponse.isInWishlist!;
    notifyListeners();
  }

  removeFromWishList() async {
    var wishListCheckResponse =
    await WishListRepository().remove(productSlug: slug);
    isInWishList = wishListCheckResponse.isInWishlist!;
    notifyListeners();
  }

  onWishTap(BuildContext context) {
    if (is_logged_in.$ == false) {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.you_need_to_log_in,
      );
      return;
    }
    if (isInWishList) {
      isInWishList = false;
      notifyListeners();
      removeFromWishList();
    } else {
      isInWishList = true;
      notifyListeners();
      addToWishList();
    }
  }

  setQuantity(qty) {
    quantityText.text = "${qty ?? 0}";
    notifyListeners();
  }

  fetchAndSetVariantWiseInfo() async {
    var colorString = colorList.isNotEmpty
        ? colorList[selectedColorIndex].code.toString().replaceAll("#", "")
        : "";

    var variantResponse = await ProductRepository().getVariantWiseInfo(
      slug: slug,
      color: colorString,
      variants: choiceString,
      qty: quantity,
    );
    if (_isDisposed) return;
    if (variantResponse.variantData == null) return;

    stock = variantResponse.variantData?.stock ?? 0;
    stockTxt = variantResponse.variantData?.stockTxt;
    if (quantity > stock && stock > 0) {
      quantity = stock;
    }

    variant = variantResponse.variantData?.variant ?? "";
    totalPrice = variantResponse.variantData?.price ?? "";

    int pindex = 0;
    if (productDetails != null && productDetails!.photos != null) {
      productDetails!.photos!.forEach((photo) {
        if (photo.variant == variant &&
            variantResponse.variantData?.image != null &&
            variantResponse.variantData?.image != "") {
          currentImage = pindex;
          if (mediaList.isNotEmpty) {
            carouselController.jumpToPage(pindex);
          }
        }
        pindex++;
      });
    }
    setQuantity(quantity);
    notifyListeners();
  }

  reset() {
    appbarPriceString = " . . .";
    productDetails = null;
    mediaList.clear();
    currentImage = 0;
    productImageList.clear();
    colorList.clear();
    selectedChoices.clear();
    relatedProducts.clear();
    frequentlyBoughtProducts.clear();
    frequentlyBoughtInit = false;
    lastViewedProducts.clear();
    lastViewedInit = false;
    productFromSeller.clear();
    relatedProductInit = false;
    topProductInit = false;
    choiceString = "";
    variant = "";
    selectedColorIndex = 0;
    quantity = 1;
    isInWishList = false;
    sellerChatTitleController.clear();
    queryController.clear();
    productQueries.clear();
    productQueriesInit = false;
    notifyListeners();
  }

  Future<void> onPageRefresh(BuildContext context) async {
    reset();
    fetchAll(context);
  }

  onVariantChange(choiceOptionsIndex, value) {
    selectedChoices[choiceOptionsIndex] = value;
    setChoiceString();
    notifyListeners();
    fetchAndSetVariantWiseInfo();
  }

  onColorChange(index) {
    selectedColorIndex = index;
    notifyListeners();
    fetchAndSetVariantWiseInfo();
  }

  // --- Logic that interacts with UI (Dialogs/Navigations) ---

  Future<void> addToCart({
    required String mode,
    required BuildContext context,
    SnackBar? snackbar,
  }) async {
    if (productDetails == null) {
      ToastComponent.showDialog("Product details loading, please wait...");
      return;
    }
    Loading.show(context);

    if (!guest_checkout_status.$ && is_logged_in.$ == false) {
      Loading.close();
      context.go("/users/login");
      return;
    }

    final cartAddResponse = await CartRepository().getCartAddResponse(
      productDetails!.id,
      variant,
      user_id.$,
      quantity,
    );

    Loading.close();

    if (cartAddResponse.result == false) {
      ToastComponent.showDialog(cartAddResponse.message);
      return;
    }

    if (cartAddResponse.tempUserId != null &&
        cartAddResponse.tempUserId!.toString().isNotEmpty) {
      temp_user_id.$ = cartAddResponse.tempUserId.toString();
      temp_user_id.save();
    }

    if (!context.mounted) return;
    Provider.of<CartCounter>(context, listen: false).getCount();

    if (mode == "add_to_cart") {
      if (snackbar != null) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(snackbar);
      }
    } else if (mode == "buy_now") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => Cart(hasBottomnav: false)),
      );
    }
  }

  onCopyTap() {
    showCopied = true;
    notifyListeners();
  }

  onPressSendMessage(BuildContext context) async {
    if (!is_logged_in.$) {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.you_need_to_log_in,
      );
      return;
    }

    var title = sellerChatTitleController.text.toString();
    var message = sellerChatMessageController.text.toString();

    if (title == "" || message == "") {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.title_or_message_empty_warning,
      );
      return;
    }

    Loading.show(context);

    var conversationCreateResponse = await ChatRepository()
        .getCreateConversationResponse(
      productId: productDetails!.id,
      title: title,
      message: message,
    );

    Loading.close();

    if (!context.mounted) return;

    if (conversationCreateResponse.result == false) {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.could_not_create_conversation,
      );
      return;
    }

    sellerChatTitleController.clear();
    sellerChatMessageController.clear();
    notifyListeners();

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return Chat(
            conversationId: conversationCreateResponse.conversationId,
            messengerName: conversationCreateResponse.shopName,
            messengerTitle: conversationCreateResponse.title,
            messengerImage: conversationCreateResponse.shopLogo,
          );
        },
      ),
    ).then((value) {
      if (!context.mounted) return;
      reset();
      fetchAll(context);
    });
  }

  Future<void> submitProductQuery(BuildContext context) async {
    String question = queryController.text.trim();
    if (question.isEmpty) {
      ToastComponent.showDialog("Question cannot be empty");
      return;
    }

    Loading.show(context);

    var response = await ProductRepository().storeProductQuery(
      slug: slug,
      question: question,
    );

    Loading.close();

    if (!context.mounted) return;

    if (response.success == true) {
      ToastComponent.showDialog(response.message ?? "Submitted successfully");
      queryController.clear();
      fetchProductQueries();
    } else {
      ToastComponent.showDialog(response.message ?? "Failed to submit query");
    }
  }
}