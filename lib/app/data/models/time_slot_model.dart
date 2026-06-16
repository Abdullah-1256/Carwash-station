import 'package:equatable/equatable.dart';

class TimeSlotModel extends Equatable {
  const TimeSlotModel({
    required this.id,
    required this.label,
    required this.isAvailable,
    required this.isSelected,
  });

  final String id;
  final String label;
  final bool isAvailable;
  final bool isSelected;

  /// Creates a time slot model from a JSON object.
  factory TimeSlotModel.fromJson(Map<String, dynamic> json) {
    return TimeSlotModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      isAvailable: json['is_available'] as bool? ?? false,
      isSelected: json['is_selected'] as bool? ?? false,
    );
  }

  /// Serializes the time slot model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'label': label,
      'is_available': isAvailable,
      'is_selected': isSelected,
    };
  }

  /// Returns a new model with the provided overrides.
  TimeSlotModel copyWith({
    String? id,
    String? label,
    bool? isAvailable,
    bool? isSelected,
  }) {
    return TimeSlotModel(
      id: id ?? this.id,
      label: label ?? this.label,
      isAvailable: isAvailable ?? this.isAvailable,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, label, isAvailable, isSelected];
}
