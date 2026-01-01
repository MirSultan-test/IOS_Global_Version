import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../features/online_printer/provider/shop_provider.dart';

class CustomSearchBar extends StatefulWidget {
  final String title;
  final String selectedShop;
  final TabController tabController;
  final FocusNode? focusNode; // ← optional external focus

  const CustomSearchBar({
    super.key,
    this.title = '',
    required this.selectedShop,
    required this.tabController,
    this.focusNode,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();

  late List<String> filters;
  late String orderNumberKey;
  late String recipientAddressKey;
  late String accountNameKey;
  late String productKey;
  late String amountKey;

  Set<String> selectedFilters = {};
  bool showFilters = false;
  List<Map<String, dynamic>> _progressiveFiltered = [];
  late final FocusNode _focusNode;

  bool _didInitDependencies = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller.addListener(_performSearch);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitDependencies) {
      final loc = AppLocalizations.of(context)!;

      recipientAddressKey = loc.address;
      orderNumberKey = loc.orderNumber;
      accountNameKey = loc.name;
      productKey = loc.product;
      amountKey = loc.amount;

      filters = [
        recipientAddressKey,
        orderNumberKey,
        accountNameKey,
        productKey,
        amountKey,
      ];

      _didInitDependencies = true;
    }
  }

  Map<int, List<Map<String, dynamic>>> _tabFiltered = {};

  void _performSearch() {
    final provider = context.read<ShopProvider>();
    final searchText = _controller.text.trim().toLowerCase();

    // Update isSearching
    provider.setSearching(searchText.isNotEmpty);

    // ✅ Get base orders depending on shop & tab
    List<dynamic> ordersDynamic = [];
    final currentTab = widget.tabController.index;

    if (widget.selectedShop == "TikTok") {
      switch (currentTab) {
        case 0:
          ordersDynamic = provider.awaitingShipment;
          break;
        case 1:
          ordersDynamic = provider.shipping;
          break;
        case 2:
          ordersDynamic = provider.onTheWay;
          break;
        case 3:
          ordersDynamic = provider.printed;
          break;
        case 4:
          ordersDynamic = provider.delivered;
          break;
        case 5:
          ordersDynamic = provider.cancelled;
          break;
      }
    } else if (widget.selectedShop == "Lazada") {
      switch (currentTab) {
        case 0:
          ordersDynamic = provider.awaitingShipmentL;
          break;
        case 1:
          ordersDynamic = provider.packedL;
          break;
        case 2:
          ordersDynamic = provider.onTheWayL;
          break;
        case 3:
          ordersDynamic = provider.printedL;
          break;
        case 4:
          ordersDynamic = provider.shippingL;
          break;
        case 5:
          ordersDynamic = provider.deliveredL;
          break;
        case 6:
          ordersDynamic = provider.returnedL;
          break;
        case 7:
          ordersDynamic = provider.cancelledL;
          break;
      }
    }
    if (widget.selectedShop == "Shopee") {
      switch (currentTab) {
        case 0:
          ordersDynamic = provider.readyToShipS;
          break;
        case 1:
          ordersDynamic = provider.processS;
          break;
        case 2:
          ordersDynamic = provider.processPrintedS;
          break;
        case 3:
          ordersDynamic = provider.onTheWayS;
          break;
        case 4:
          ordersDynamic = provider.completedS;
          break;
        case 5:
          ordersDynamic = provider.cancelledS;
          break;
      }
    }

    final baseList = ordersDynamic.map((e) => e as Map<String, dynamic>).toList();

    if (searchText.isEmpty) {
      _tabFiltered[currentTab] = [];
      provider.setSearching(false);
      provider.updateFilteredOrders(
        currentTab,
        [],
        widget.selectedShop,
      );
      return;
    }

    final sourceList = _tabFiltered[currentTab]?.isNotEmpty == true ? _tabFiltered[currentTab]! : baseList;

    final filteredOrders = sourceList.where((order) {
      bool matches = false;

      if (selectedFilters.isEmpty) {
        final allText = order.toString().toLowerCase();
        return allText.contains(searchText);
      }
      if (selectedFilters.contains(orderNumberKey)) {
        final orderNumber = (order['order_number'] ?? order['id'] ?? '').toString().toLowerCase();
        if (orderNumber.contains(searchText)) matches = true;
      }

      if (selectedFilters.contains(recipientAddressKey)) {
        final recipientAddress =
            (order['recipientAddress']?['fullAddress'] ?? order['address_shipping']?['address1'] ?? '').toString().toLowerCase();
        if (recipientAddress.contains(searchText)) matches = true;
      }

      if (selectedFilters.contains(accountNameKey)) {
        final buyerName =
            (order['lineItems']?[0]?['shippingProviderName'] ?? order['customer_first_name'] ?? '').toString().toLowerCase();
        if (buyerName.contains(searchText)) matches = true;
      }

      if (selectedFilters.contains(productKey)) {
        final products = order['lineItems'] ?? order['items'] ?? [];
        if (products.any((item) => (item['productName'] ?? item['name'] ?? '').toString().toLowerCase().contains(searchText))) {
          matches = true;
        }
      }

      if (selectedFilters.contains(amountKey)) {
        final amount = (order['amount'] ?? order['items_count'] ?? '').toString().toLowerCase();
        if (amount.contains(searchText)) matches = true;
      }

      return matches;
    }).toList();

    _tabFiltered[currentTab] = filteredOrders;

    provider.updateFilteredOrders(
      currentTab,
      filteredOrders,
      widget.selectedShop,
    );
  }

