import 'package:flutter/material.dart';



class WorkflowApp extends StatelessWidget {
  const WorkflowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workflow Document Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Indigo primary
          secondary: const Color(0xFFF59E0B), // Amber accent
          surface: const Color(0xFFF8FAFC),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const WorkflowDashboardScreen(),
    );
  }
}

class WorkflowDashboardScreen extends StatefulWidget {
  const WorkflowDashboardScreen({super.key});

  @override
  State<WorkflowDashboardScreen> createState() => _WorkflowDashboardScreenState();
}

class _WorkflowDashboardScreenState extends State<WorkflowDashboardScreen> {
  // Workflow stages
  final List<String> _stages = ['Purchase Order (PO)', 'Invoice', 'Delivery Challan', 'Unloading'];
  int _currentStageIndex = 0; // 0: PO, 1: Invoice, 2: Challan, 3: Unloading

  // Mock Data for Documents mapped by PO ID
  final Map<String, List> _poDocuments = {
  'PO-2026-801': [
  {'type': 'Purchase Order', 'id': 'PO-2026-801', 'status': 'Approved', 'date': '2026-11-01', 'amount': '\$12,450.00'},
  {'type': 'Invoice', 'id': 'INV-9012', 'status': 'Pending Verification', 'date': '2026-11-02', 'amount': '\$12,450.00'},
  {'type': 'Delivery Challan', 'id': 'DC-4411', 'status': 'Dispatched', 'date': '2026-11-02', 'amount': 'N/A'},
  {'type': 'Unloading Log', 'id': 'UL-102', 'status': 'Awaiting Arrival', 'date': 'Pending', 'amount': 'N/A'},
  ],
  'PO-2026-802': [
  {'type': 'Purchase Order', 'id': 'PO-2026-802', 'status': 'Draft', 'date': '2026-11-02', 'amount': '\$8,300.00'},
  ],
  };

  String _selectedPO = 'PO-2026-801';

  // Fetch PO Report Dialog
  void _fetchPOReport(String poId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.analytics, color: Color(0xFF6366F1)),
            const SizedBox(width: 8),
            Text('Report: $poId'),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReportRow('Total Line Items:', '14 SKUs'),
              _buildReportRow('Vendor Fulfillment:', '92% Rate'),
              _buildReportRow('Quality Audit:', 'Passed ✅'),
              _buildReportRow('Financial Status:', 'Fully Funded'),
              const Divider(height: 24),
              const Text('Summary: All items verified against contract terms and dispatch schedules.',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('PO Report for $poId downloaded successfully!')),
              );
            },
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  Widget _buildReportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  // Create / Edit Document Bottom Sheet
  void _openDocumentForm({Map<String, dynamic>? existingDoc}) {
    final idController = TextEditingController(text: existingDoc?['id'] ?? 'DOC-${DateTime.now().millisecond}');
    final amountController = TextEditingController(text: existingDoc?['amount'] ?? '');
    String selectedType = existingDoc?['type'] ?? _stages[_currentStageIndex];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    existingDoc == null ? 'Create New Document' : 'Edit Document',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.clear_all, color: Colors.redAccent),
                    tooltip: 'Clear Form',
                    onPressed: () {
                      setModalState(() {
                        amountController.clear();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'Document Type', border: OutlineInputBorder()),
                items: _stages.map((stage) => DropdownMenuItem(value: stage, child: Text(stage))).toList(),
                onChanged: (val) => setModalState(() => selectedType = val!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: idController,
                decoration: const InputDecoration(labelText: 'Document Reference ID', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount / Valuation (\$)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          _poDocuments.putIfAbsent(_selectedPO, () => []);
                          if (existingDoc != null) {
                            existingDoc['id'] = idController.text;
                            existingDoc['amount'] = amountController.text.isEmpty ? 'N/A' : '\$${amountController.text}';
                          } else {
                            _poDocuments[_selectedPO]!.add({
                              'type': selectedType,
                              'id': idController.text,
                              'status': 'Active',
                              'date': '2026-11-02',
                              'amount': amountController.text.isEmpty ? 'N/A' : '\$${amountController.text}',
                            });
                          }
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Document successfully saved!')),
                        );
                      },
                      child: const Text('Save Document'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Advance Workflow Confirmation
  void _confirmAndProceed() {
    if (_currentStageIndex < _stages.length - 1) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Stage Completion'),
          content: Text('Are you sure you want to approve and move from "${_stages[_currentStageIndex]}" to "${_stages[_currentStageIndex + 1]}"?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _currentStageIndex++;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Workflow advanced to: ${_stages[_currentStageIndex]} 🎉')),
                );
              },
              child: const Text('Confirm & Proceed'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workflow is already at the final stage (Unloading completed)!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = _poDocuments[_selectedPO] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Supply Chain & Workflow Hub', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'Fetch PO Report',
            onPressed: () => _fetchPOReport(_selectedPO),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Center(
              child: DropdownButton<String>(
                value: _selectedPO,
                dropdownColor: Colors.white,
                underline: const SizedBox(),
                items: _poDocuments.keys.map((po) => DropdownMenuItem(value: po, child: Text(po, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPO = val);
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Workflow Visual Stepper Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            color: Colors.white,
            child: Row(
              children: List.generate(_stages.length, (index) {
                bool isCompleted = index < _currentStageIndex;
                bool isCurrent = index == _currentStageIndex;
                return Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (index > 0)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: index <= _currentStageIndex ? const Color(0xFF6366F1) : Colors.grey.shade300,
                              ),
                            ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted
                                  ? Colors.green
                                  : isCurrent
                                  ? const Color(0xFF6366F1)
                                  : Colors.grey.shade300,
                            ),
                            child: Center(
                              child: isCompleted
                                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                                  : Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          if (index < _stages.length - 1)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: index < _currentStageIndex ? const Color(0xFF6366F1) : Colors.grey.shade300,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _stages[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent ? const Color(0xFF6366F1) : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const Divider(height: 1),

          // 2. Main Body: Associated Documents List
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Documents for $_selectedPO',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        onPressed: () => _openDocumentForm(),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Document'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: docs.isEmpty
                        ? const Center(child: Text('No documents found for this PO.'))
                        : ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF6366F1).withOpacity(0.1),
                              child: const Icon(Icons.description, color: Color(0xFF6366F1)),
                            ),
                            title: Text(doc['type'], style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('ID: ${doc['id']} • Date: ${doc['date']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(doc['amount'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(doc['status'], style: const TextStyle(fontSize: 10, color: Colors.blue)),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.grey),
                                  onPressed: () => _openDocumentForm(existingDoc: doc),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom Action Bar for Workflow Progression
          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
              color: Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _fetchPOReport(_selectedPO),
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Fetch PO Report'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _confirmAndProceed,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text('Confirm & Proceed to Next Stage'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}