// import 'package:get_storage/get_storage.dart';

// class WhiteBox {
//   static final WhiteBox _instance = WhiteBox._internal();
//   late GetStorage _box;

//   factory WhiteBox() {
//     return _instance;
//   }

//   WhiteBox._internal();

//   Future<void> init() async {
//     await GetStorage.init();
//     _box = GetStorage();
//   }

//   // Lưu dữ liệu
//   Future<void> set(String key, dynamic value) async {
//     await _box.write(key, value);
//   }

//   // Đọc dữ liệu
//   dynamic get(String key) {
//     return _box.read(key);
//   }

//   // Đọc dữ liệu với giá trị mặc định
//   T getWithDefault<T>(String key, T defaultValue) {
//     return _box.read(key) ?? defaultValue;
//   }

//   // Xóa dữ liệu
//   Future<void> remove(String key) async {
//     await _box.remove(key);
//   }

//   // Xóa tất cả
//   Future<void> clear() async {
//     await _box.erase();
//   }

//   // Kiểm tra tồn tại
//   bool has(String key) {
//     return _box.hasData(key);
//   }
// }
