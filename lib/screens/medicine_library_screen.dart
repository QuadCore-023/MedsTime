import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../services/meds_storage.dart';
import 'add_edit_reminder_screen.dart';

class MedicineLibraryScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback? onOpenDrawer;

  const MedicineLibraryScreen({
    super.key,
    required this.storage,
    this.onOpenDrawer,
  });

  @override
  State<MedicineLibraryScreen> createState() => _MedicineLibraryScreenState();
}

class _MedicineLibraryScreenState extends State<MedicineLibraryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final allCategories = ['All', 'Pain Relief', 'Antibiotic', 'Allergy', 'Cardiovascular', 'Gastrointestinal', 'Vitamins', 'General'];

    final filtered = widget.storage.library.where((med) {
      final matchesSearch = med.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          med.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCat = _selectedCategory == 'All' || med.category == _selectedCategory;
      return matchesSearch && matchesCat;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text('Medicines', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF141D26),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search medicines (e.g. Paracetamol)...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.tealAccent),
                filled: true,
                fillColor: const Color(0xFF1A2633),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),

          // Categories horizontal scroll
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: allCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = allCategories[index];
                final isSel = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSel,
                  selectedColor: Colors.tealAccent.withValues(alpha: 0.25),
                  backgroundColor: const Color(0xFF1A2633),
                  labelStyle: TextStyle(
                    color: isSel ? Colors.tealAccent : Colors.white70,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  side: BorderSide(
                    color: isSel ? Colors.tealAccent : Colors.transparent,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Medicine list
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('No medicines found.', style: TextStyle(color: Colors.white54)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final med = filtered[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16212D),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundColor: med.color.withValues(alpha: 0.2),
                            child: Icon(Icons.medication, color: med.color, size: 26),
                          ),
                          title: Row(
                            children: [
                              Text(
                                med.name,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  med.dosage,
                                  style: TextStyle(color: med.color, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                med.description,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: med.color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  med.category,
                                  style: TextStyle(color: med.color, fontSize: 10, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.tealAccent,
                              foregroundColor: const Color(0xFF00382E),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddEditReminderScreen(
                                    storage: widget.storage,
                                    initialMedicine: med,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Add Alarm', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.tealAccent,
        foregroundColor: const Color(0xFF00382E),
        icon: const Icon(Icons.add),
        label: const Text('Add Custom Medicine', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddMedicineDialog(context),
      ),
    );
  }

  void _showAddMedicineDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController(text: '500 mg');
    final descCtrl = TextEditingController();
    String category = 'General';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF16212D),
          title: const Text('Add Medicine to Library', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Medicine Name *',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                TextField(
                  controller: dosageCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Dosage (e.g. 500 mg, 1 tablet)',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Description / Use',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  dropdownColor: const Color(0xFF1E2C3A),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  items: ['General', 'Pain Relief', 'Antibiotic', 'Allergy', 'Cardiovascular', 'Gastrointestinal', 'Vitamins']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => category = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: const Color(0xFF00382E)),
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                final newMed = MedicineItem(
                  id: 'med-${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  dosage: dosageCtrl.text.trim().isEmpty ? '1 dose' : dosageCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  category: category,
                  colorValue: 0xFF26A69A,
                  isPrebuilt: false,
                );

                widget.storage.addMedicineToLibrary(newMed);
                Navigator.of(ctx).pop();
                setState(() {});
              },
              child: const Text('Save Medicine'),
            ),
          ],
        ),
      ),
    );
  }
}
