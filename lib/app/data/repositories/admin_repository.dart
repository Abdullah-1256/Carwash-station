import 'package:carwash/app/data/models/admin_snapshot_model.dart';
import 'package:carwash/app/data/providers/admin_provider.dart';

abstract class IAdminRepository {
  /// Fetches the full admin snapshot.
  Future<AdminSnapshotModel> getSnapshot();

  /// Updates the status of a booking.
  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  });

  /// Assigns a washer to a booking.
  Future<void> assignWasher({
    required String bookingId,
    required String? washerId,
  });
}

class AdminRepository implements IAdminRepository {
  AdminRepository(this._provider);

  final AdminProvider _provider;

  @override
  /// Fetches the full admin snapshot.
  Future<AdminSnapshotModel> getSnapshot() {
    return _provider.fetchSnapshot();
  }

  @override
  /// Updates the status of a booking.
  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) {
    return _provider.updateBookingStatus(bookingId: bookingId, status: status);
  }

  @override
  /// Assigns a washer to a booking.
  Future<void> assignWasher({
    required String bookingId,
    required String? washerId,
  }) {
    return _provider.assignWasher(bookingId: bookingId, washerId: washerId);
  }
}
