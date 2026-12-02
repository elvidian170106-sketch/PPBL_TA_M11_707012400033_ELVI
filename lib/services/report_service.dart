import '../main.dart';
import '../models/report.dart';

class ReportService {
  // READ: RLS otomatis hanya mengembalikan laporan milik user yang login
  Future<List<Report>> getReports() async {
    final data = await supabase
        .from('reports')
        .select()
        .order('tanggal', ascending: false)
        .order('created_at', ascending: false);
    return data.map((e) => Report.fromMap(e)).toList();
  }

  // CREATE
  Future<void> addReport(Report report) async {
    await supabase.from('reports').insert(report.toMap());
  }

  // UPDATE
  Future<void> updateReport(Report report) async {
    await supabase
        .from('reports')
        .update(report.toMap())
        .eq('id', report.id!);
  }

  // DELETE
  Future<void> deleteReport(int id) async {
    await supabase.from('reports').delete().eq('id', id);
  }
}