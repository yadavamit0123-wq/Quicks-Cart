import 'dart:async';
import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/chat_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/chat/chat.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart' hide TextDirection;

class MessengerList extends StatefulWidget {
  const MessengerList({super.key});

  @override
  State<MessengerList> createState() => _MessengerListState();
}

class _MessengerListState extends State<MessengerList> {
  final ScrollController _scrollController = ScrollController();
  Timer? _autoRefreshTimer;
  bool _isFetching = false;
  bool _isAutoRefreshing = false;
  final List<dynamic> _list = [];
  bool _isInitial = true;
  int _page = 1;
  int? _totalData = 0;
  bool _showLoadingContainer = false;

  @override
  void initState() {
    super.initState();
    fetchData();
    _startAutoRefresh();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        if (_totalData != null && _list.length >= _totalData!) return;

        setState(() {
          _page++;
          _showLoadingContainer = true;
        });

        fetchData();
      }
    });
  }

  @override
  void dispose() {
    _stopAutoRefresh();
    _scrollController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();

    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) {
        _stopAutoRefresh();
        return;
      }

      _silentRefresh();
    });
  }

  void _stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  Future<void> _silentRefresh() async {
    if (_isInitial || _isFetching || _isAutoRefreshing) return;

    _isAutoRefreshing = true;

    try {
      final int loadedPageCount = _page < 1 ? 1 : _page;
      final List<dynamic> refreshedList = [];
      int? refreshedTotal = _totalData;
      int lastPage = loadedPageCount;

      for (int page = 1; page <= loadedPageCount; page++) {
        final response = await ChatRepository().getConversationResponse(
          page: page,
        );

        refreshedList.addAll(
          List<dynamic>.from(response.conversationItemList ?? []),
        );

        refreshedTotal = response.meta?.total ?? refreshedTotal;

        final dynamic responseLastPage = response.meta?.lastPage;
        lastPage = responseLastPage is int
            ? responseLastPage
            : int.tryParse(responseLastPage.toString()) ?? loadedPageCount;

        if (page >= lastPage) break;
      }

      if (!mounted) return;

      setState(() {
        _list
          ..clear()
          ..addAll(refreshedList);

        _totalData = refreshedTotal;
        _showLoadingContainer = false;
        _isInitial = false;

        if (_page > lastPage) {
          _page = lastPage < 1 ? 1 : lastPage;
        }
      });
    } catch (_) {
    } finally {
      _isAutoRefreshing = false;
    }
  }

  Future<void> fetchData() async {
    if (_isFetching) return;

    _isFetching = true;

    try {
      var response = await ChatRepository().getConversationResponse(
        page: _page,
      );

      if (!mounted) return;

      _list.addAll(response.conversationItemList ?? []);
      _isInitial = false;
      _totalData = response.meta?.total;
      _showLoadingContainer = false;

      setState(() {});
    } catch (_) {
      if (mounted) {
        _isInitial = false;
        _showLoadingContainer = false;
        setState(() {});
      }
    } finally {
      _isFetching = false;
    }
  }

  reset() {
    _list.clear();
    _isInitial = true;
    _totalData = 0;
    _page = 1;
    _showLoadingContainer = false;
    setState(() {});
  }

  Future<void> _onRefresh() async {
    reset();
    await fetchData();
  }

  String _formatTime(dynamic date) {
    try {
      DateTime apiDate = DateTime.parse(date.toString()).toLocal();
      DateTime now = DateTime.now();
      DateTime today = DateTime(now.year, now.month, now.day);
      DateTime yesterday = today.subtract(const Duration(days: 1));
      DateTime msgDate = DateTime(apiDate.year, apiDate.month, apiDate.day);

      if (msgDate == today) return DateFormat('hh:mm a').format(apiDate);
      if (msgDate == yesterday) return 'Yesterday';
      if (now.difference(msgDate).inDays < 7) {
        return DateFormat('EEE').format(apiDate);
      }
      return DateFormat('dd MMM').format(apiDate);
    } catch (_) {
      if (date != null) {
        String s = date.toString();
        return s.contains('T') ? s.split('T')[0] : s;
      }
      return '';
    }
  }

  Future<void> _openConversation(dynamic item) async {
    _stopAutoRefresh();

    if (item.id != null && item.senderViewed != 1) {
      try {
        await ChatRepository().updateConversationSeenStatus(
          conversationId: item.id,
        );

        item.senderViewed = 1;

        if (mounted) {
          setState(() {});
        }
      } catch (_) {}
    }

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Chat(
          conversationId: item.id,
          messengerName: item.shopName,
          messengerTitle: item.title,
          messengerImage: item.shopLogo,
        ),
      ),
    );

    if (!mounted) return;

    _startAutoRefresh();
    _silentRefresh();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: MyTheme.bgColour,
        appBar: buildAppBar(context),
        body: Stack(
          children: [
            RefreshIndicator(
              color: MyTheme.accent_color,
              backgroundColor: Colors.white,
              onRefresh: _onRefresh,
              displacement: 0,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        _buildMessengerList(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _buildLoadingContainer(),
            ),
          ],
        ),
      ),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: MyTheme.bgColour,
      scrolledUnderElevation: 0.0,
      centerTitle: false,
      leading: Builder(
        builder: (context) => IconButton(
          icon: UsefulElements.backButton(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: Text(
        AppLocalizations.of(context)!.messages_ucf,
        style: TextStyle(
          fontSize: 16,
          color: MyTheme.dark_font_grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevation: 0.0,
      titleSpacing: 0,
    );
  }

  Widget _buildMessengerList() {
    if (_isInitial && _list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: ShimmerHelper().buildListShimmer(itemCount: 8, itemHeight: 80),
      );
    } else if (_list.isNotEmpty) {
      return ListView.builder(
        itemCount: _list.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemBuilder: (context, index) => _buildMessengerItemCard(index),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 52,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),
              Text(
                LangText(context).local.no_data_is_available,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildMessengerItemCard(int index) {
    final item = _list[index];

    final bool isUnread = item.senderViewed != 1;
    final bool isReceiverRead = item.receiverViewed == 1;
    final String displayTime = _formatTime(item.date);
    final String shopName = (item.shopName ?? '').toString();
    final bool isSvg = item.shopLogo?.toLowerCase().endsWith('.svg') ?? false;
    final String initial = shopName.trim().isNotEmpty
        ? shopName.trim()[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isUnread ? Colors.white : Colors.white,
        borderRadius: BorderRadius.circular(12),
        shadowColor: Colors.black.withValues(alpha: 0.06),
        elevation: isUnread ? 3 : 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _openConversation(item),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isUnread
                    ? MyTheme.accent_color.withValues(alpha: 0.50)
                    : MyTheme.mainColor,
              ),
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade100,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: isSvg
                            ? SvgPicture.network(
                                item.shopLogo ?? '',
                                fit: BoxFit.contain,
                                placeholderBuilder: (_) => Center(
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              )
                            : CachedNetworkImage(
                                imageUrl: item.shopLogo ?? '',
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Center(
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Center(
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    if (isUnread)
                      Positioned(
                        right: -1,
                        top: -1,
                        child: Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: MyTheme.accent_color,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              shopName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isUnread
                                    ? Color(0xFF1C1C1E)
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            displayTime,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                              color: isUnread
                                  ? MyTheme.accent_color
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isUnread
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                                color: isUnread
                                    ? const Color(0xFF1C1C1E)
                                    : Colors.grey.shade500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isReceiverRead
                                ? Icons.done_all_rounded
                                : Icons.done_rounded,
                            size: 16,
                            color: isReceiverRead
                                ? MyTheme.accent_color
                                : Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingContainer() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: _showLoadingContainer ? 40 : 0,
      width: double.infinity,
      color: Colors.white,
      child: Center(
        child: Text(
          _totalData == _list.length
              ? AppLocalizations.of(context)!.no_more_items_ucf
              : AppLocalizations.of(context)!.loading_more_items_ucf,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
        ),
      ),
    );
  }
}
