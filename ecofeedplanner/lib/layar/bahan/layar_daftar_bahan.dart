import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/widget_memuat.dart';
import '../../penyedia/penyedia_bahan.dart';

class MaterialListScreen extends StatelessWidget {
  const MaterialListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MaterialProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bahan Alternatif'),
        actions: [
          IconButton(
            onPressed: provider.loadMaterials,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: provider.isLoading
          ? const LoadingWidget(label: 'Memuat bahan...')
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: provider.setQuery,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Cari bahan, kategori, atau protein',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: provider.filteredMaterials.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final material = provider.filteredMaterials[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.green.withValues(alpha: 0.14),
                                    child: const Icon(Icons.eco_outlined, color: Colors.green),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(material.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                        Text(material.category, style: TextStyle(color: Colors.grey.shade600)),
                                      ],
                                    ),
                                  ),
                                  Text('Rp ${material.pricePerKg.toStringAsFixed(0)}/kg'),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _chip('Protein ${material.protein.toStringAsFixed(0)}%'),
                                  _chip(material.source),
                                ],
                              ),
                              if (material.note.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(material.note, style: TextStyle(color: Colors.grey.shade700)),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}
