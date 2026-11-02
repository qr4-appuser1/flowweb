import 'package:flutter/material.dart';


class DynamicWorkflowApp extends StatelessWidget {
  const DynamicWorkflowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enterprise Workflow Engine',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5), // Premium Indigo
          secondary: const Color(0xFF0EA5E9), // Sky Blue Accent
          surface: const Color(0xFFF8FAFC),
        ),
        useMaterial3: true,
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
  // Workflow Stages Navigation
  final List<dynamic> _stages = [
  {'title': 'Purchase Order (PO)', 'icon': Icons.assignment_outlined, 'key': 'PO'},
  {'title': 'Invoice', 'icon': Icons.receipt_long_outlined, 'key': 'INV'},
  {'title': 'Delivery Challan', 'icon': Icons.local_shipping_outlined, 'key': 'DC'},
  {'title': 'Unloading Log', 'icon': Icons.inventory_2_outlined, 'key': 'UL'},
  ];

  String? _selectedStageKey; // Null initially until user selects from drawer/dashboard
  bool _isPoConfigured = false; // Tracks if initial field declaration/headers setup is complete

  // Central Mock Document Data Map
  final Map<String, List<dynamic>> _stageDocuments = {
  'PO': [
  {'id': 'PO-2026-801', 'vendor': 'Acme Logistics', 'amount': '\$12,450.00', 'status': 'Approved', 'date': '2026-11-01'},
  {'id': 'PO-2026-802', 'vendor': 'Global Supply Co', 'amount': '\$8,300.00', 'status': 'Draft', 'date': '2026-11-02'},
  ],
  'INV': [],
  'DC': [],
  'UL': [],
  };

  // Custom Headers configured during setup step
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

  // 1. Initial Setup Modal for Custom Fields & Excel Config
  void _openInitialSetupModal() {
    final fieldNameController = TextEditingController();
    String fieldType = 'str';
    bool isRequired = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
                  const Text('Initial Configuration: Custom Fields & Headers',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const Text(
                'Configure your PO initial structure once before creating documents.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),

              // Excel File Upload Payload trigger
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Color(0xFF4F46E5)),
                ),
                onPressed: () {
                  // Simulates API Payload: https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/UploadExcel
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('API: Upload Excel Items fields configured successfully!\nEndpoint: UploadExcel'),
                    ),
                  );
                },
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Item Fields Excel Template'),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const Text('Defined Header Custom Fields:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),

              // Render current list of headers
              Wrap(
                spacing: 8,
                children: _customHeaders
                    .map((h) => Chip(
                  label: Text('${h['field_name']} (${h['type']})'),
                  backgroundColor: const Color(0xFFEEF2FF),
                ))
                    .toList(),
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: fieldNameController,
                      decoration: const InputDecoration(labelText: 'New Header Name', isDense: true, border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: fieldType,
                    items: const [
                      DropdownMenuItem(value: 'str', child: Text('String')),
                      DropdownMenuItem(value: 'int', child: Text('Integer')),
                      DropdownMenuItem(value: 'bool', child: Text('Boolean')),
                    ],
                    onChanged: (val) => setModalState(() => fieldType = val!),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF4F46E5)),
                    onPressed: () {
                      if (fieldNameController.text.isNotEmpty) {
                        setState(() {
                          _customHeaders.add({
                            "user_id": "COMPANY-002",
                            "module": "purchase_order",
                            "level": "header",
                            "field_name": fieldNameController.text,
                            "type": fieldType,
                            "display_order": _customHeaders.length + 1,
                            "required": isRequired
                          });
                        });
                        fieldNameController.clear();
                        setModalState(() {});
                      }
                    },
                  )
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: () {
                  setState(() => _isPoConfigured = true);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Headers saved via API: CustomFields successfully!')),
                  );
                },
                child: const Text('Save & Complete Initial Setup'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Add / Import Purchase Order Modal
  void _openCreatePoModal() {
    final companyIdController = TextEditingController(text: 'COMPANY-002');
    final userIdController = TextEditingController(text: 'USER-002');
    final poIdController = TextEditingController(text: 'PO-2026-${DateTime.now().millisecond}');
    final amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
            const Text('Create / Import Purchase Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: companyIdController,
              decoration: const InputDecoration(labelText: 'Company ID', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: userIdController,
              decoration: const InputDecoration(labelText: 'User ID', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: poIdController,
              decoration: const InputDecoration(labelText: 'PO Reference ID', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Total Valuation (\$)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PO Excel file attached for import upload.')),
                );
              },
              icon: const Icon(Icons.attach_file),
              label: const Text('Attach PO Excel File'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
              onPressed: () {
                setState(() {
                  _stageDocuments['PO']!.add({
                    'id': poIdController.text,
                    'vendor': 'New Supplier Ltd',
                    'amount': amountController.text.isEmpty ? '\$5,000.00' : '\$${amountController.text}',
                    'status': 'Submitted',
                    'date': '2026-11-02'
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PO Post Payload sent to purchase_order_import_post endpoint!')),
                );
              },
              child: const Text('Submit Purchase Order'),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Move document to next stage
  void _advanceDocumentStage(Map<String, dynamic> doc, String currentStageKey) {
    String nextStageKey = 'INV';
    if (currentStageKey == 'INV') nextStageKey = 'DC';
    if (currentStageKey == 'DC') nextStageKey = 'UL';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Advance Workflow Stage'),
        content: Text('Confirm sending document ${doc['id']} to the next stage ($nextStageKey)?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () {
              setState(() {
                _stageDocuments[currentStageKey]!.remove(doc);
                _stageDocuments[nextStageKey]!.add({...doc, 'status': 'In-Progress ($nextStageKey)'});
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Document ${doc['id']} advanced to $nextStageKey stage!')),
              );
            },
            child: const Text('Confirm & Advance'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedStageKey == null ? 'Enterprise Workflow' : 'Stage: $_selectedStageKey Hub'),
        actions: [
          if (_selectedStageKey == 'PO')
            IconButton(
              icon: Icon(Icons.settings_suggest, color: _isPoConfigured ? Colors.green : Colors.orange),
              tooltip: 'Configure PO Fields',
              onPressed: _openInitialSetupModal,
            ),
        ],
      ),
      // Dynamic Navigation Drawer
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF4F46E5)),
              accountName: const Text('Company Logistics User', style: TextStyle(fontWeight: FontWeight.bold)),
              accountEmail: const Text('user_id: USER-002 | company: COMPANY-002'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text('C2', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('DYNAMIC WORKFLOW STAGES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
            ),
            ..._stages.map((stage) {
              bool isSelected = _selectedStageKey == stage['key'];
              return ListTile(
                leading: Icon(stage['icon'], color: isSelected ? const Color(0xFF4F46E5) : Colors.black87),
                title: Text(stage['title'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                trailing: Chip(
                  label: Text('${_stageDocuments[stage['key']]?.length ?? 0}'),
                  visualDensity: VisualDensity.compact,
                ),
                selected: isSelected,
                selectedTileColor: const Color(0xFFEEF2FF),
                onTap: () {
                  setState(() => _selectedStageKey = stage['key']);
                  Navigator.pop(context); // Close drawer
                },
              );
            }),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Overview Dashboard'),
              onTap: () {
                setState(() => _selectedStageKey = null);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: _selectedStageKey == null ? _buildWelcomeOverview() : _buildStageDocumentHub(_selectedStageKey!),
    );
  }

  // Dashboard view when no stage is explicitly opened
  Widget _buildWelcomeOverview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Workflow Pipeline Dashboard', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Select a stage from the drawer or cards below to manage documents.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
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
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF4F46E5).withOpacity(0.1),
                        child: Icon(stage['icon'], color: const Color(0xFF4F46E5)),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stage['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('$count Documents', style: const TextStyle(fontSize: 12, color: Colors.grey)),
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

  // Detailed Stage View
  Widget _buildStageDocumentHub(String stageKey) {
    final docs = _stageDocuments[stageKey] ?? [];

    return Column(
      children: [
        // Top banner notification for initial configuration
        if (stageKey == 'PO' && !_isPoConfigured)
          Container(
            color: const Color(0xFFFEF3C7),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706)),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'PO initial custom fields and headers are not set up.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF92400E)),
                  ),
                ),
                TextButton(
                  onPressed: _openInitialSetupModal,
                  child: const Text('Configure Now'),
                )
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
                    Text('Stage: $stageKey Records', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    if (stageKey == 'PO')
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), foregroundColor: Colors.white),
                        onPressed: () {
                          if (!_isPoConfigured) {
                            _openInitialSetupModal();
                          } else {
                            _openCreatePoModal();
                          }
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New PO'),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: docs.isEmpty
                      ? Center(child: Text('No active documents in stage $stageKey.'))
                      : ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFEEF2FF),
                            child: Icon(Icons.article, color: Color(0xFF4F46E5)),
                          ),
                          title: Text(doc['id'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Supplier: ${doc['vendor']} • Date: ${doc['date']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(doc['amount'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              if (stageKey != 'UL')
                                IconButton(
                                  icon: const Icon(Icons.send_outlined, color: Colors.green),
                                  tooltip: 'Send to Next Stage',
                                  onPressed: () => _advanceDocumentStage(doc, stageKey),
                                )
                            ],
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
}