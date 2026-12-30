import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/photo.dart';
import '../services/services.dart';

class FormPhotoPage extends StatefulWidget {
  final Photo? photo; // null = mode tambah, terisi = mode edit
  const FormPhotoPage({super.key, this.photo});

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  final _formKey = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  XFile? _gambarBaru;

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihGambar(ImageSource sumber) async {
    try {
      final hasil = await ImagePicker()
          .pickImage(source: sumber, maxWidth: 1280, imageQuality: 80);
      if (!mounted) return;
      if (hasil != null) setState(() => _gambarBaru = hasil);
    } catch (e) {
      if (!mounted) return;
      _pesan('Tidak bisa membuka gambar: $e');
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_gambarBaru == null) {
      _pesan('Pilih gambar terlebih dahulu');
      return;
    }
    try {
      final deskripsi = _deskripsi.text.trim();
      await photoService.createPhoto(
        title: _judul.text.trim(),
        description: deskripsi.isEmpty ? null : deskripsi,
        image: _gambarBaru!,
      );
      if (!mounted) return;
      _pesan('Foto tersimpan');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _pesan(e.toString());
    }
  }

  Widget _pratinjau() {
    if (_gambarBaru != null) {
      return Image.file(File(_gambarBaru!.path), fit: BoxFit.cover);
    }
    return const Center(child: Text('Belum ada gambar'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Foto')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ColoredBox(color: Colors.black12, child: _pratinjau()),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _pilihGambar(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Galeri'),
            ),
            OutlinedButton.icon(
              onPressed: () => _pilihGambar(ImageSource.camera),
              icon: const Icon(Icons.photo_camera),
              label: const Text('Kamera'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _judul,
              maxLength: 100,
              decoration: const InputDecoration(
                  labelText: 'Judul', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Judul wajib diisi'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskripsi,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _simpan, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}