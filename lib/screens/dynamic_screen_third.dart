import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../main.dart';

class LambdaNode {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  LambdaNode({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

final List<LambdaNode> availableLambdas = [
  LambdaNode(
    id: 'lambda1',
    name: 'Validation & Auth',
    description: 'Validates payload schema & verifies JWT signature',
    icon: Icons.verified_user_rounded,
    color: const Color(0xFF6366F1),
  ),
  LambdaNode(
    id: 'lambda2',
    name: 'Order Parser',
    description: 'Parses incoming dynamic payload & converts formats',
    icon: Icons.transform_rounded,
    color: const Color(0xFF0EA5E9),
  ),
  LambdaNode(
    id: 'lambda3',
    name: 'Receipt Generator',
    description: 'Generates PDF receipt & stores in AWS S3',
    icon: Icons.receipt_long_rounded,
    color: const Color(0xFF10B981),
  ),
  LambdaNode(
    id: 'lambda4',
    name: 'ERP / Database Sync',
    description: 'Persists records to DynamoDB / Aurora Cluster',
    icon: Icons.storage_rounded,
    color: const Color(0xFFF59E0B),
  ),
];

class PipelineFlow {
  final String id;
  final String flowName;
  final List<LambdaNode> steps;

  PipelineFlow({
    required this.id,
    required this.flowName,
    required this.steps,
  });
}

// --- Dynamic Flow Screen ---
class DynamicLambdaFlowThirdScreen extends StatefulWidget {
  const DynamicLambdaFlowThirdScreen({super.key});

  @override
  State<DynamicLambdaFlowThirdScreen> createState() => _DynamicLambdaFlowThirdScreenState();
}

class _DynamicLambdaFlowThirdScreenState extends State<DynamicLambdaFlowThirdScreen> {
  List<PipelineFlow> userFlows = [
    PipelineFlow(
      id: 'f1',
      flowName: 'PO Flow (Purchase Order)',
      steps: [availableLambdas[0], availableLambdas[1], availableLambdas[3]],
    ),
    PipelineFlow(
      id: 'f2',
      flowName: 'Receipt Flow',
      steps: [availableLambdas[1], availableLambdas[2]],
    ),
  ];

  void _addNewFlow(PipelineFlow newFlow) {
    setState(() {
      userFlows.add(newFlow);
    });
  }

  void _deleteFlow(String id) {
    setState(() {
      userFlows.removeWhere((flow) => flow.id == id);
    });
  }

  void _openCreateFlowSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateFlowBottomSheet(onSave: _addNewFlow),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = themeNotifier.value == ThemeMode.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ERP Studio',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              'Flow Generation Screen',
              style: TextStyle(fontSize: 11, color: slateGray),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.amberAccent : const Color(0xFF6366F1),
            ),
            onPressed: () {
              themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
            },
          )
        ],
      ),
      body: userFlows.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.alt_route_rounded, size: 64, color: slateGray.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text(
              'No Flows Configured',
              style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Create your first dynamic Lambda execution pipeline',
              style: TextStyle(color: slateGray, fontSize: 12),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: userFlows.length,
        itemBuilder: (context, index) {
          final flow = userFlows[index];
          return FlowCanvasCard(
            flow: flow,
            onDelete: () => _deleteFlow(flow.id),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateFlowSheet,
        backgroundColor: theme.colorScheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'New Pipeline Flow',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}

// --- Flow Canvas Card Component ---
class FlowCanvasCard extends StatelessWidget {
  final PipelineFlow flow;
  final VoidCallback onDelete;

  const FlowCanvasCard({super.key, required this.flow, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.alt_route_rounded, color: theme.colorScheme.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      flow.flowName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded, color: roseAccent, size: 20),
                  onPressed: onDelete,
                )
              ],
            ),
          ),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),

          // Horizontal Execution Canvas
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: List.generate(flow.steps.length, (index) {
                final node = flow.steps[index];
                final isLast = index == flow.steps.length - 1;

                return Row(
                  children: [
                    // Node UI
                    Container(
                      width: 160,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.canvasColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: node.color.withOpacity(0.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: node.color.withOpacity(0.2),
                                child: Icon(node.icon, color: node.color, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Step ${index + 1}',
                                  style: TextStyle(color: node.color, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            node.name,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            node.description,
                            style: const TextStyle(color: slateGray, fontSize: 10),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Connector Arrow
                    if (!isLast)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            Container(width: 12, height: 2, color: theme.colorScheme.primary),
                            Icon(Icons.arrow_forward_ios_rounded, color: theme.colorScheme.primary, size: 12),
                          ],
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Create Flow Bottom Sheet Component ---
class CreateFlowBottomSheet extends StatefulWidget {
  final Function(PipelineFlow) onSave;

  const CreateFlowBottomSheet({super.key, required this.onSave});

  @override
  State<CreateFlowBottomSheet> createState() => _CreateFlowBottomSheetState();
}

class _CreateFlowBottomSheetState extends State<CreateFlowBottomSheet> {
  final TextEditingController _flowNameController = TextEditingController();
  final List<LambdaNode> _selectedSequence = [];

  void _addNodeToSequence(LambdaNode node) {
    setState(() {
      _selectedSequence.add(node);
    });
  }

  void _saveFlow() {
    if (_flowNameController.text.trim().isEmpty || _selectedSequence.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a flow name and add at least one Lambda step')),
      );
      return;
    }

    final newFlow = PipelineFlow(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      flowName: _flowNameController.text.trim(),
      steps: List.from(_selectedSequence),
    );

    widget.onSave(newFlow);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: theme.dividerColor.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Design Pipeline Flow',
            style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Flow Name Input
          TextField(
            controller: _flowNameController,
            style: TextStyle(color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Flow Name (e.g. PO Flow, Receipt Sync)',
              labelStyle: const TextStyle(color: slateGray),
              filled: true,
              fillColor: theme.canvasColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),

          // Execution Sequence Preview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Execution Sequence', style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14)),
              Text('${_selectedSequence.length} Steps Added', style: const TextStyle(color: slateGray, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),

          Container(
            height: 90,
            decoration: BoxDecoration(
              color: theme.canvasColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
            ),
            child: _selectedSequence.isEmpty
                ? const Center(child: Text('Tap Lambdas below to append execution sequence', style: TextStyle(color: slateGray, fontSize: 12)))
                : ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedSequence.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (oldIndex < newIndex) newIndex -= 1;
                  final item = _selectedSequence.removeAt(oldIndex);
                  _selectedSequence.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final node = _selectedSequence[index];
                return Container(
                  key: ValueKey('${node.id}_$index'),
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: node.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: node.color),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${index + 1}. ', style: TextStyle(color: node.color, fontWeight: FontWeight.bold)),
                      Icon(node.icon, color: theme.colorScheme.onSurface, size: 16),
                      const SizedBox(width: 6),
                      Text(node.name, style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 12)),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => setState(() => _selectedSequence.removeAt(index)),
                        child: Icon(Icons.close_rounded, color: theme.colorScheme.onSurface.withOpacity(0.6), size: 16),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          Text('Available AWS Lambdas', style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              itemCount: availableLambdas.length,
              itemBuilder: (context, index) {
                final lambda = availableLambdas[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: theme.canvasColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: lambda.color.withOpacity(0.2),
                      child: Icon(lambda.icon, color: lambda.color, size: 20),
                    ),
                    title: Text(lambda.name, style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: Text(lambda.description, style: const TextStyle(color: slateGray, fontSize: 11)),
                    trailing: IconButton(
                      icon: Icon(Icons.add_circle_outline_rounded, color: theme.colorScheme.primary),
                      onPressed: () => _addNodeToSequence(lambda),
                    ),
                  ),
                );
              },
            ),
          ),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _saveFlow,
              child: const Text('Save & Deploy Pipeline Flow', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15)),
            ),
          )
        ],
      ),
    );
  }
}