import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'setoran_repository.dart';

class SetoranPage extends StatefulWidget {
  const SetoranPage({super.key});

  @override
  State<SetoranPage> createState() => _SetoranPageState();
}

class _SetoranPageState extends State<SetoranPage> {
  final repo = SetoranRepository();
  final auth = Supabase.instance.client.auth;
  final form = GlobalKey<FormState>();
  final jenis = TextEditingController();
  final berat = TextEditingController();
  final catatan = TextEditingController();

  late Future<List<Setoran>> items = repo.list();
  int? editingId;
  bool busy = false;

  @override
  void dispose() {
    jenis.dispose();
    berat.dispose();
    catatan.dispose();
    super.dispose();
  }

  void refresh() {
    setState(() {
      items = repo.list();
    });
  }

  void resetForm() {
    form.currentState?.reset();
    jenis.clear();
    berat.clear();
    catatan.clear();
    editingId = null;
  }

  void startEdit(Setoran item) {
    setState(() {
      form.currentState?.reset();
      editingId = item['id'] as int;
      jenis.text = item['jenis_sampah'] as String;
      berat.text = item['berat_kg'].toString();
      catatan.text = (item['catatan'] ?? '').toString();
    });
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> runAction(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      await action();
    } catch (e) {
      message(e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    if (!(form.currentState?.validate() ?? false)) return;

    final jenisText = jenis.text.trim();
    final beratValue = double.parse(berat.text.trim().replaceAll(',', '.'));
    final catatanText = catatan.text.trim();
    final currentEditId = editingId;

    await runAction(() async {
      if (currentEditId == null) {
        await repo.add(jenisText, beratValue, catatanText);
        message('Setoran ditambahkan.');
      } else {
        await repo.edit(currentEditId, jenisText, beratValue, catatanText);
        message('Setoran diperbarui.');
      }
      if (!mounted) return;
      setState(resetForm);
      refresh();
    });
  }

  Future<void> confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Setoran'),
        content: const Text('Yakin ingin menghapus setoran ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await runAction(() async {
      await repo.remove(id);
      if (!mounted) return;
      if (editingId == id) setState(resetForm);
      refresh();
      message('Setoran dihapus.');
    });
  }

  Future<void> signOut() async {
    await runAction(() async {
      await auth.signOut();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('BankSampah SDG12 - 161'),
      actions: [
        IconButton(
          onPressed: busy ? null : refresh,
          icon: const Icon(Icons.refresh),
          tooltip: 'Muat ulang',
        ),
        IconButton(
          onPressed: busy ? null : signOut,
          icon: const Icon(Icons.logout),
          tooltip: 'Keluar',
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: jenis,
                decoration: const InputDecoration(
                  labelText: 'Jenis sampah',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Jenis sampah wajib diisi.';
                  if (v.length > 100) return 'Jenis maksimal 100 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: berat,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Berat (kg)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = value?.trim().replaceAll(',', '.') ?? '';
                  final angka = double.tryParse(v);
                  if (angka == null) return 'Berat harus berupa angka.';
                  if (angka <= 0) return 'Berat harus lebih dari 0.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: catatan,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.length > 2000) return 'Catatan maksimal 2000 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: busy ? null : save,
                    child: Text(busy ? 'Memproses...' : 'Simpan'),
                  ), // FilledButton
                  if (editingId != null)
                    TextButton(
                      onPressed: busy ? null : () => setState(resetForm),
                      child: const Text('Batal edit'),
                    ), // TextButton
                ],
              ),
            ],
          ), // Column
        ), // Form
        const Divider(),
        FutureBuilder<List<Setoran>>(
          future: items,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return const Text('Gagal memuat. Tekan ikon Muat ulang.');
            }
            final rows = snap.data ?? <Setoran>[];
            if (rows.isEmpty) return const Text('Belum ada setoran.');
            return Column(
              children: rows
                  .map(
                    (item) => ExpansionTile(
                      title: Text((item['jenis_sampah'] ?? '').toString()),
                      subtitle: Text(
                        '${item['berat_kg']} kg - ${item['tanggal']}',
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text((item['catatan'] ?? '').toString()),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            children: [
                              TextButton(
                                onPressed: busy ? null : () => startEdit(item),
                                child: const Text('Edit'),
                              ), // TextButton
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () => confirmDelete(item['id'] as int),
                                child: const Text('Hapus'),
                              ), // TextButton
                            ],
                          ), // Wrap
                        ),
                      ],
                    ), // ExpansionTile
                  )
                  .toList(),
            );
          },
        ),
      ],
    ),
  );
}