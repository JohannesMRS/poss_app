import 'package:flutter/material.dart';
import 'package:pos_backend/widgets/max_width_box.dart';
import 'package:provider/provider.dart';


import '../models/product.dart';
import '../providers/product_provider.dart';
import '../services/api_service.dart'; // untuk ApiException


class ProductFormScreen extends StatefulWidget {
  final Product? product; // null = tambah, ada = edit
  const ProductFormScreen({super.key, this.product});


  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}


class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameC;
  late final TextEditingController _skuC;
  late final TextEditingController _priceC;
  late final TextEditingController _stockC;
  late final TextEditingController _categoryC;
  late final TextEditingController _descC;
  bool _isActive = true;
  bool _saving = false;


  bool get _isEdit => widget.product != null;


  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameC = TextEditingController(text: p?.name ?? '');
    _skuC = TextEditingController(text: p?.sku ?? '');
    _priceC = TextEditingController(text: p != null ? p.price.toStringAsFixed(0) : '');
    _stockC = TextEditingController(text: p != null ? '${p.stock}' : '');
    _categoryC = TextEditingController(text: p?.category ?? '');
    _descC = TextEditingController(text: p?.description ?? '');
    _isActive = p?.isActive ?? true;
  }


  @override
  void dispose() {
    _nameC.dispose();
    _skuC.dispose();
    _priceC.dispose();
    _stockC.dispose();
    _categoryC.dispose();
    _descC.dispose();
    super.dispose();
  }


  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);


    final data = Product(
      name: _nameC.text.trim(),
      sku: _skuC.text.trim().isEmpty ? null : _skuC.text.trim(),
      description: _descC.text.trim().isEmpty ? null : _descC.text.trim(),
      price: double.parse(_priceC.text),
      stock: int.parse(_stockC.text),
      category: _categoryC.text.trim().isEmpty ? null : _categoryC.text.trim(),
      isActive: _isActive,
    );


    final provider = context.read<ProductProvider>();
    try {
      if (_isEdit) {
        await provider.update(widget.product!.id!, data);
      } else {
        await provider.create(data);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Produk berhasil diperbarui.' : 'Produk berhasil ditambahkan.'),
        backgroundColor: Colors.green,
      ));
      Navigator.pop(context); // daftar sudah otomatis ter-update
    } on ApiException catch (e) {
      if (!mounted) return;
      // e.message dari backend (mis. "SKU sudah digunakan produk lain.")
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Tidak dapat terhubung ke server.'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: MaxWidthBox(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameC,
                    decoration: const InputDecoration(labelText: 'Nama produk *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _skuC,
                    decoration: const InputDecoration(labelText: 'SKU (opsional)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _priceC,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Harga *', prefixText: 'Rp ', border: OutlineInputBorder()),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Harga wajib diisi';
                      final n = num.tryParse(v);
                      if (n == null) return 'Harga harus berupa angka';
                      if (n < 0) return 'Harga tidak boleh negatif';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stockC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stok *', border: OutlineInputBorder()),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Stok wajib diisi';
                      final n = int.tryParse(v);
                      if (n == null) return 'Stok harus bilangan bulat';
                      if (n < 0) return 'Stok tidak boleh negatif';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _categoryC,
                    decoration: const InputDecoration(labelText: 'Kategori (opsional)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descC,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Deskripsi (opsional)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    title: const Text('Produk aktif'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }
}
