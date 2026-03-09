class FilterOptionModel {
  final String text;
  final String value;
  final String dataGroup;
  final String dataField;
  final String dataText;

  FilterOptionModel({
    required this.text,
    required this.value,
    required this.dataGroup,
    required this.dataField,
    required this.dataText,
  });

  factory FilterOptionModel.fromJson(Map<String, dynamic> json) {
    return FilterOptionModel(
      text: json['text'] ?? '',
      value: json['value'] ?? '',
      dataGroup: json['dataGroup'] ?? '',
      dataField: json['dataField'] ?? '',
      dataText: json['dataText'] ?? '',
    );
  }
}

class FilterGroupModel {
  final String group;
  final String type;
  final List<FilterOptionModel> options;

  FilterGroupModel({
    required this.group,
    required this.type,
    required this.options,
  });

  factory FilterGroupModel.fromJson(Map<String, dynamic> json) {
    return FilterGroupModel(
      group: json['group'] ?? '',
      type: json['type'] ?? '',
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => FilterOptionModel.fromJson(e))
          .toList(),
    );
  }
}

class FilterResponseModel {
  final List<FilterGroupModel> filters;

  FilterResponseModel({required this.filters});

  factory FilterResponseModel.fromJson(Map<String, dynamic> json) {
    return FilterResponseModel(
      filters: (json['filters'] as List<dynamic>? ?? [])
          .map((e) => FilterGroupModel.fromJson(e))
          .toList(),
    );
  }
}
