import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/colors.dart';

// Model representing an AWS Lambda Function
import 'package:flutter/material.dart';

class LambdaNode {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final String executionArn;

  LambdaNode({
    required this.id,
    required this.name,
    required this.description,
    this.icon = Icons.bolt_rounded,
    this.color = const Color(0xFF6366F1),
    required this.executionArn,
  });

  // Factory constructor to build a LambdaNode dynamically per step
  factory LambdaNode.fromWorkerName({
    required String workerName,
    required int index,
    required String executionArn,
  }) {
    final colors = [
      const Color(0xFF6366F1),
      const Color(0xFF0EA5E9),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
    ];

    final icons = [
      Icons.verified_user_rounded,
      Icons.transform_rounded,
      Icons.receipt_long_rounded,
      Icons.storage_rounded,
      Icons.memory_rounded,
    ];

    return LambdaNode(
      id: workerName,
      name: workerName.replaceAll('_', ' ').toUpperCase(),
      description: 'AWS Lambda execution worker ($workerName)',
      icon: icons[index % icons.length],
      color: colors[index % colors.length],
      executionArn: executionArn,
    );
  }
}

// Model representing a User-Created Pipeline Flow
class PipelineFlow {
  final String id;
  final String flowName;
  final String stateMachineArn;
  final String execution_arn;
  final String? message;
  final List<LambdaNode> steps;

  PipelineFlow({
    required this.id,
    required this.flowName,
    required this.stateMachineArn,
    required this.execution_arn,
    this.message,
    required this.steps,
  });

  // Factory parser to convert API workflow JSON into PipelineFlow
  factory PipelineFlow.fromJson(Map<String, dynamic> json) {
    final String executionArn = json['execution_arn'] ?? '';
    final List<dynamic> rawWorkers = json['workflow'] ?? [];
    final Map<String, dynamic>? dataMap = json['data'];
    final String poNumber = dataMap?['po_number'] ?? '';
    final String rawFlowName = (json['workflow_name'] ?? 'WORKFLOW').toString().toUpperCase();

    // Map string worker array into LambdaNode objects
    List<LambdaNode> parsedSteps = [];
    for (int i = 0; i < rawWorkers.length; i++) {
      parsedSteps.add(
        LambdaNode.fromWorkerName(
          workerName: rawWorkers[i].toString(),
          index: i,
          executionArn: executionArn,
        ),
      );
    }

    return PipelineFlow(
      id: json['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      flowName: poNumber.isNotEmpty ? '$rawFlowName ($poNumber)' : rawFlowName,
      stateMachineArn: json['state_machine_arn'] ?? '',
      execution_arn: json['execution_arn'],
      message: json['message'],
      steps: parsedSteps,
    );
  }
}

// Master Response Model to parse the root JSON response
class WorkflowApiResponse {
  final int statusCode;
  final String message;
  final int count;
  final List<PipelineFlow> workflows;

  WorkflowApiResponse({
    required this.statusCode,
    required this.message,
    required this.count,
    required this.workflows,
  });

  factory WorkflowApiResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawWorkflows = json['workflows'] ?? [];
    return WorkflowApiResponse(
      statusCode: json['statusCode'] ?? 200,
      message: json['message'] ?? '',
      count: json['count'] ?? 0,
      workflows: rawWorkflows.map((item) => PipelineFlow.fromJson(item)).toList(),
    );
  }
}

// Pre-defined available Lambda Functions



class DynamicLambdaFlowScreen extends StatefulWidget {
  const DynamicLambdaFlowScreen({super.key});

  @override
  State<DynamicLambdaFlowScreen> createState() => _DynamicLambdaFlowScreenState();
}

class _DynamicLambdaFlowScreenState extends State<DynamicLambdaFlowScreen> {
  // Pre-loaded User Flows
  List<PipelineFlow> userFlows = [

  ];
  // Pre-defined available Lambda workers list
  final List<LambdaNode> availableLambdas = [
 
  ];
  bool isLoading = true;
  String? errorMessage;
  final String apiUrl = 'https://9eebqcd6zl.execute-api.ap-south-1.amazonaws.com/getWorkFlow?execution_arn=arn:aws:states:ap-south-1:569732152683:execution:MyStateMachine1:f39d6aea-4247-49fe-945b-f5e55d9e9862';

