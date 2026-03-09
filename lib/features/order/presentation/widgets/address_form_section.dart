import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/compact_text_field.dart';
import 'package:vnb_ban_hang/features/payment/data/models/address.model.dart';
import 'package:vnb_ban_hang/features/payment/presentation/view_model/geocoding.viewmodel.dart';

class AddressFormSection extends StatefulWidget {
  final AddressModel? initialAddress;
  final Function(AddressFormData) onChanged;

  const AddressFormSection({
    super.key,
    required this.onChanged,
    this.initialAddress,
  });

  @override
  State<AddressFormSection> createState() => _AddressFormSectionState();
}

class _AddressFormSectionState extends State<AddressFormSection> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressDetailController = TextEditingController();

  late GeocodingViewModel geocodingViewModel;

  AddressModel? _initAddress;

  String location = '';

  @override
  void initState() {
    super.initState();
    nameController.addListener(_notifyChange);
    phoneController.addListener(_notifyChange);
    addressDetailController.addListener(_notifyChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      geocodingViewModel.getProvinces();
      geocodingViewModel.getDistricts();
      geocodingViewModel.getWards();
      if (widget.initialAddress != null) {
        setState(() {
          _initAddress = widget.initialAddress;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant AddressFormSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialAddress != oldWidget.initialAddress) {
      setState(() {
        _initAddress = widget.initialAddress;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressDetailController.dispose();
    super.dispose();
  }

  void _notifyChange() {
    widget.onChanged(
      AddressFormData(
        name: nameController.text,
        phone: phoneController.text,
        location: location,
        addressDetail: addressDetailController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    geocodingViewModel = context.watch<GeocodingViewModel>();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 6,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Địa chỉ', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          CompactTextField(
            hintText: _initAddress?.name ?? 'Nhập họ và tên',
            controller: nameController,
          ),
          const SizedBox(height: 8),
          _divider(),
          const SizedBox(height: 8),
          CompactTextField(
            hintText: _initAddress?.phone ?? 'Nhập số điện thoại',
            controller: phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 8),
          _divider(),
          const SizedBox(height: 24),
          TextField(
            controller: TextEditingController(text: location),
            readOnly: true,
            decoration: const InputDecoration(
              hintText: 'Tỉnh/Thành phố, Quận/Huyện, Phường/Xã',
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(color: Colors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(color: Colors.grey, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(color: Colors.grey, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(color: Colors.grey, width: 2),
              ),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
              suffixIcon: Icon(
                Icons.chevron_right,
                size: 30,
                color: Colors.grey,
              ),
            ),
            onTap: () async {
              // Chọn tỉnh thành
              print(
                'Chọn tỉnh ${geocodingViewModel.geocodingEntity.provinces?.length.toString()} thành',
              );
              GeocodingItemModel? province = await _selectOption(
                'Chọn Tỉnh/Thành phố',
                geocodingViewModel.geocodingEntity.provinces
                        ?.map(
                          (e) => GeocodingItemModel(
                            code: e.code ?? "",
                            name: e.name ?? "",
                            nameWithType: e.nameWithType ?? "",
                          ),
                        )
                        .whereType<GeocodingItemModel>()
                        .toList() ??
                    [],
              );
              if (province == null) return;
              final geoDistricts = geocodingViewModel.filterDistrictsByProvince(
                province.code,
              );
              // Chọn quận huyện
              GeocodingItemModel? district = await _selectOption(
                'Chọn Quận/Huyện',
                geoDistricts
                    .map(
                      (e) => GeocodingItemModel(
                        code: e.code ?? "",
                        name: e.name ?? "",
                        nameWithType: e.nameWithType ?? "",
                      ),
                    )
                    .whereType<GeocodingItemModel>()
                    .toList(),
              );
              if (district == null) return;

              final geoWards = geocodingViewModel.filterWardsByDistrict(
                district.code,
              );
              // Chọn phường xã
              GeocodingItemModel? ward = await _selectOption(
                'Chọn Phường/Xã',
                geoWards
                    .map(
                      (e) => GeocodingItemModel(
                        code: e.code ?? "",
                        name: e.name ?? "",
                        nameWithType: e.nameWithType ?? "",
                      ),
                    )
                    .whereType<GeocodingItemModel>()
                    .toList(),
              );
              if (ward == null) return;
              setState(() {
                location = '${province.name}, ${district.name}, ${ward.name}';
                _notifyChange();
              });
            },
            style: TextStyle(
              color: location.isEmpty ? Colors.grey : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          _divider(),
          const SizedBox(height: 8),

          // _buildInput(
          //   controller: addressDetailController,
          //   hintText: 'Tên đường, Tòa nhà, Số nhà.',
          //   textInputAction: TextInputAction.done,
          // ),
          CompactTextField(
            hintText: _initAddress?.addressDetail ?? 'Nhập địa chỉ chi tiết',
            controller: addressDetailController,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: (value) {
        if (textInputAction == TextInputAction.done) {
          // If it's the last field, dismiss keyboard
          FocusScope.of(context).unfocus();
        } else {
          // Move to next field
          FocusScope.of(context).nextFocus();
        }
      },
      decoration: InputDecoration(
        hintText: hintText,
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _divider() {
    return Container(height: 1, color: Colors.grey.shade300);
  }

  Future<GeocodingItemModel?> _selectOption(
    String title,
    List<GeocodingItemModel> options,
  ) async {
    return await showDialog<GeocodingItemModel?>(
      context: context,
      builder: (context) => Container(
        height: 200,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 100),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemBuilder: (context, index) {
                  final item = options[index];
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(item.nameWithType),
                    ),
                  );
                },
                itemCount: options.length,
                shrinkWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddressFormData {
  final String name;
  final String phone;
  final String location;
  final String addressDetail;

  AddressFormData({
    required this.name,
    required this.phone,
    required this.location,
    required this.addressDetail,
  });

  bool get isValid =>
      name.isNotEmpty &&
      phone.isNotEmpty &&
      location.isNotEmpty &&
      addressDetail.isNotEmpty;
}

class GeocodingItemModel {
  final String code;
  final String name;
  final String nameWithType;

  GeocodingItemModel({
    required this.code,
    required this.name,
    required this.nameWithType,
  });
}
