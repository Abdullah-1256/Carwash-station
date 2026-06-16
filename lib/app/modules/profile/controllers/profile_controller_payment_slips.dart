part of 'profile_controller.dart';

extension ProfileControllerPaymentSlips on ProfileController {
  /// Returns paid Stripe payment slips that can show a receipt.
  List<PaymentSlipModel> get paidStripePaymentSlips {
    return paymentSlips.where(isPaidStripePaymentSlip).toList();
  }

  /// Expands or collapses a paid Stripe slip inside the list.
  Future<void> togglePaymentSlipDetails(PaymentSlipModel slip) async {
    if (expandedPaymentSlipId.value == slip.id) {
      expandedPaymentSlipId.value = '';
      expandedPaymentSlip.value = null;
      return;
    }
    expandedPaymentSlipId.value = slip.id;
    expandedPaymentSlip.value = slip;
    final PaymentSlipModel? details = await loadPaymentSlipDetails(slip);
    if (details == null || expandedPaymentSlipId.value != slip.id) {
      return;
    }
    expandedPaymentSlip.value = details;
    _replacePaymentSlip(details);
  }

  /// Returns the expanded details for the provided list item.
  PaymentSlipModel? visiblePaymentSlipDetails(PaymentSlipModel slip) {
    if (expandedPaymentSlipId.value != slip.id) {
      return null;
    }
    return expandedPaymentSlip.value ?? slip;
  }

  /// Fetches the latest Stripe receipt details for the selected slip.
  Future<PaymentSlipModel?> loadPaymentSlipDetails(
    PaymentSlipModel slip,
  ) async {
    if (!isPaidStripePaymentSlip(slip)) {
      return null;
    }
    try {
      loadingPaymentSlipId.value = slip.id;
      return await _profileRepository.getPaymentSlipDetails(slip);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load payment slip details.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
      return null;
    } finally {
      loadingPaymentSlipId.value = '';
    }
  }

  void _replacePaymentSlip(PaymentSlipModel slip) {
    final int index = paymentSlips.indexWhere(
      (PaymentSlipModel item) => item.id == slip.id,
    );
    if (index == -1) {
      return;
    }
    paymentSlips[index] = slip;
  }

  /// Downloads or shares the payment slip as a PDF.
  Future<void> downloadPaymentSlipPdf(PaymentSlipModel slip) async {
    await _exportPaymentSlip(
      () => _paymentSlipExportService.shareSlipPdf(slip),
    );
  }

  /// Downloads or shares the rendered payment slip as an image.
  Future<void> downloadPaymentSlipImage({
    required GlobalKey previewKey,
    required PaymentSlipModel slip,
  }) async {
    await _exportPaymentSlip(
      () => _paymentSlipExportService.shareSlipImage(
        previewKey: previewKey,
        slip: slip,
      ),
    );
  }

  Future<void> _exportPaymentSlip(Future<void> Function() task) async {
    try {
      isPaymentSlipExporting.value = true;
      await task();
      AppSnackbar.success(AppStrings.paymentSlipReady);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to export payment slip.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
    } finally {
      isPaymentSlipExporting.value = false;
    }
  }
}
