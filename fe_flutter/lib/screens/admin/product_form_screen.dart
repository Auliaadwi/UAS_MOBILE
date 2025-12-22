import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../services/product_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameCtrl;
  late TextEditingController skuCtrl;
  late TextEditingController barcodeCtrl;
  late TextEditingController costCtrl;
  late TextEditingController sellCtrl;
  late TextEditingController stockCtrl;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    nameCtrl = TextEditingController(text: widget.product?.name ?? '');
    skuCtrl = TextEditingController(text: widget.product?.sku ?? '');
    barcodeCtrl = TextEditingController(text: widget.product?.barcode ?? '');
    costCtrl = TextEditingController(
        text: widget.product?.costPrice.toString() ?? '0');
    sellCtrl = TextEditingController(
        text: widget.product?.sellPrice.toString() ?? '0');
    stockCtrl = TextEditingController(
        text: widget.product?.stock.toString() ?? '0');
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    skuCtrl.dispose();
    barcodeCtrl.dispose();
    costCtrl.dispose();
    sellCtrl.dispose();
    stockCtrl.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda belum autentikasi. Silakan login.')),
      );
      setState(() => isLoading = false);
      return;
    }

    final data = {
      "name": nameCtrl.text,
      "sku": skuCtrl.text,
      "barcode": barcodeCtrl.text,
      "cost_price": costCtrl.text,
      "sell_price": sellCtrl.text,
      "stock": stockCtrl.text,
      "active": 1,
    };

    try {
      if (widget.product == null) {
        await ProductService.createProduct(data, token);
      } else {
        await ProductService.updateProduct(
          widget.product!.id,
          data,
          token,
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Produk" : "Tambah Produk"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Nama Produk"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: skuCtrl,
                decoration: const InputDecoration(labelText: "SKU"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: barcodeCtrl,
                decoration: const InputDecoration(labelText: "Barcode"),
                validator: (v) => v == null || v.isEmpty ? "Wajib diisi" : null,
              ),
              
              TextFormField(
                controller: costCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Harga Modal"),
              ),
              TextFormField(
                controller: sellCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Harga Jual"),
              ),
              TextFormField(
                controller: stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Stok"),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isLoading ? null : submit,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEdit ? "Update" : "Simpan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
