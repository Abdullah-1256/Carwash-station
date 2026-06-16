import 'package:equatable/equatable.dart';

class PaymentMethodModel extends Equatable {
  const PaymentMethodModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    required this.isSelected,
  });

  final String id;
  final String title;
  final String subtitle;
  final String iconKey;
  final bool isSelected;

  /// Returns true when the method is supported by the current booking flow.
  bool get isSupported {
    return const <String>{
      'easypaisa',
      'jazzcash',
      'cash',
      'stripe',
    }.contains(id);
  }

  /// Creates a payment method model from a JSON object.
  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      iconKey: json['icon_key'] as String? ?? 'cash',
      isSelected: json['is_selected'] as bool? ?? false,
    );
  }

  /// Serializes the payment method model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon_key': iconKey,
      'is_selected': isSelected,
    };
  }

  /// Returns a new model with the provided overrides.
  PaymentMethodModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? iconKey,
    bool? isSelected,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    subtitle,
    iconKey,
    isSelected,
  ];
}
