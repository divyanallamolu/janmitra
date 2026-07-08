import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:janmitra_ai/src/domain/repositories/dataset_repository.dart';

class GenerateConstituencyReportUseCase {
  final DatasetRepository datasetRepository;

  GenerateConstituencyReportUseCase(this.datasetRepository);

  Future<void> generateAndPrintReport() async {
    final pdf = pw.Document();
    
    final complaints = await datasetRepository.getComplaints();
    int total = complaints.length;
    int critical = complaints.where((c) => c.severity.toLowerCase() == 'critical').length;
    int resolved = complaints.where((c) => c.status.toLowerCase() == 'completed').length;
    
    // Top Categories
    Map<String, int> categories = {};
    for (var c in complaints) {
      categories[c.category] = (categories[c.category] ?? 0) + 1;
    }
    var sortedCategories = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCategories = sortedCategories.take(5).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text('JanMitra AI Constituency Report', style: const pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 20),
          pw.Text('Executive Summary', style: const pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Paragraph(
            text: 'This automated AI report provides an overview of the citizen complaints and infrastructure requirements in the constituency based on real-time data.',
          ),
          pw.SizedBox(height: 20),
          pw.Text('Key Statistics', style: const pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Bullet(text: 'Total Complaints: $total'),
          pw.Bullet(text: 'Critical Issues: $critical'),
          pw.Bullet(text: 'Resolved Complaints: $resolved'),
          pw.SizedBox(height: 20),
          pw.Text('Top 5 Issues by Category', style: const pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.TableHelper.fromTextArray(
            context: context,
            data: <List<String>>[
              <String>['Category', 'Complaint Count'],
              ...topCategories.map((e) => [e.key, e.value.toString()]),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text('AI Recommendations', style: const pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Paragraph(
            text: '1. Prioritize road repairs in high-density duplicate clusters.\n2. Upgrade drinking water pipelines in villages reporting critical shortages.\n3. Allocate emergency funds for Government School roof repairs.',
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Constituency_Report',
    );
  }
}
