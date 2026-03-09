import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/theme.button.dart';
import 'package:vnb_ban_hang/features/payment/data/models/address.model.dart';
import 'package:vnb_ban_hang/features/payment/presentation/provider/address_manager.dart';
import 'package:vnb_ban_hang/features/order/presentation/widgets/address_form_section.dart';

class AddNewAddressScreen extends StatefulWidget {
  final AddressModel? initialAddress;
  const AddNewAddressScreen({super.key, this.initialAddress});

  @override
  State<AddNewAddressScreen> createState() => _AddNewAddressScreenState();
}

class _AddNewAddressScreenState extends State<AddNewAddressScreen> {
  final AddressManager _addressManager = AddressManager();
  AddressModel? _initAddress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialAddress != null) {
        setState(() {
          _initAddress = widget.initialAddress;
        });
      }
    });
  }

  AddressFormData _formData = AddressFormData(
    name: '',
    phone: '',
    location: '',
    addressDetail: '',
  );

  bool isDefault = false;
  String addressType = 'Văn Phòng';

  bool get isFormValid {
    return _formData.isValid;
  }

  void _handleFormChanged(AddressFormData data) {
    setState(() {
      _formData = data;
    });
  }

  Future<void> _saveAddress() async {
    if (!isFormValid) return;

    try {
      final newAddress = AddressModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _formData.name,
        phone: _formData.phone,
        location: _formData.location,
        addressDetail: _formData.addressDetail,
        isDefault: isDefault,
        addressType: addressType,
      );

      await _addressManager.addAddress(newAddress);

      if (mounted) {
        Navigator.pop(context, newAddress);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi khi lưu địa chỉ: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AddressFormSection(
                      onChanged: _handleFormChanged,
                      initialAddress: _initAddress,
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Đặt làm địa chỉ mặc định'),
                        Switch(
                          activeColor: colors.themeColor,
                          value: isDefault,
                          onChanged: (value) {
                            setState(() {
                              isDefault = value;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // const Text('Loại địa chỉ:'),
                    // const SizedBox(height: 8),
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: OutlinedButton(
                    //         style: OutlinedButton.styleFrom(
                    //           backgroundColor: addressType == 'Văn Phòng'
                    //               ? Colors.red.shade50
                    //               : null,
                    //           side: BorderSide(
                    //             color: addressType == 'Văn Phòng'
                    //                 ? Colors.red
                    //                 : Colors.grey,
                    //           ),
                    //         ),
                    //         onPressed: () {
                    //           setState(() {
                    //             addressType = 'Văn Phòng';
                    //           });
                    //         },
                    //         child: const Text('Văn Phòng'),
                    //       ),
                    //     ),
                    //     const SizedBox(width: 12),
                    //     Expanded(
                    //       child: OutlinedButton(
                    //         style: OutlinedButton.styleFrom(
                    //           backgroundColor: addressType == 'Nhà Riêng'
                    //               ? Colors.red.shade50
                    //               : null,
                    //           side: BorderSide(
                    //             color: addressType == 'Nhà Riêng'
                    //                 ? Colors.red
                    //                 : Colors.grey,
                    //           ),
                    //         ),
                    //         onPressed: () {
                    //           setState(() {
                    //             addressType = 'Nhà Riêng';
                    //           });
                    //         },
                    //         child: const Text('Nhà Riêng'),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    const SizedBox(
                      height: 80,
                    ), // Chừa khoảng dưới cho nút không bị che
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              child: ThemeButton(
                title: 'HOÀN THÀNH',
                onPressed: isFormValid ? _saveAddress : null,
                isDisabled: !isFormValid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
