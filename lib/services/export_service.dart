// ignore_for_file: unused_import

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import '../models/cash_entry.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';

class ExportService {
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();

  Future<bool> exportToPDF(List<CashEntry> entries,
      {String? customTitle}) async {
    try {
      final pdf = pw.Document();
      final now = DateTime.now();
      final dateStr = DateFormat('dd-MM-yyyy').format(now);

      // Load brand logo
      final logoBytes = await rootBundle.load('assets/images/branding.png');
      final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

      // Create PDF content
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (context) =>
              _buildPDFHeader(logoImage, customTitle ?? 'Cash Counter Report'),
          footer: (context) => _buildPDFFooter(context),
          build: (context) => [
            _buildSummarySection(entries),
            pw.SizedBox(height: 20),
            _buildDetailedBreakdown(entries),
            pw.SizedBox(height: 20),
            _buildDenominationTable(entries),
          ],
        ),
      );

      // Save and share PDF
      final output = await getTemporaryDirectory();
      final fileName = 'CashCounter_${customTitle ?? 'Report'}_$dateStr.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      // Share the PDF
      await Share.shareXFiles([XFile(file.path)],
          text: 'Cash Counter Report - $dateStr');

      return true;
    } catch (e) {
      print('❌ PDF Export Error: $e');
      return false;
    }
  }

  Future<bool> exportToCSV(List<CashEntry> entries,
      {String? customTitle}) async {
    try {
      final now = DateTime.now();
      final dateStr = DateFormat('dd-MM-yyyy').format(now);

      // Create CSV content
      String csvContent = 'Date,Title,Total Amount,Total Notes,Total Coins';

      // Add denomination columns
      for (int denom in AppConstants.allDenominations) {
        csvContent += ',₹$denom Count';
      }
      csvContent += '\n';

      // Add data rows
      for (CashEntry entry in entries) {
        csvContent +=
            '${entry.formattedDate},"${entry.title ?? 'Untitled'}",${entry.totalAmount},${entry.totalNotes},${entry.totalCoins}';

        // Add denomination counts
        for (int denom in AppConstants.allDenominations) {
          csvContent += ',${entry.denominations[denom] ?? 0}';
        }
        csvContent += '\n';
      }

      // Add summary row
      final totalAmount =
          entries.fold<double>(0, (sum, entry) => sum + entry.totalAmount);
      final totalNotes =
          entries.fold<int>(0, (sum, entry) => sum + entry.totalNotes);
      final totalCoins =
          entries.fold<int>(0, (sum, entry) => sum + entry.totalCoins);

      csvContent += '\nSUMMARY,Total,$totalAmount,$totalNotes,$totalCoins';

      // Calculate total denominations
      Map<int, int> totalDenoms = {};
      for (CashEntry entry in entries) {
        entry.denominations.forEach((denom, count) {
          totalDenoms[denom] = (totalDenoms[denom] ?? 0) + count;
        });
      }

      for (int denom in AppConstants.allDenominations) {
        csvContent += ',${totalDenoms[denom] ?? 0}';
      }

      // Save and share CSV
      final output = await getTemporaryDirectory();
      final fileName = 'CashCounter_${customTitle ?? 'Data'}_$dateStr.csv';
      final file = File('${output.path}/$fileName');
      await file.writeAsString(csvContent);

      await Share.shareXFiles([XFile(file.path)],
          text: 'Cash Counter Data - $dateStr');

      return true;
    } catch (e) {
      print('❌ CSV Export Error: $e');
      return false;
    }
  }

  pw.Widget _buildPDFHeader(pw.MemoryImage logo, String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      decoration: const pw.BoxDecoration(
        border:
            pw.Border(bottom: pw.BorderSide(color: PdfColors.green, width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Image(logo, width: 50, height: 50),
              pw.SizedBox(width: 15),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    AppConstants.appName,
                    style: pw.TextStyle(
                        fontSize: 20, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(title, style: const pw.TextStyle(fontSize: 14)),
                ],
              ),
            ],
          ),
          pw.Text(
            DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPDFFooter(pw.Context context) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 20),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Generated by ${AppConstants.appName}',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Page ${context.pageNumber}',
              style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _buildSummarySection(List<CashEntry> entries) {
    final totalAmount =
        entries.fold<double>(0, (sum, entry) => sum + entry.totalAmount);
    final totalEntries = entries.length;
    final avgAmount = totalEntries > 0 ? totalAmount / totalEntries : 0;

    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColors.green50,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('SUMMARY',
              style:
                  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem('Total Entries', totalEntries.toString()),
              _buildSummaryItem('Total Amount',
                  CurrencyFormatter.formatCurrency(totalAmount)),
              _buildSummaryItem('Average Amount',
                  CurrencyFormatter.formatCurrency(avgAmount.toDouble())),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.Text(value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  pw.Widget _buildDetailedBreakdown(List<CashEntry> entries) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('DETAILED BREAKDOWN',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(2),
            3: const pw.FlexColumnWidth(1.5),
            4: const pw.FlexColumnWidth(1.5),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.green100),
              children: [
                _buildTableCell('Date & Time', isHeader: true),
                _buildTableCell('Title', isHeader: true),
                _buildTableCell('Amount', isHeader: true),
                _buildTableCell('Notes', isHeader: true),
                _buildTableCell('Coins', isHeader: true),
              ],
            ),
            // Data rows
            ...entries.map((entry) => pw.TableRow(
                  children: [
                    _buildTableCell(entry.formattedDate),
                    _buildTableCell(entry.title ?? 'Untitled'),
                    _buildTableCell(entry.formattedAmount),
                    _buildTableCell(entry.totalNotes.toString()),
                    _buildTableCell(entry.totalCoins.toString()),
                  ],
                )),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildDenominationTable(List<CashEntry> entries) {
    // Calculate totals for each denomination
    Map<int, int> totalDenoms = {};
    for (CashEntry entry in entries) {
      entry.denominations.forEach((denom, count) {
        totalDenoms[denom] = (totalDenoms[denom] ?? 0) + count;
      });
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('DENOMINATION SUMMARY',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(1.5),
            2: const pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.green100),
              children: [
                _buildTableCell('Denomination', isHeader: true),
                _buildTableCell('Count', isHeader: true),
                _buildTableCell('Total Value', isHeader: true),
              ],
            ),
            ...AppConstants.allDenominations.map((denom) {
              final count = totalDenoms[denom] ?? 0;
              final totalValue = denom * count;
              return pw.TableRow(
                children: [
                  _buildTableCell('₹$denom'),
                  _buildTableCell(count.toString()),
                  _buildTableCell(
                      CurrencyFormatter.formatCurrency(totalValue.toDouble())),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