  void _resetProgressive() {
    setState(() {
      _progressiveFiltered = [];
      selectedFilters.clear();
      _controller.clear();
    });
    _performSearch();
  }

  @override
  void dispose() {
    _controller.removeListener(_performSearch);
    _controller.dispose();
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Search bar row
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: false,
                  textInputAction: TextInputAction.search,
                  cursorColor: DColors.primary,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: DColors.primary, size: 20),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    hintText: widget.title,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => showFilters = !showFilters),
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: DColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(8),
                child: Image.asset('assets/icons/searchSetting.png', fit: BoxFit.contain),
              ),
            ),
          ],
        ),

        if (showFilters) ...[
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...filters.map((filter) {
                bool isSelected = selectedFilters.contains(filter);
                return FilterChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: DColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : DColors.primary,
                  ),
                  shape: StadiumBorder(
                    side: BorderSide(color: DColors.primary),
                  ),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        selectedFilters.add(filter);
                      } else {
                        selectedFilters.remove(filter);
                      }
                    });
                    _performSearch();
                  },
                );
              }),
              ActionChip(
                label: Text(AppLocalizations.of(context)!.clearAll),
                avatar: const Icon(Icons.close, size: 16),
                onPressed: _resetProgressive,
                shape: StadiumBorder(
                  side: BorderSide(color: Colors.grey),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class CustomSearchBar22 extends StatefulWidget {
  final String title;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  const CustomSearchBar22({Key? key, this.title = '', required this.onChanged, required this.onSubmitted}) : super(key: key);

  @override
  CustomSearchBarState11 createState() => CustomSearchBarState11();
}

class CustomSearchBarState11 extends State<CustomSearchBar22> {
  TextEditingController _controller = TextEditingController();

  void performSearch11() {
    String searchText = _controller.text;
    // Perform your search logic here with the searchText
    //print('Searching for: $searchText');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
          ),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            cursorColor: Theme.of(context).primaryColor,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).primaryColor,
              ),
              hintText: widget.title,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
            onChanged: (value) {
              setState(() {});
            },
            onSubmitted: (value) {
              performSearch11(); // Call your search logic here
            },
          ),
        ),
      ],
    );
  }
}
