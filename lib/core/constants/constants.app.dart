class ConstantsApp {
  static const String appName = 'Flutter VNB iOS';
  static const String packageName = 'com.flutter.vnb_ios';
  static const String version = '1.0.0';
  static const String buildNumber = '1';

  // Base URL for API
  static const String baseUrl = "https://dev-phuong.shopvnb.com:2704";

  //svg
  static const String logoUrl =
      "https://cdn.shopvnb.com/themes/images/logo.svg";

  // api endpoints
  static const getAllProduct = "/allProducts";
  static const getShoesProducts = "/products";

  // auth endpoints
  static const String authRegister = "/auth/register";
  static const String authLogin = "/auth/login";
  static const String authLogout = "/auth/logout";
  static const String authGetUser = "/auth/user";
  static const String authUpdateUser = "/auth/update-user";
  static const String authChangePassword = "/auth/change-password";
  static const String authDeleteUser = "/auth/delete-user";

  // link image saleoff
  static const String saleOffImageUrl =
      "https://cdn.shopvnb.com/img/406x136/uploads/danh_muc/3_2.webp";
  static const String saleOffImageUrl2 =
      "https://cdn.shopvnb.com/img/406x136/uploads/danh_muc/2.webp";
  static const String saleOffImageUrl3 =
      "https://cdn.shopvnb.com/img/406x136/uploads/danh_muc/1_3.webp";

  // pref keys
  static const String searchHistoryKey = "search_history";
  static const String authTokenKey = "auth_token";
  static const String userDataKey = "user_data";
}
