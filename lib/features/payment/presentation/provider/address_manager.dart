import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vnb_ban_hang/features/payment/data/models/address.model.dart';

class AddressManager extends ChangeNotifier {
  static final AddressManager _instance = AddressManager._internal();
  factory AddressManager() => _instance;
  AddressManager._internal();

  final ValueNotifier<List<AddressModel>> _addresses = ValueNotifier([]);
  final ValueNotifier<AddressModel?> _selectedAddress = ValueNotifier(null);

  ValueNotifier<List<AddressModel>> get addresses => _addresses;
  ValueNotifier<AddressModel?> get selectedAddress => _selectedAddress;

  static const String _addressesKey = 'saved_addresses';
  static const String _selectedAddressKey = 'selected_address';

  Future<void> loadAddresses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final addressesJson = prefs.getString(_addressesKey);
      final selectedAddressJson = prefs.getString(_selectedAddressKey);

      if (addressesJson != null) {
        final List<dynamic> addressesList = json.decode(addressesJson);
        _addresses.value =
            addressesList.map((item) => AddressModel.fromJson(item)).toList();
      }

      if (selectedAddressJson != null) {
        final selectedData = json.decode(selectedAddressJson);
        _selectedAddress.value = AddressModel.fromJson(selectedData);
      } else if (_addresses.value.isNotEmpty) {
        // If no selected address, use the first default address or first address
        final defaultAddress = _addresses.value.firstWhere(
          (address) => address.isDefault ?? false,
          orElse: () => _addresses.value.first,
        );
        _selectedAddress.value = defaultAddress;
      }
    } catch (e) {
      print('Error loading addresses: $e');
      _addresses.value = [];
      _selectedAddress.value = null;
    }
  }

  Future<void> saveAddresses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final addressesJson = json.encode(
        _addresses.value.map((address) => address.toJson()).toList(),
      );
      await prefs.setString(_addressesKey, addressesJson);

      if (_selectedAddress.value != null) {
        final selectedAddressJson = json.encode(
          _selectedAddress.value!.toJson(),
        );
        await prefs.setString(_selectedAddressKey, selectedAddressJson);
      }
    } catch (e) {
      print('Error saving addresses: $e');
    }
  }

  Future<void> addAddress(AddressModel address) async {
    try {
      // If this is the first address or marked as default, update other defaults
      if (_addresses.value.isEmpty || address.isDefault == true) {
        _addresses.value = _addresses.value.map((addr) {
          return addr.copyWith(isDefault: false);
        }).toList();
      }

      _addresses.value = [..._addresses.value, address];

      // If this is the first address or marked as default, select it
      if (_selectedAddress.value == null || address.isDefault == true) {
        _selectedAddress.value = address;
      }

      await saveAddresses();
      notifyListeners();
    } catch (e) {
      print('Error adding address: $e');
    }
  }

  Future<void> updateAddress(String id, AddressModel updatedAddress) async {
    try {
      final index = _addresses.value.indexWhere((addr) => addr.id == id);
      if (index != -1) {
        // If this address is marked as default, update other defaults
        if (updatedAddress.isDefault == true) {
          _addresses.value = _addresses.value.map((addr) {
            return addr.id == id
                ? updatedAddress
                : addr.copyWith(isDefault: false);
          }).toList();
        } else {
          _addresses.value[index] = updatedAddress;
        }

        // Update selected address if it's the same one
        if (_selectedAddress.value?.id == id) {
          _selectedAddress.value = updatedAddress;
        }

        await saveAddresses();
        notifyListeners();
      }
    } catch (e) {
      print('Error updating address: $e');
    }
  }

  Future<void> deleteAddress(String id) async {
    try {
      _addresses.value =
          _addresses.value.where((addr) => addr.id != id).toList();

      // If deleted address was selected, select another one
      if (_selectedAddress.value?.id == id) {
        if (_addresses.value.isNotEmpty) {
          final defaultAddress = _addresses.value.firstWhere(
            (address) => address.isDefault ?? false,
            orElse: () => _addresses.value.first,
          );
          _selectedAddress.value = defaultAddress;
        } else {
          _selectedAddress.value = null;
        }
      }

      await saveAddresses();
      notifyListeners();
    } catch (e) {
      print('Error deleting address: $e');
    }
  }

  void selectAddress(AddressModel address) {
    _selectedAddress.value = address;
    saveAddresses();
    notifyListeners();
  }

  Future<void> setDefaultAddress(String id) async {
    try {
      _addresses.value = _addresses.value.map((addr) {
        return addr.copyWith(isDefault: addr.id == id);
      }).toList();

      final defaultAddress = _addresses.value.firstWhere(
        (addr) => addr.id == id,
      );
      _selectedAddress.value = defaultAddress;

      await saveAddresses();
      notifyListeners();
    } catch (e) {
      print('Error setting default address: $e');
    }
  }

  AddressModel? getAddressById(String id) {
    try {
      return _addresses.value.firstWhere((addr) => addr.id == id);
    } catch (e) {
      return null;
    }
  }

  List<AddressModel> getAddressesByType(String type) {
    return _addresses.value.where((addr) => addr.addressType == type).toList();
  }

  bool hasAddresses() {
    return _addresses.value.isNotEmpty;
  }

  bool hasSelectedAddress() {
    return _selectedAddress.value != null;
  }

  Future<void> clearAllAddresses() async {
    try {
      _addresses.value = [];
      _selectedAddress.value = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_addressesKey);
      await prefs.remove(_selectedAddressKey);
      notifyListeners();
    } catch (e) {
      print('Error clearing addresses: $e');
    }
  }
}