  @override
  void initState() {
    super.initState();
    fetchFlowsFromBackend();
  }

  Future<void> fetchFlowsFromBackend() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> parsedJson = jsonDecode(response.body);

        // Parse full payload directly using the WorkflowApiResponse factory
        final apiResponse = WorkflowApiResponse.fromJson(parsedJson);

        setState(() {
          userFlows = apiResponse.workflows;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to connect: $e';
        isLoading = false;
      });
    }
  }

  LambdaNode getLambdaByName(String name, String executionArn, int index) {
    return availableLambdas.firstWhere(
          (lambda) =>
      lambda.name.toLowerCase() == name.toLowerCase() ||
          lambda.id.toLowerCase() == name.toLowerCase(),
      orElse: () => LambdaNode.fromWorkerName(
        workerName: name,
        index: index,
        executionArn: executionArn,
      ),
    );
  }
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
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark modern canvas background
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ERP Studio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            Text('Flow Generation Screen', style: TextStyle(fontSize: 11, color: slateGray)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on_rounded, color: Colors.amberAccent),
            onPressed: () {
              fetchFlowsFromBackend();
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
            const Text('No Flows Configured', style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 4),
            const Text('Create your first dynamic Lambda execution pipeline', style: TextStyle(color: slateGray, fontSize: 12)),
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
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Pipeline Flow', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}


class FlowCanvasCard extends StatefulWidget {
  final PipelineFlow flow;
  final VoidCallback onDelete;

  const FlowCanvasCard({
    super.key,
    required this.flow,
    required this.onDelete,
  });

  @override
  State<FlowCanvasCard> createState() => _FlowCanvasCardState();
}

class _FlowCanvasCardState extends State<FlowCanvasCard> {
  int? _activeStepIndex;
  bool _isExecuting = false;
  String? _executionMessage;

  // Handles step-by-step sequential highlighting simulation
  void _startStepHighlightSequence(String message) async {
    setState(() {
      _isExecuting = true;
      _executionMessage = null;
      _activeStepIndex = 0;
    });

    for (int i = 0; i < widget.flow.steps.length; i++) {
      setState(() {
        _activeStepIndex = i;
      });
      // Simulate step execution delay
      await Future.delayed(const Duration(milliseconds: 1200));
    }

    if (mounted) {
      setState(() {
        _activeStepIndex = null;
        _isExecuting = false;
        _executionMessage = 'Message Sent: "$message" • Executed ${widget.flow.steps.length} Lambdas successfully';
      });
    }
  }


  void _showAddMessageDialog(BuildContext context, ThemeData theme,String arn) {
    final TextEditingController msgController = TextEditingController(text: 'PO1001');
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.mark_email_read_rounded, color: theme.colorScheme.primary, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Trigger Flow Execution',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter the message payload or Order ID to pass through this AWS pipeline:',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: msgController,
                    enabled: !isLoading,
                    style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      labelText: 'Payload / Message ID',
                      labelStyle: const TextStyle(color: slateGray, fontSize: 12),
                      filled: true,
                      fillColor: theme.canvasColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel', style: TextStyle(color: slateGray)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                    final text = msgController.text.trim();
                    if (text.isEmpty) return;

                    setDialogState(() => isLoading = true);
                    print(arn);
                    try {
                      final response = await http.post(
                        Uri.parse(
                          'https://gv4pkr6gie.execute-api.ap-south-1.amazonaws.com/workerFlowMessage',
                        ),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({
                          'message': text,
                          "execution_arn":arn
                          // Add flow or worker details here if needed by your endpoint:
                          // 'flow': 'PO Flow',
                        }),
                      );
                      print(response.request);

                      if (response.statusCode == 200 || response.statusCode == 201) {
                        final responseData = jsonDecode(response.body);

                        // Extract response message safely across both JSON payload structures
                        final String resMessage = responseData['message'] ?? 'Workflow completed';

                        if (context.mounted) {
                          Navigator.pop(dialogContext);

                          // Show success banner
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Success: $resMessage'),
                              backgroundColor: Colors.green,
                            ),
                          );

                          // Start UI execution sequence
                          _startStepHighlightSequence(text);
                        }
                      } else {
                        throw Exception('Server returned status code ${response.statusCode}');
                      }
                    } catch (e) {
                      if (context.mounted) {
                        setDialogState(() => isLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Execution failed: ${e.toString()}'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    }
                  },
                  child: isLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Run Flow',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isExecuting ? theme.colorScheme.primary.withOpacity(0.5) : theme.dividerColor.withOpacity(0.1),
          width: _isExecuting ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: _isExecuting ? theme.colorScheme.primary.withOpacity(0.12) : Colors.black.withOpacity(0.08),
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
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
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
                      widget.flow.flowName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Trigger Message Execution Button
                    IconButton(
                      tooltip: 'Send Message / Execute Flow',
                      icon: Icon(
                        Icons.message_rounded,
                        color: _isExecuting ? theme.colorScheme.primary : slateGray,
                        size: 20,
                      ),
                      onPressed: _isExecuting ? null : () => _showAddMessageDialog(context, theme,widget.flow.execution_arn),
                    ),
                    IconButton(
                      tooltip: 'Delete Pipeline',
                      icon: const Icon(Icons.delete_outline_rounded, color: roseAccent, size: 20),
                      onPressed: _isExecuting ? null : widget.onDelete,
                    ),
                  ],
                )
              ],
            ),
          ),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),

          // Execution Message Output Banner (Shown after execution completes)
          if (_executionMessage != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: greenAccent.withOpacity(0.12),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: greenAccent, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _executionMessage!,
                      style: const TextStyle(color: greenAccent, fontWeight: FontWeight.w600, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

          // Horizontal Execution Canvas
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: List.generate(widget.flow.steps.length, (index) {
                final node = widget.flow.steps[index];
                final isLast = index == widget.flow.steps.length - 1;
                final isCurrentActive = _activeStepIndex == index;

                return Row(
                  children: [
                    // Node UI
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 160,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCurrentActive ? node.color.withOpacity(0.15) : theme.canvasColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCurrentActive ? node.color : node.color.withOpacity(0.4),
                          width: isCurrentActive ? 2.0 : 1.0,
                        ),
                        boxShadow: isCurrentActive
                            ? [
                          BoxShadow(
                            color: node.color.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          )
                        ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: node.color.withOpacity(0.2),
                                child: isCurrentActive
                                    ? SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: node.color,
                                  ),
                                )
                                    : Icon(node.icon, color: node.color, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Step ${index + 1}',
                                  style: TextStyle(
                                    color: node.color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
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
                            Container(
                              width: 12,
                              height: 2,
                              color: (_activeStepIndex != null && index < _activeStepIndex!)
                                  ? theme.colorScheme.primary
                                  : theme.dividerColor.withOpacity(0.3),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: (_activeStepIndex != null && index < _activeStepIndex!)
                                  ? theme.colorScheme.primary
                                  : theme.dividerColor.withOpacity(0.3),
                              size: 12,
                            ),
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





class CreateFlowBottomSheet extends StatefulWidget {
  final Function(PipelineFlow) onSave;

  const CreateFlowBottomSheet({super.key, required this.onSave});

  @override
  State<CreateFlowBottomSheet> createState() => _CreateFlowBottomSheetState();
}

class _CreateFlowBottomSheetState extends State<CreateFlowBottomSheet> {
  final TextEditingController _flowNameController = TextEditingController();
  final List<LambdaNode> _selectedSequence = [];
  // API State Variables
  List<LambdaNode> _availableLambdas = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isPolling = false;
  String? _errorMessage;

  // Execution Results State
  Map<String, dynamic>? _executionResult;

  @override
  void initState() {
    super.initState();
    _fetchLambdaDetails();
  }

  @override
  void dispose() {
    _flowNameController.dispose();
    super.dispose();
  }

  // --- API Integration Method ---
  Future<void> _fetchLambdaDetails() async {
    const String apiUrl = 'https://h7ltpkz7md.execute-api.ap-south-1.amazonaws.com/fetch_lambda_details';

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> workers = data['data'] ?? [];
        print(workers);

        setState(() {
          _availableLambdas = workers.asMap().entries.map((entry) {
            final int index = entry.key;
            final String workerName = entry.value.toString();

            return LambdaNode.fromWorkerName(
              workerName: workerName,
              index: index,
              executionArn: '', // Empty default as execution ARN comes from pipeline flows
            );
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load lambdas (Status: ${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error: Unable to reach AWS API ($e)';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveAndDeployFlow() async {
    if (_flowNameController.text.trim().isEmpty || _selectedSequence.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a flow name and add at least one Lambda step')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    const String postUrl = 'https://d7np1d9cka.execute-api.ap-south-1.amazonaws.com/saveWorkflow';
    final List<String> workflowSteps = _selectedSequence.map((node) => node.id).toList();

    final Map<String, dynamic> payload = {
      "workflow": workflowSteps,
      "workflow_name": _flowNameController.text.trim(),
      "data": {
        "order_id": "PO1001",
      }
    };

    try {
      final response = await http.post(
        Uri.parse(postUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );
      print(payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final resData = json.decode(response.body);
        final String? executionArn = resData['executionArn'] ?? resData['execution_arn'] ?? resData['arn'];

        if (executionArn != null && executionArn.isNotEmpty) {
          setState(() {
            _isSaving = false;
            _isPolling = true;
          });
          // Start polling loop to give AWS Step Functions time to initialize
          await _pollWorkflowStatusWithRetry(executionArn, maxRetries: 5);
        } else {
          _finishDeploymentWithoutResult();
        }
      } else {
        _showSnackBar('Failed to deploy workflow. Status: ${response.statusCode}');
        setState(() => _isSaving = false);
      }
    } catch (e) {
      _showSnackBar('Network error: Unable to post workflow');
      setState(() => _isSaving = false);
    }
  }

  Future<void> _pollWorkflowStatusWithRetry(String executionArn, {int maxRetries = 6}) async {
    final Uri getUri = Uri.parse('https://9eebqcd6zl.execute-api.ap-south-1.amazonaws.com/getWorkFlow')
        .replace(queryParameters: {'executionArn': executionArn});

    int attempt = 0;
    bool isCompleted = false;

    while (attempt < maxRetries && !isCompleted && mounted) {
      attempt++;

      // Delay 2 seconds between checks to give AWS Lambda/Step Functions time to execute
      await Future.delayed(const Duration(seconds: 2));

      try {
        final response = await http.get(getUri);
        debugPrint("Polling Attempt $attempt Response: ${response.body}");

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = json.decode(response.body);

          final String returnedArn = data['execution_arn'] ?? data['executionArn'] ?? executionArn;
          final String? executionMessage = data['message'];

          // Ensure both ARN and backend completion message exist before finishing
          if (returnedArn.isNotEmpty && executionMessage != null && executionMessage.isNotEmpty) {
            isCompleted = true;

            setState(() {
              _executionResult = data;
              _isPolling = false;
            });

            final String rawName = _flowNameController.text.trim();
            final String poNumber = data['data']?['po_number'] ?? '';
            final String formattedFlowName = rawName.isEmpty
                ? (poNumber.isNotEmpty ? 'PURCHASE_ORDER ($poNumber)' : 'NEW_WORKFLOW')
                : (poNumber.isNotEmpty ? '${rawName.toUpperCase()} ($poNumber)' : rawName.toUpperCase());

            final newFlow = PipelineFlow(
              id: data['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
              flowName: formattedFlowName,
              stateMachineArn: data['state_machine_arn'] ?? '',
              message: executionMessage, // Displays "work is completed"
              execution_arn: returnedArn,
              steps: List<LambdaNode>.from(_selectedSequence),
            );

            widget.onSave(newFlow);

            // Show real-time message SnackBar before closing sheet
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Workflow Status: $executionMessage'),
                backgroundColor: const Color(0xFF10B981),
              ),
            );

            if (mounted) Navigator.pop(context);
            return;
          }
        }
      } catch (e) {
        debugPrint("Polling error on attempt $attempt: $e");
      }
    }

    // Fallback if execution took longer than maxRetries
    if (mounted) {
      setState(() => _isPolling = false);
      _finishDeploymentWithoutResult();
    }
  }
  void _finishDeploymentWithoutResult() {
    final rawName = _flowNameController.text.trim();
    final newFlow = PipelineFlow(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      flowName: rawName.isEmpty ? 'NEW_WORKFLOW' : rawName.toUpperCase(),
      stateMachineArn: '',
      message: 'Workflow deployed successfully',
      steps: List<LambdaNode>.from(_selectedSequence), execution_arn: '',
    );

    widget.onSave(newFlow);
    _showSnackBar('Workflow deployed successfully!');
    if (mounted) Navigator.pop(context);
  }

  void _showSnackBar(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  void _addNodeToSequence(LambdaNode node) {
    setState(() {
      _selectedSequence.add(node);
    });
  }



  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Indicator Bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Design Pipeline Flow', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // Flow Name Field
          TextField(
            controller: _flowNameController,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              labelText: 'Flow Name (e.g. PO Flow, Receipt Sync)',
              labelStyle: const TextStyle(color: slateGray, fontSize: 13),
              filled: true,
              fillColor: const Color(0xFF0F172A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),

          // Execution Sequence Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Execution Sequence', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              Text('${_selectedSequence.length} Steps Added', style: const TextStyle(color: slateGray, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),

          // Execution Sequence Preview Area
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: _selectedSequence.isEmpty
                ? const Center(child: Text('Tap Lambdas below to append execution sequence', style: TextStyle(color: slateGray, fontSize: 11)))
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
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: node.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: node.color),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${index + 1}. ', style: TextStyle(color: node.color, fontWeight: FontWeight.bold, fontSize: 11)),
                      Icon(node.icon, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(node.name, style: const TextStyle(color: Colors.white, fontSize: 11)),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => setState(() => _selectedSequence.removeAt(index)),
                        child: const Icon(Icons.close_rounded, color: Colors.white60, size: 14),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Available Lambdas Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Available AWS Lambdas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              if (!_isLoading && _errorMessage == null)
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.refresh_rounded, color: slateGray, size: 16),
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _fetchLambdaDetails();
                  },
                ),
            ],
          ),
          const SizedBox(height: 6),

          // Dynamic Body (Loading, Error, or API Data List)
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)),
            )
                : _errorMessage != null
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off_rounded, color: redAccent, size: 32),
                  const SizedBox(height: 8),
                  Text(_errorMessage!, style: const TextStyle(color: slateGray, fontSize: 12)),
                  TextButton(
                    onPressed: () {
                      setState(() => _isLoading = true);
                      _fetchLambdaDetails();
                    },
                    child: const Text('Retry', style: TextStyle(color: Color(0xFF6366F1))),
                  )
                ],
              ),
            )
                : ListView.builder(
              itemCount: _availableLambdas.length,
              itemBuilder: (context, index) {
                final lambda = _availableLambdas[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.04)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: lambda.color.withOpacity(0.2),
                        child: Icon(lambda.icon, color: lambda.color, size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lambda.name,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              lambda.description,
                              style: const TextStyle(color: slateGray, fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(4),
                        icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF6366F1), size: 20),
                        onPressed: () => _addNodeToSequence(lambda),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Save Button
          Center(
            child: ElevatedButton(
              onPressed: (_isSaving || _isPolling) ? null : _saveAndDeployFlow,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                disabledBackgroundColor: const Color(0xFF6366F1).withOpacity(0.5),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: (_isSaving || _isPolling)
                  ? Row(
              //  mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: .center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _isSaving ? 'Deploying...' : 'Executing Workers...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              )
                  : const Text(
                'Save & Deploy Flow',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
// Bottom Sheet UI to dynamically create dynamic execution pipelines

// class CreateFlowBottomSheet extends StatefulWidget {
//   final Function(PipelineFlow) onSave;
//
//   const CreateFlowBottomSheet({super.key, required this.onSave});
//
//   @override
//   State<CreateFlowBottomSheet> createState() => _CreateFlowBottomSheetState();
// }
//
// class _CreateFlowBottomSheetState extends State<CreateFlowBottomSheet> {
//   final TextEditingController _flowNameController = TextEditingController();
//   final List<LambdaNode> _selectedSequence = [];
//
//   void _addNodeToSequence(LambdaNode node) {
//     setState(() {
//       _selectedSequence.add(node);
//     });
//   }
//
//   void _saveFlow() {
//     if (_flowNameController.text.trim().isEmpty || _selectedSequence.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter a flow name and add at least one Lambda step')),
//       );
//       return;
//     }
//
//     final newFlow = PipelineFlow(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       flowName: _flowNameController.text.trim(),
//       steps: List.from(_selectedSequence),
//     );
//
//     widget.onSave(newFlow);
//     Navigator.pop(context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.85,
//       padding: EdgeInsets.only(
//         top: 20,
//         left: 20,
//         right: 20,
//         bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//       ),
//       decoration: const BoxDecoration(
//         color: Color(0xFF1E293B),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Center(
//             child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10))),
//           ),
//           const SizedBox(height: 16),
//           const Text('Design Pipeline Flow', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 16),
//
//           // Flow Name Field
//           TextField(
//             controller: _flowNameController,
//             style: const TextStyle(color: Colors.white),
//             decoration: InputDecoration(
//               labelText: 'Flow Name (e.g. PO Flow, Receipt Sync)',
//               labelStyle: const TextStyle(color: slateGray),
//               filled: true,
//               fillColor: const Color(0xFF0F172A),
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//             ),
//           ),
//           const SizedBox(height: 20),
//
//           // Configured Flow Sequence Preview with Drag-to-Reorder
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text('Execution Sequence', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
//               Text('${_selectedSequence.length} Steps Added', style: const TextStyle(color: slateGray, fontSize: 12)),
//             ],
//           ),
//           const SizedBox(height: 10),
//
//           Container(
//             height: 90,
//             decoration: BoxDecoration(
//               color: const Color(0xFF0F172A),
//               borderRadius: BorderRadius.circular(14),
//               border: Border.all(color: Colors.white10),
//             ),
//             child: _selectedSequence.isEmpty
//                 ? const Center(child: Text('Tap Lambdas below to append execution sequence', style: TextStyle(color: slateGray, fontSize: 12)))
//                 : ReorderableListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: _selectedSequence.length,
//               onReorder: (oldIndex, newIndex) {
//                 setState(() {
//                   if (oldIndex < newIndex) newIndex -= 1;
//                   final item = _selectedSequence.removeAt(oldIndex);
//                   _selectedSequence.insert(newIndex, item);
//                 });
//               },
//               itemBuilder: (context, index) {
//                 final node = _selectedSequence[index];
//                 return Container(
//                   key: ValueKey('${node.id}_$index'),
//                   margin: const EdgeInsets.all(8),
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: node.color.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: node.color),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('${index + 1}. ', style: TextStyle(color: node.color, fontWeight: FontWeight.bold)),
//                       Icon(node.icon, color: Colors.white, size: 16),
//                       const SizedBox(width: 6),
//                       Text(node.name, style: const TextStyle(color: Colors.white, fontSize: 12)),
//                       const SizedBox(width: 4),
//                       InkWell(
//                         onTap: () => setState(() => _selectedSequence.removeAt(index)),
//                         child: const Icon(Icons.close_rounded, color: Colors.white60, size: 16),
//                       )
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
//           const SizedBox(height: 20),
//
//           // Available Lambdas Selection List
//           const Text('Available AWS Lambdas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
//           const SizedBox(height: 10),
//
//           Expanded(
//             child: ListView.builder(
//               itemCount: availableLambdas.length,
//               itemBuilder: (context, index) {
//                 final lambda = availableLambdas[index];
//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF0F172A),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundColor: lambda.color.withOpacity(0.2),
//                       child: Icon(lambda.icon, color: lambda.color, size: 20),
//                     ),
//                     title: Text(lambda.name, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
//                     subtitle: Text(lambda.description, style: const TextStyle(color: slateGray, fontSize: 11)),
//                     trailing: IconButton(
//                       icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF6366F1)),
//                       onPressed: () => _addNodeToSequence(lambda),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//
//           // Save Button
//           SizedBox(
//             width: double.infinity,
//             height: 50,
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF6366F1),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//               ),
//               onPressed: _saveFlow,
//               child: const Text('Save & Deploy Pipeline Flow', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15)),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

// Color fallback expansion
extension ColorExtension on Colors {
  static const slateGray = Color(0xFF94A3B8);
}