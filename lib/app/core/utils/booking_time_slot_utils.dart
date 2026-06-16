import 'package:carwash/app/data/models/time_slot_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingTimeSlotUtils {
  static const int _startHour = 8;
  static const int _endHour = 20;
  static final DateFormat _slotIdFormat = DateFormat('HH:mm');
  static final DateFormat _slotLabelFormat = DateFormat('h:mm a');

  /// Builds the app booking window from 8:00 AM to 8:00 PM.
  static List<TimeSlotModel> normalize(List<TimeSlotModel> sourceSlots) {
    final Map<String, TimeSlotModel> mappedSlots = <String, TimeSlotModel>{};
    String selectedSlotId = '';

    for (final TimeSlotModel slot in sourceSlots) {
      final String? normalizedId = normalizeSlotId(slot);
      if (normalizedId == null) {
        continue;
      }
      final bool isSelected = selectedSlotId.isEmpty && slot.isSelected;
      if (isSelected) {
        selectedSlotId = normalizedId;
      }
      mappedSlots[normalizedId] = slot.copyWith(
        id: normalizedId,
        label: formatSlotLabel(normalizedId),
        isSelected: isSelected,
      );
    }

    return List<TimeSlotModel>.generate(_endHour - _startHour + 1, (int index) {
      final int hour = _startHour + index;
      final String slotId = _formatHourId(hour);
      final TimeSlotModel? source = mappedSlots[slotId];
      return TimeSlotModel(
        id: slotId,
        label: formatSlotLabel(slotId),
        isAvailable: source?.isAvailable ?? true,
        isSelected: slotId == selectedSlotId,
      );
    });
  }

  /// Converts a slot into a concrete local date-time for the selected day.
  static DateTime? toDateTime({
    required DateTime date,
    required TimeSlotModel slot,
  }) {
    final String? normalizedId = normalizeSlotId(slot);
    if (normalizedId == null) {
      return null;
    }
    final DateTime parsed = _slotIdFormat.parseStrict(normalizedId);
    return DateTime(
      date.year,
      date.month,
      date.day,
      parsed.hour,
      parsed.minute,
    );
  }

  /// Returns whether a slot already belongs to the past for the given day.
  static bool isPast({
    required DateTime selectedDate,
    required TimeSlotModel slot,
    required DateTime referenceTime,
  }) {
    if (!DateUtils.isSameDay(selectedDate, referenceTime)) {
      return false;
    }
    final DateTime? slotDateTime = toDateTime(date: selectedDate, slot: slot);
    if (slotDateTime == null) {
      return false;
    }
    return !slotDateTime.isAfter(referenceTime);
  }

  /// Normalizes a slot identifier into the `HH:mm` format used by the app.
  static String? normalizeSlotId(TimeSlotModel slot) {
    final String rawId = slot.id.trim();
    if (rawId.isNotEmpty) {
      try {
        return _slotIdFormat.format(_slotIdFormat.parseStrict(rawId));
      } catch (_) {}
    }

    final String rawLabel = slot.label.trim();
    if (rawLabel.isEmpty) {
      return null;
    }
    try {
      final DateTime parsed = _slotLabelFormat.parseStrict(rawLabel);
      return _slotIdFormat.format(parsed);
    } catch (_) {
      return null;
    }
  }

  /// Formats a normalized slot identifier into the UI label.
  static String formatSlotLabel(String slotId) {
    final DateTime parsed = _slotIdFormat.parseStrict(slotId);
    return _slotLabelFormat.format(parsed);
  }

  static String _formatHourId(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }
}
