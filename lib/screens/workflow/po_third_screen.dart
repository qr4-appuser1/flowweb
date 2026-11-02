import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart'as fp;

class DynamicWorkflowApp1 extends StatelessWidget {
  const DynamicWorkflowApp1({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enterprise Workflow Engine',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6), // Vibrant Modern Blue
          primary: const Color(0xFF1E3A8A),  // Deep Navy Primary
          secondary: const Color(0xFF06B6D4), // Cyan Accent
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        fontFamily: 'Roboto',
      ),
      home: const WorkflowShell(),
    );
  }
}

class WorkflowShell extends StatefulWidget {
  const WorkflowShell({super.key});

  @override
  State<WorkflowShell> createState() => _WorkflowShellState();
}

class _WorkflowShellState extends State<WorkflowShell> {
  bool _isSubmitting = false;
  bool isRequired = false;
  bool _isUploadingExcel = false;
  // Workflow Stages Navigation
  final List<dynamic> _stages = [
  {'title': 'Purchase Order (PO)', 'icon': Icons.assignment_rounded, 'key': 'PO', 'color': 0xFF3B82F6},
  {'title': 'Invoice', 'icon': Icons.receipt_long_rounded, 'key': 'INV', 'color': 0xFF8B5CF6},
  {'title': 'Delivery Challan', 'icon': Icons.local_shipping_rounded, 'key': 'DC', 'color': 0xFFF59E0B},
  {'title': 'Unloading Log', 'icon': Icons.inventory_2_rounded, 'key': 'UL', 'color': 0xFF10B981},
  ];

  String? _selectedStageKey; // Null initially for Overview Dashboard
  bool _isPoConfigured = false;

  // Central Mock Document Data Map with rich attributes for tabular inspection
  final Map<String, List<dynamic>> _stageDocuments = {
  'PO': [
  {
  'id': 'PO-2026-801',
  'vendor': 'Acme Logistics Corp',
  'company_id': 'COMPANY-002',
  'user_id': 'USER-002',
  'amount': '\$12,450.00',
  'status': 'Approved',
  'date': '2026-11-01',
  'items': [
  {'sku': 'SKU-001', 'name': 'Industrial Steel Rods', 'qty': '150 pcs', 'price': '\$45.00'},
  {'sku': 'SKU-002', 'name': 'Heavy Duty Bolts (Box)', 'qty': '50 boxes', 'price': '\$100.00'},
  ]
  },
  {
  'id': 'PO-2026-802',
  'vendor': 'Global Supply Co',
  'company_id': 'COMPANY-002',
  'user_id': 'USER-002',
  'amount': '\$8,300.00',
  'status': 'Draft',
  'date': '2026-11-02',
  'items': [
  {'sku': 'SKU-005', 'name': 'Copper Wiring Spools', 'qty': '20 units', 'price': '\$415.00'},
  ]
  },
  ],
  'INV': [],
  'DC': [],
  'UL': [],
  };

  final List<dynamic> _customHeaders = [
  {
  "user_id": "COMPANY-002",
  "module": "purchase_order",
  "level": "header",
  "field_name": "company_id",
  "type": "str",
  "display_order": 1,
  "required": true
  }
  ];

