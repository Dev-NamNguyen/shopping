class ProductSpecificationModel {
  final String level;
  final String content;
  final String style;
  final String hardness;
  final String balance;
  final String weight;

  ProductSpecificationModel({
    this.level = "",
    this.content = "",
    this.style = "",
    this.hardness = "",
    this.balance = "",
    this.weight = "",
  });

  // toString
  @override
  String toString() {
    return "ProductSpecificationModel: {"
        "level: $level, "
        "content: $content, "
        "style: $style, "
        "hardness: $hardness, "
        "balance: $balance, "
        "weight: $weight"
        "}";
  }
}
