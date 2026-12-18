import 'package:supabase_flutter/supabase_flutter.dart';

typedef Setoran = Map<String, dynamic>;

class SetoranRepository {
  final _db = Supabase.instance.client;

  Future<List<Setoran>> list() async {
    return await _db
        .from('setoran_sampah')
        .select('id, jenis_sampah, berat_kg, catatan, tanggal')
        .order('created_at', ascending: false)
        .order('id', ascending: false);
  }

  Future<void> add(String jenis, double berat, String catatan) async {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    await _db
        .from('setoran_sampah')
        .insert({
          'jenis_sampah': jenis,
          'berat_kg': berat,
          'catatan': catatan,
          'tanggal': '$year-$month-$day',
        });
  }

  Future<void> edit(int id, String jenis, double berat, String catatan) async {
    final result = await _db
        .from('setoran_sampah')
        .update({
          'jenis_sampah': jenis,
          'berat_kg': berat,
          'catatan': catatan,
        })
        .eq('id', id)
        .select('id')
        .maybeSingle();
    if (result == null) throw StateError('Setoran tidak dapat diubah.');
  }

  Future<void> remove(int id) async {
    final result = await _db
        .from('setoran_sampah')
        .delete()
        .eq('id', id)
        .select('id')
        .maybeSingle();
    if (result == null) throw StateError('Setoran tidak dapat dihapus.');
  }
}