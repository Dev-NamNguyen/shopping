import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';
import 'package:vnb_ban_hang/features/payment/data/models/address.model.dart';
import 'package:vnb_ban_hang/features/payment/presentation/provider/address_manager.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/add_new_address.screen.dart';

class AddressSelectionScreen extends StatefulWidget {
  const AddressSelectionScreen({super.key});

  @override
  State<AddressSelectionScreen> createState() => _AddressSelectionScreenState();

  static Future<AddressModel?> showEditAddressScreen(
    BuildContext context,
    AddressModel address,
  ) async {
    final result = await showModalBottomSheet<AddressModel>(
      backgroundColor: Colors.blue.shade50,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey)),
              ),
              child: Row(
                children: [
                  const Text(
                    'Thêm địa chỉ mới',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(child: AddNewAddressScreen(initialAddress: address)),
          ],
        ),
      ),
    );

    // if (result != null) {
    //   setState(() {});
    // }

    return result;
  }

  static Future<AddressModel?> showAddNewAddressScreen(
    BuildContext context,
  ) async {
    final result = await showModalBottomSheet<AddressModel>(
      backgroundColor: Colors.blue.shade50,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey)),
              ),
              child: Row(
                children: [
                  const Text(
                    'Thêm địa chỉ mới',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Expanded(child: AddNewAddressScreen()),
          ],
        ),
      ),
    );

    // if (result != null) {
    //   setState(() {});
    // }

    return result;
  }
}

class _AddressSelectionScreenState extends State<AddressSelectionScreen> {
  final AddressManager _addressManager = AddressManager();

  @override
  void initState() {
    super.initState();
    _addressManager.loadAddresses();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: _addressManager.addresses,
            builder: (context, addresses, child) {
              if (addresses.isEmpty) {
                return _buildEmptyState();
              }

              return ValueListenableBuilder(
                valueListenable: _addressManager.selectedAddress,
                builder: (context, selectedAddress, child) {
                  return ListView.builder(
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];
                      final isSelected = selectedAddress?.id == address.id;

                      return AddressItem(
                        isSelected: isSelected,
                        name: address.displayName,
                        phone: address.phone ?? "",
                        addressLine1: address.fullAddress,
                        addressLine2: address.addressType ?? "Nhà Riêng",
                        isDefault: address.isDefault ?? false,
                        onEdit: () => _editAddress(address),
                        onSelect: () => _selectAddress(address),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
        const Divider(height: 1),
        InkWell(
          onTap: () => AddressSelectionScreen.showAddNewAddressScreen(context),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  "Thêm Địa Chỉ Mới",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Chưa có địa chỉ nào',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Thêm địa chỉ để tiện giao hàng',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () =>
                AddressSelectionScreen.showAddNewAddressScreen(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Thêm địa chỉ mới'),
          ),
        ],
      ),
    );
  }

  void _selectAddress(AddressModel address) {
    showAlertDialog(
      context: context,
      title: "Đổi địa chỉ giao hàng",
      content: "Bạn có chắc chắn muốn đổi địa chỉ giao hàng không?",
      actionText: "Đồng ý",
      cancelText: "Huỷ",
      onActionPressed: () {
        _addressManager.selectAddress(address);
        Navigator.pop(context, address); // Return to previous screen
      },
    );
  }

  void _editAddress(AddressModel address) {
    if (_addressManager.addresses.value.length <= 1) {
      showErrorDialog(
        context: context,
        message: "Bạn không thể xoá địa chỉ này vì nó là địa chỉ duy nhất.",
      );
      return;
    }

    showAlertDialog(
      context: context,
      title: 'Xoá địa chỉ',
      content: 'Bạn có chắc chắn muốn xoá địa chỉ này không?',
      actionText: "Xoá",
      cancelText: "Huỷ",
      onActionPressed: () {
        _addressManager.deleteAddress(address.id ?? "");
      },
    );
  }
}

class AddressItem extends StatelessWidget {
  final bool isSelected;
  final String name;
  final String phone;
  final String addressLine1;
  final String addressLine2;
  final bool isDefault;
  final VoidCallback onEdit;
  final VoidCallback onSelect;

  const AddressItem({
    super.key,
    required this.isSelected,
    required this.name,
    required this.phone,
    required this.addressLine1,
    required this.addressLine2,
    this.isDefault = false,
    required this.onEdit,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<bool>(
              value: true,
              groupValue: isSelected,
              onChanged: (_) => onSelect(),
              activeColor: Colors.red,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const TextSpan(text: "  |  "),
                              TextSpan(
                                text: phone,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onEdit,
                        child: const Text(
                          "Xoá",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(addressLine1),
                  Text(addressLine2),
                  const SizedBox(height: 4),
                  if (isDefault)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "Mặc định",
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
