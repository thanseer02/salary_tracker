import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/currency_formatter.dart';
import '../model/report_data.dart';

/// Pure PDF generator: converts [ReportData] to A4 PDF bytes off the UI thread.
class PdfReportGenerator {
  const PdfReportGenerator._();

  static Future<Uint8List> generate(ReportData data) {
    return compute(_buildPdfBytes, data);
  }
}

Future<Uint8List> _buildPdfBytes(ReportData data) async {
  final doc = pw.Document();
  final primary = PdfColor.fromInt(0xFF0F766E);
  final essentialsColor = PdfColor.fromInt(0xFF4F46E5);
  final savingsColor = PdfColor.fromInt(0xFF16A34A);
  final flexibleColor = PdfColor.fromInt(0xFFF59E0B);
  final borderColor = PdfColor.fromInt(0xFFE2E8F0);
  final mutedColor = PdfColor.fromInt(0xFF475569);

  String fmt(int paise) =>
      CurrencyFormatter.formatPaise(paise, showSymbol: false);

  final ws = data.worksheet;
  final plan = data.plan;
  final tracker = data.tracker;
  final generatedStr = DateFormat('dd MMM yyyy, HH:mm').format(data.generatedAt);

  final balanceLabel = ws.isBalanced
      ? 'Balanced (Every rupee has a purpose)'
      : ws.isOverBudget
          ? 'Over budget by Rs ${fmt(ws.balancePaise.abs())}'
          : 'Remaining Rs ${fmt(ws.balancePaise)}';

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 12),
        decoration: pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: primary, width: 2)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Salary Planner',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: primary,
                  ),
                ),
                pw.Text(
                  'Monthly Financial Report — ${data.monthKey}',
                  style: pw.TextStyle(fontSize: 11, color: mutedColor),
                ),
              ],
            ),
            pw.Text(
              'Generated: $generatedStr',
              style: pw.TextStyle(fontSize: 9, color: mutedColor),
            ),
          ],
        ),
      ),
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: borderColor)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Expanded(
              child: pw.Text(
                'Examples and plans are illustrations, not guarantees; the plan must fit your real income and obligations.',
                style: pw.TextStyle(fontSize: 8, color: mutedColor),
              ),
            ),
            pw.SizedBox(width: 12),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(fontSize: 8, color: mutedColor),
            ),
          ],
        ),
      ),
      build: (context) => [
        pw.SizedBox(height: 14),
        _sectionTitle('1. Monthly Summary', primary),
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(color: borderColor),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          cellStyle: const pw.TextStyle(fontSize: 10),
          headers: ['Item', 'Amount (Rs)'],
          data: [
            ['Take-Home Income', 'Rs ${fmt(ws.takeHomePaise)}'],
            ['Essentials + Bills + Debt', 'Rs ${fmt(ws.essentialsPaise)}'],
            ['Planned Savings', 'Rs ${fmt(ws.plannedSavingsPaise)}'],
            ['Flexible Spending', 'Rs ${fmt(ws.flexiblePaise)}'],
            ['Balance Check', balanceLabel],
          ],
        ),
        pw.SizedBox(height: 16),
        _sectionTitle('2. Budget Split', primary),
        pw.Row(
          children: [
            pw.Expanded(
              flex: plan.essentialsPercent.clamp(1, 100),
              child: pw.Container(height: 12, color: essentialsColor),
            ),
            pw.Expanded(
              flex: plan.savingsPercent.clamp(1, 100),
              child: pw.Container(height: 12, color: savingsColor),
            ),
            pw.Expanded(
              flex: plan.flexiblePercent.clamp(1, 100),
              child: pw.Container(height: 12, color: flexibleColor),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Essentials: ${plan.essentialsPercent}% (Rs ${fmt(plan.essentialsPaise)})  |  '
          'Savings: ${plan.savingsPercent}% (Rs ${fmt(plan.effectiveSavingsPaise)})  |  '
          'Flexible: ${plan.flexiblePercent}% (Rs ${fmt(plan.flexiblePaise)})',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.SizedBox(height: 16),
        _sectionTitle('3. Savings & Flexible Budget', primary),
        pw.Bullet(
          text:
              '12-Month Tracker Total Saved: Rs ${fmt(tracker.totalSavedPaise)} of Rs ${fmt(tracker.annualTargetPaise)} (${(tracker.progressRatio * 100).round()}%)',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.Bullet(
          text:
              'Daily Flexible Budget (${data.daysInReportMonth} days): Rs ${fmt(plan.dailyFlexiblePaise(data.daysInReportMonth))}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.SizedBox(height: 16),
        _sectionTitle('4. Upcoming Bills', primary),
        if (ws.bills.isEmpty)
          pw.Text(
            'No bills recorded for ${data.monthKey}.',
            style: pw.TextStyle(fontSize: 10, color: mutedColor),
          )
        else
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: borderColor),
            headerStyle:
                pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headers: ['Bill', 'Amount (Rs)', 'Due Date', 'Status'],
            data: [
              ...ws.bills.map(
                (b) => [
                  b.name,
                  'Rs ${fmt(b.amountPaise)}',
                  b.dueDate,
                  b.isPaid ? 'Paid' : 'Pending',
                ],
              ),
              [
                'Totals',
                'Paid: Rs ${fmt(data.paidBillsPaise)}',
                'Pending: Rs ${fmt(data.pendingBillsPaise)}',
                '',
              ],
            ],
          ),
        pw.SizedBox(height: 16),
        _sectionTitle('5. Habit & Weekly Review Checklist', primary),
        pw.Text(
          'One spending habit I will change: ${ws.spendingHabitNote.isEmpty ? "—" : ws.spendingHabitNote}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.SizedBox(height: 6),
        pw.Bullet(
          text:
              '[${ws.checkTransactions ? "x" : " "}] Check transactions   '
              '[${ws.updateSavings ? "x" : " "}] Update savings   '
              '[${ws.noteUpcomingBills ? "x" : " "}] Note upcoming bills',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _sectionTitle(String title, PdfColor color) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: color,
      ),
    ),
  );
}