  // 1. Initial Setup Modal
  void _openInitialSetupModal() {
    final fieldNameController = TextEditingController();
    String fieldType = 'str';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Initial Configuration & Headers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Text('Declare required custom fields before processing import batches.', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: const BorderSide(color: Color(0xFF3B82F6)),
                ),

                onPressed: _isUploadingExcel
                    ? null
                    : () async {
                  // Pick Excel or CSV file
                  final pickedFiles = await fp.FilePicker.pickFiles(
                    type: fp.FileType.custom,
                    allowedExtensions: ['xlsx', 'xls', 'csv'],
                  );

                  // Version 13 returns List<PlatformFile> directly
                  if (pickedFiles.isEmpty) return;

                  final file = pickedFiles.first;

                  setState(() {
                    _isUploadingExcel = true;
                  });

                  try {
                    // Read file bytes (Flutter Web compatible)
                    final Uint8List fileBytes =
                    await file.readAsBytes();

                    if (fileBytes.isEmpty) {
                      throw Exception('Selected file is empty.');
                    }

                    final uri = Uri.parse(
                      'https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/UploadExcel',
                    );

                    final request = http.MultipartRequest(
                      'POST',
                      uri,
                    );

                    request.fields['module'] = 'purchase_order';
                    request.fields['user_id'] = 'COMPANY-002';
                    request.fields['level'] = 'items';

                    // Attach Excel/CSV file
                    request.files.add(
                      http.MultipartFile.fromBytes(
                        'file',
                        fileBytes,
                        filename: file.name,
                      ),
                    );

                    // Send API request
                    final streamedResponse = await request.send();

                    final response =
                    await http.Response.fromStream(streamedResponse);

                    if (!mounted) return;

                    if (response.statusCode == 200 ||
                        response.statusCode == 201) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Excel Template Uploaded successfully!',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Upload failed: ${response.body}',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Upload error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isUploadingExcel = false;
                      });
                    }
                  }
                },

                icon: _isUploadingExcel
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF3B82F6),
                  ),
                )
                    : const Icon(
                  Icons.upload_file_rounded,
                  color: Color(0xFF3B82F6),
                ),

                label: Text(
                  _isUploadingExcel
                      ? 'Uploading Excel...'
                      : 'Upload Item Fields Excel Template',
                  style: const TextStyle(
                    color: Color(0xFF3B82F6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Active Custom Headers:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _customHeaders.map((h) => Chip(
                  label: Text(
                    '${h['field_name']} (${h['type']})${h['required'] == true ? ' *' : ''}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: const Color(0xFFEFF6FF),
                  labelStyle: const TextStyle(color: Color(0xFF1D4ED8)),
                )).toList(),
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: fieldNameController,
                          decoration: InputDecoration(
                            labelText: 'New Header Field',
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: fieldType,
                        items: const [
                          DropdownMenuItem(value: 'str', child: Text('Text')),
                          DropdownMenuItem(value: 'int', child: Text('Number')),
                          DropdownMenuItem(value: 'bool', child: Text('Boolean')), // Added Boolean type
                        ],
                        onChanged: (val) => setModalState(() => fieldType = val!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Required Checkbox Toggle
                      Row(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: isRequired,
                              onChanged: (val) => setModalState(() => isRequired = val ?? false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text('Is Required Field', style: TextStyle(fontSize: 13, color: Colors.black87)),
                        ],
                      ),
                      // Submit Button (with loading indicator)
                      _isSubmitting
                          ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                          : IconButton(
                        icon: const Icon(Icons.add_circle_rounded, color: Color(0xFF3B82F6), size: 32),
                        onPressed: () async {
                          if (fieldNameController.text.trim().isNotEmpty) {
                            final newFieldPayload = {
                              "user_id": "COMPANY-002",
                              "module": "purchase_order",
                              "level": "header",
                              "field_name": fieldNameController.text.trim(),
                              "type": fieldType,
                              "display_order": _customHeaders.length + 1,
                              "required": isRequired, // Uses dynamic toggle state
                            };
                            print(newFieldPayload);

                            setModalState(() => _isSubmitting = true);

                            try {
                              final response = await http.post(
                                Uri.parse('https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/CustomFields'),
                                //headers: {'Content-Type': 'application/json'},
                               // body: newFieldPayload
                               body: jsonEncode(newFieldPayload),
                              );
                              print(response.body);

                              if (response.statusCode == 200 || response.statusCode == 201) {
                                setState(() {
                                  _customHeaders.add(newFieldPayload);
                                });
                                fieldNameController.clear();
                                setModalState(() {
                                  isRequired = false; // Reset checkbox
                                  fieldType = 'str'; // Reset dropdown
                                });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to add field: ${response.body}')),
                                );
                              }
                            } catch (e,stack) {
                              print(stack);
                              print(e.toString());
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Network error: $e')),
                              );
                            } finally {
                              setModalState(() => _isSubmitting = false);
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  setState(() => _isPoConfigured = true);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('CustomFields saved successfully!')),
                  );
                },
                child: const Text('Save & Lock Configuration', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Create / Import Purchase Order Modal
  void _openCreatePoModal() {
    final poIdController = TextEditingController(text: 'PO-2026-${DateTime.now().millisecond}');
    final vendorController = TextEditingController(text: 'Prime Industrial Supplies');
    final amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('New Purchase Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 16),
            TextField(controller: poIdController, decoration: InputDecoration(labelText: 'PO ID', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 12),
            TextField(controller: vendorController, decoration: InputDecoration(labelText: 'Vendor Name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 12),
            TextField(controller: amountController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Total Amount (\$)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PO Excel file attached.'))),
              icon: const Icon(Icons.attach_file),
              label: const Text('Attach PO Excel Payload'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                setState(() {
                  _stageDocuments['PO']!.add({
                    'id': poIdController.text,
                    'vendor': vendorController.text,
                    'company_id': 'COMPANY-002',
                    'user_id': 'USER-002',
                    'amount': amountController.text.isEmpty ? '\$5,000.00' : '\$${amountController.text}',
                    'status': 'Submitted',
                    'date': '2026-11-02',
                    'items': [{'sku': 'SKU-999', 'name': 'Imported Bulk Stock', 'qty': '10 units', 'price': 'Standard'}]
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PO successfully submitted via purchase_order_import_post!')));
              },
              child: const Text('Submit Purchase Order', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Move document to next stage confirmation dialog
  void _advanceDocumentStage(Map<String, dynamic> doc, String currentStageKey) {
    String nextStageKey = 'INV';
    if (currentStageKey == 'INV') nextStageKey = 'DC';
    if (currentStageKey == 'DC') nextStageKey = 'UL';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Stage Advancement'),
        content: Text('Send document ${doc['id']} forward to the $nextStageKey stage?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              setState(() {
                _stageDocuments[currentStageKey]!.remove(doc);
                _stageDocuments[nextStageKey]!.add({...doc, 'status': 'Active ($nextStageKey)'});
              });
              //Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail view if open
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Successfully advanced document to $nextStageKey! 🎉')));
            },
            child: const Text('Confirm & Proceed'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Text(_selectedStageKey == null ? 'Enterprise Workflow Hub' : 'Stage: $_selectedStageKey Hub', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        elevation: 0,
        actions: [
          if (_selectedStageKey == 'PO')
            IconButton(
              icon: Icon(Icons.settings_suggest_rounded, color: _isPoConfigured ? Colors.greenAccent : Colors.amberAccent),
              tooltip: 'Configure PO Fields',
              onPressed: _openInitialSetupModal,
            ),
        ],
      ),
      drawer: _buildNavigationDrawer(),
      body: _selectedStageKey == null ? _buildWelcomeOverview() : _buildStageDocumentHub(_selectedStageKey!),
    );
  }

  // Navigation Drawer
  Drawer _buildNavigationDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1E3A8A)),
            accountName: const Text('Supply Chain Manager', style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text('COMPANY-002 | USER-002'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text('SC', style: TextStyle(color: const Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('WORKFLOW PIPELINE STAGES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
            ),
          ),
          ..._stages.map((stage) {
            bool isSelected = _selectedStageKey == stage['key'];
            return ListTile(
              leading: Icon(stage['icon'], color: isSelected ? const Color(0xFF3B82F6) : Colors.blueGrey),
              title: Text(stage['title'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? const Color(0xFF1E3A8A) : Colors.black87)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(10)),
                child: Text('${_stageDocuments[stage['key']]?.length ?? 0}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              selected: isSelected,
              selectedTileColor: const Color(0xFFEFF6FF),
              onTap: () {
                setState(() => _selectedStageKey = stage['key']);
                Navigator.pop(context);
              },
            );
          }),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.dashboard_rounded),
            title: const Text('Overview Dashboard'),
            onTap: () {
              setState(() => _selectedStageKey = null);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Overview Dashboard
  Widget _buildWelcomeOverview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Supply Chain Control Center', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 6),
          const Text('Select a stage below to inspect documents, view tabular attributes, and progress payloads.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.15,
            ),
            itemCount: _stages.length,
            itemBuilder: (context, index) {
              final stage = _stages[index];
              final count = _stageDocuments[stage['key']]?.length ?? 0;
              return InkWell(
                onTap: () => setState(() => _selectedStageKey = stage['key']),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            backgroundColor: Color(stage['color']).withOpacity(0.1),
                            child: Icon(stage['icon'], color: Color(stage['color'])),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Color(stage['color']).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                            child: Text('$count Docs', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(stage['color']))),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stage['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                          const SizedBox(height: 2),
                          const Text('Tap to view hub', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          )
        ],
      ),
    );
  }

  // Stage Document Hub
  Widget _buildStageDocumentHub(String stageKey) {
    final docs = _stageDocuments[stageKey] ?? [];

    return Column(
      children: [
        if (stageKey == 'PO' && !_isPoConfigured)
          Container(
            color: const Color(0xFFFEF3C7),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('PO initial headers and fields are not configured yet.', style: TextStyle(fontSize: 12, color: Color(0xFF92400E), fontWeight: FontWeight.w500)),
                ),
                TextButton(onPressed: _openInitialSetupModal, child: const Text('Configure', style: TextStyle(fontWeight: FontWeight.bold)))
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Active $stageKey Documents', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    if (stageKey == 'PO')
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          if (!_isPoConfigured) {
                            _openInitialSetupModal();
                          } else {
                            _openCreatePoModal();
                          }
                        },
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Create PO'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: docs.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.folder_open_rounded, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text('No documents in $stageKey stage.', style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  )
                      : ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _openDocumentDetailModal(doc, stageKey),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: const Color(0xFFEFF6FF),
                                  child: const Icon(Icons.description_rounded, color: Color(0xFF3B82F6)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(doc['id'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                                      const SizedBox(height: 2),
                                      Text('Vendor: ${doc['vendor']} • Date: ${doc['date']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(doc['amount'], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                                      child: Text(doc['status'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 8),
                                if (stageKey != 'UL')
                                  IconButton(
                                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF94A3B8)),
                                    onPressed: () => _openDocumentDetailModal(doc, stageKey),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Document Detail Screen / Modal showing all data as a table & Send to Next Stage Button
  void _openDocumentDetailModal(Map<String, dynamic> doc, String stageKey) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_rounded, color: Color(0xFF3B82F6)),
                      const SizedBox(width: 8),
                      Text('Document: ${doc['id']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    ],
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(height: 24),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    const Text('Header & Metadata', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B))),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                      child: Column(
                        children: [
                          _buildDetailRow('Vendor Name', doc['vendor']),
                          _buildDetailRow('Company ID', doc['company_id']),
                          _buildDetailRow('User ID', doc['user_id']),
                          _buildDetailRow('Total Valuation', doc['amount']),
                          _buildDetailRow('Creation Date', doc['date']),
                          _buildDetailRow('Current Status', doc['status']),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Item Table Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B))),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Table(
                          border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade200, width: 1)),
                          columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1)},
                          children: [
                            const TableRow(
                              decoration: BoxDecoration(color: Color(0xFFF1F5F9)),
                              children: [
                                Padding(padding: EdgeInsets.all(10), child: Text('SKU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                Padding(padding: EdgeInsets.all(10), child: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                Padding(padding: EdgeInsets.all(10), child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                Padding(padding: EdgeInsets.all(10), child: Text('Price', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              ],
                            ),
                            ...(doc['items'] as List).map((item) => TableRow(
                              children: [
                                Padding(padding: const EdgeInsets.all(10), child: Text(item['sku'], style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(10), child: Text(item['name'], style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(10), child: Text(item['qty'], style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(10), child: Text(item['price'], style: const TextStyle(fontSize: 12))),
                              ],
                            ))
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (stageKey != 'UL')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _advanceDocumentStage(doc, stageKey),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Send Document to Next Stage', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }
}