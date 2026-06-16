import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class PaymentSlipExportService extends GetxService {
  /// Shares or downloads a payment slip as a PDF file.
  Future<void> shareSlipPdf(PaymentSlipModel slip) async {
    final Uint8List bytes = await _buildPdf(slip);
    await Printing.sharePdf(bytes: bytes, filename: _fileName(slip, 'pdf'));
  }

  /// Shares or downloads a rendered payment slip as a PNG image.
  Future<void> shareSlipImage({
    required GlobalKey previewKey,
    required PaymentSlipModel slip,
  }) async {
    final Uint8List bytes = await _capturePng(previewKey);
    final String fileName = _fileName(slip, 'png');
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(bytes, mimeType: 'image/png', name: fileName),
        ],
        fileNameOverrides: <String>[fileName],
        subject: AppStrings.paymentSlips,
        title: AppStrings.paymentSlips,
      ),
    );
  }

  Future<Uint8List> _buildPdf(PaymentSlipModel slip) async {
    final pw.Document document = pw.Document();
    document.addPage(
      pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => _pdfContent(slip)),
    );
    return document.save();
  }

  pw.Widget _pdfContent(PaymentSlipModel slip) {
    final PdfColor primary = PdfColor.fromInt(AppColors.primary.toARGB32());
    final PdfColor border = PdfColor.fromInt(AppColors.border.toARGB32());
    return pw.Container(
      padding: const pw.EdgeInsets.all(AppDimensions.spacing32),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: border),
        borderRadius: pw.BorderRadius.circular(AppDimensions.radius12),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            AppStrings.appName,
            style: pw.TextStyle(
              color: primary,
              fontSize: AppDimensions.spacing24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(AppStrings.paymentSlips),
          pw.SizedBox(height: AppDimensions.spacing18),
          _pdfRow(AppStrings.bookingIdLabel, slip.bookingId),
          _pdfRow(AppStrings.issuedOn, Helpers.formatShortDate(slip.issuedAt)),
          _pdfRow(AppStrings.schedule, slip.schedule),
          _pdfRow(AppStrings.carDetails, slip.vehicleName),
          _pdfRow(AppStrings.vehicleNumber, slip.vehiclePlate),
          _pdfRow(AppStrings.deliveryLocation, slip.location),
          _pdfRow(AppStrings.payment, slip.packageName),
          _pdfRow(AppStrings.total, Helpers.formatCurrency(slip.amount)),
          _pdfRow(AppStrings.paymentMethod, _paymentMethod(slip)),
          _pdfRow(AppStrings.transactionId, slip.paymentIntentId),
          _pdfRow(AppStrings.paymentPaid, slip.status),
        ],
      ),
    );
  }

  pw.Widget _pdfRow(String label, String value) {
    if (value.trim().isEmpty) {
      return pw.SizedBox();
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: AppDimensions.spacing10),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.SizedBox(
            width: AppDimensions.spacing120,
            child: pw.Text(label, style: const pw.TextStyle(color: PdfColors.grey)),
          ),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  Future<Uint8List> _capturePng(GlobalKey previewKey) async {
    final RenderObject? renderObject = previewKey.currentContext
        ?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError(AppStrings.genericError);
    }
    final ui.Image image = await renderObject.toImage(pixelRatio: 3);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (byteData == null) {
      throw StateError(AppStrings.genericError);
    }
    return byteData.buffer.asUint8List();
  }

  String _paymentMethod(PaymentSlipModel slip) {
    if (slip.cardLast4.isEmpty) {
      return AppStrings.stripe;
    }
    final String brand = slip.cardBrand.isEmpty
        ? AppStrings.stripeCard
        : slip.cardBrand.toUpperCase();
    return '$brand **** ${slip.cardLast4}';
  }

  String _fileName(PaymentSlipModel slip, String extension) {
    final String source = slip.bookingId.isNotEmpty ? slip.bookingId : slip.id;
    final String cleaned = source.replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '-');
    final String suffix = cleaned.isEmpty ? slip.paymentIntentId : cleaned;
    return 'payment-slip-$suffix.$extension';
  }
}
