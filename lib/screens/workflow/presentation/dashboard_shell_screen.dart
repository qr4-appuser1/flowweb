import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/app_controller.dart';
import '../model/workflow_model.dart';
import 'module_workspace_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
class DashboardShell extends GetView<AppController> {
  const DashboardShell({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    final drawerContent = Container(
      width: 275,
      color: const Color(0xFF0F172A),
      child: Column(
        children: [
          Obx(() {
            final session = controller.session.value;
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white10)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.amber.shade600,
                    child: Text(
                      (session?.companyName ?? 'C')[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session?.companyName ?? 'ABC Tea Industries1',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                        Text(
                          session?.companyId ?? 'COMPANY-001',
                          style: TextStyle(
                              color: Colors.amber.shade400, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          Expanded(
            child: Obx(
                  () => ListView(
                padding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text('SECTION 1 • CONFIGURATION',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1)),
                  ),
                  _navTile(
                    context: context,
                    id: 'profile',
                    title: 'Company Profile & Fields',
                    icon: Icons.tune_rounded,
                    isSelected: controller.selectedRouteId.value == 'profile',
                  ),
                  const SizedBox(height: 18),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text('SECTION 2 • ACTUAL WORKFLOW',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1)),
                  ),
                  ...controller.modules.map(
                        (mod) => _navTile(
                      context: context,
                      id: mod.id,
                      title: mod.name,
                      icon: Icons.table_chart_outlined,
                      badge: '${mod.uploadedSheets.length} files',
                      isSelected: controller.selectedRouteId.value == mod.id,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: controller.logout,
              icon: const Icon(Icons.logout, size: 18, color: Colors.redAccent),
              label: const Text('Sign Out',
                  style: TextStyle(color: Colors.redAccent)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white12),
                minimumSize: const Size.fromHeight(44),
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: isWide
          ? null
          : AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Obx(() {
          final route = controller.selectedRouteId.value;
          final mod = controller.getModuleById(route);
          return Text(
            route == 'profile'
                ? 'Company Profile & Setup'
                : (mod?.name ?? 'Workflow'),
            style: const TextStyle(color: Colors.white, fontSize: 17),
          );
        }),
      ),
      drawer: isWide ? null : Drawer(child: drawerContent),
      body: Row(
        children: [
          if (isWide) drawerContent,
          Expanded(
            child: Obx(() {
              final route = controller.selectedRouteId.value;
              if (route == 'profile') {
                return const CompanyProfileScreen();
              }
              final mod = controller.getModuleById(route);
              if (mod == null) return const CompanyProfileScreen();
              return ModuleWorkspaceScreen(moduleId: mod.id);
            }),
          ),
        ],
      ),
    );
  }

  Widget _navTile({
    required BuildContext context,
    required String id,
    required String title,
    required IconData icon,
    required bool isSelected,
    String? badge,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.amber.shade600 : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon,
            size: 20, color: isSelected ? Colors.black : Colors.white70),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13.5,
          ),
        ),
        trailing: badge != null
            ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black12 : Colors.white10,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? Colors.black87 : Colors.white60,
              fontWeight: FontWeight.w600,
            ),
          ),
        )
            : null,
        onTap: () {
          controller.selectRoute(id);
          if (MediaQuery.of(context).size.width < 900) {
            Get.back();
          }
        },
      ),
    );
  }
}





class CompanyProfileScreen extends GetView<AppController> {
  const CompanyProfileScreen({super.key});

  void _showAddWorkflowDialog() {
    final ctrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('Create New Workflow Module'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Workflow Name',
            hintText: 'e.g., Purchase Order, Delivery Challan, Invoice',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                controller.addWorkflowModule(ctrl.text.trim());
                Get.back();
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }


  Future<void> _pickSchemaExcel(WorkflowModule module) async {
    try {
      // Pick Excel file
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      // User cancelled
      if (picked == null) return;

      // Read file bytes
      final fileBytes = await picked.readAsBytes();

      if (fileBytes.isEmpty) {
        Get.snackbar(
          'Error',
          'Selected Excel file is empty or unreadable.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Upload schema and sync custom fields
      await controller.uploadItemSchemaExcel(
        moduleId: module.id,
        fileName: picked.name,
        fileBytes: fileBytes,
      );

      Get.snackbar(
        'Success',
        'Excel schema uploaded & custom fields synced.',
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      debugPrint('Schema Excel upload error: $e');

      Get.snackbar(
        'Upload Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }


  void _showAddManualItemFieldDialog(WorkflowModule activeMod) {
    final existingFieldNames = activeMod.itemFields.map((e) => e.key).toList();
    final fieldNameCtrl = TextEditingController();

    final targetFieldsCtrl = TextEditingController(
      text: existingFieldNames.length >= 2
          ? '${existingFieldNames[0]}, ${existingFieldNames[1]}'
          : (existingFieldNames.isNotEmpty ? existingFieldNames.first : ''),
    );
    final conditionFieldCtrl = TextEditingController(
      text: existingFieldNames.contains('LOT NO')
          ? 'LOT NO'
          : (existingFieldNames.isNotEmpty ? existingFieldNames.first : ''),
    );
    final conditionValuesCtrl = TextEditingController(text: 'SC0019');
    final displayOrderCtrl = TextEditingController(
      text: '${activeMod.itemFields.length + 1}',
    );

    final fieldType = 'num'.obs;
    final operation = 'MULTIPLY'.obs;
    final conditionOperator = 'NONE'.obs; // NONE, EQUALS, IN
    final isRequired = false.obs;

    void appendTargetField(String key) {
      final current = targetFieldsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (!current.contains(key)) {
        current.add(key);
        targetFieldsCtrl.text = current.join(', ');
      }
    }

    Get.dialog(
      AlertDialog(
        title: Text('Add Manual Item Field — ${activeMod.name}'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: fieldNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Field Name (field_name)',
                    hintText: 'e.g., TotalWeight, TotalAmount',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Obx(
                            () => DropdownButtonFormField<String>(
                          value: fieldType.value,
                          decoration: const InputDecoration(
                            labelText: 'Data Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'num', child: Text('num')),
                            DropdownMenuItem(value: 'str', child: Text('str')),
                          ],
                          onChanged: (v) {
                            if (v != null) fieldType.value = v;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: displayOrderCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Display Order',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Obx(
                      () => DropdownButtonFormField<String>(
                    value: operation.value,
                    decoration: const InputDecoration(
                      labelText: 'Row Formula Operation (Excel Row Calc)',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'MULTIPLY', child: Text('MULTIPLY')),
                      DropdownMenuItem(value: 'ADD', child: Text('ADD')),
                      DropdownMenuItem(
                          value: 'SUBTRACT', child: Text('SUBTRACT')),
                      DropdownMenuItem(value: 'DIVIDE', child: Text('DIVIDE')),
                    ],
                    onChanged: (v) {
                      if (v != null) operation.value = v;
                    },
                  ),
                ),
                if (existingFieldNames.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Select Target Fields:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: activeMod.itemFields.map((f) {
                      return ActionChip(
                        avatar: const Icon(Icons.add_box_outlined, size: 16),
                        label: Text('${f.label} (${f.fieldType})'),
                        onPressed: () => appendTargetField(f.key),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: targetFieldsCtrl,
                  decoration: InputDecoration(
                    labelText: 'Target Fields (comma-separated)',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Clear Target Fields',
                      onPressed: () => targetFieldsCtrl.clear(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                      () => DropdownButtonFormField<String>(
                    value: conditionOperator.value,
                    decoration: const InputDecoration(
                      labelText: 'Row Condition (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'NONE', child: Text('No Condition (All Rows)')),
                      DropdownMenuItem(
                          value: 'EQUALS',
                          child: Text('EQUALS (Single Value)')),
                      DropdownMenuItem(
                          value: 'IN', child: Text('IN (Multiple Values)')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        conditionOperator.value = v;
                        if (v == 'IN' &&
                            conditionValuesCtrl.text.trim() == 'SC0019') {
                          conditionValuesCtrl.text = 'SC0018, SC0019, SC0149';
                        } else if (v == 'EQUALS' &&
                            conditionValuesCtrl.text.contains(',')) {
                          conditionValuesCtrl.text = 'SC0019';
                        }
                      }
                    },
                  ),
                ),
                Obx(() {
                  if (conditionOperator.value == 'NONE') {
                    return const SizedBox.shrink();
                  }
                  final isIn = conditionOperator.value == 'IN';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      if (existingFieldNames.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: existingFieldNames
                              .contains(conditionFieldCtrl.text.trim())
                              ? conditionFieldCtrl.text.trim()
                              : existingFieldNames.first,
                          decoration: const InputDecoration(
                            labelText: 'Select Condition Field',
                            border: OutlineInputBorder(),
                          ),
                          items: existingFieldNames
                              .map((col) => DropdownMenuItem(
                            value: col,
                            child: Text(col),
                          ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) conditionFieldCtrl.text = v;
                          },
                        )
                      else
                        TextField(
                          controller: conditionFieldCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Condition Field (e.g., LOT NO)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: conditionValuesCtrl,
                        decoration: InputDecoration(
                          labelText: isIn
                              ? 'Condition Values (comma-separated)'
                              : 'Condition Value',
                          helperText: isIn
                              ? 'Example: SC0018, SC0019, SC0149'
                              : 'Example: SC0019',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 8),
                Obx(
                      () => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Required Field'),
                    value: isRequired.value,
                    onChanged: (v) => isRequired.value = v ?? false,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.save, size: 16),
            label: const Text('Save & Sync API'),
            onPressed: () async {
              final name = fieldNameCtrl.text.trim();
              if (name.isEmpty) {
                Get.snackbar(
                  'Validation Error',
                  'Please enter a field name.',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              final targets = targetFieldsCtrl.text
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();

              ItemCondition? cond;
              final condField = conditionFieldCtrl.text.trim();
              final rawCondVals = conditionValuesCtrl.text
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();

              if (conditionOperator.value == 'EQUALS' &&
                  condField.isNotEmpty &&
                  rawCondVals.isNotEmpty) {
                cond = ItemCondition(
                  field: condField,
                  operator: 'EQUALS',
                  value: rawCondVals.first,
                );
              } else if (conditionOperator.value == 'IN' &&
                  condField.isNotEmpty &&
                  rawCondVals.isNotEmpty) {
                cond = ItemCondition(
                  field: condField,
                  operator: 'IN',
                  value: rawCondVals,
                );
              }

              final newField = CustomField(
                id: 'item_fld_${DateTime.now().millisecondsSinceEpoch}',
                label: name,
                key: name,
                fieldType: fieldType.value,
                displayOrder: int.tryParse(displayOrderCtrl.text.trim()) ??
                    (activeMod.itemFields.length + 1),
                required: isRequired.value,
                logic: targets.isNotEmpty
                    ? ItemFieldLogic(
                  operation: operation.value,
                  targetFields: targets,
                  condition: cond,
                )
                    : null,
              );

              Get.back();
              await controller.addManualCustomFieldAndSync(
                activeMod.id,
                newField,
              );
            },
          ),
        ],
      ),
    );
  }  void _showAddFooterFormulaDialog(WorkflowModule module) {
    if (module.itemFields.isEmpty) {
      Get.snackbar(
        'No Item Fields',
        'Fetch custom fields or upload an Excel file first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final footerNameCtrl = TextEditingController(text: 'TotalAmount');
    final formulaCtrl = TextEditingController(
      text: module.itemFields.length >= 2
          ? 'SUM(${module.itemFields[0].key}) + SUM(${module.itemFields[1].key})'
          : 'SUM(${module.itemFields.first.key})',
    );
    final selectedType = 'num'.obs;
    final displayOrderCtrl = TextEditingController(
      text: '${module.footerRules.length + 2}',
    );
    final formulaPreview = formulaCtrl.text.obs;

    void appendToFormula(String snippet) {
      final current = formulaCtrl.text;
      final selection = formulaCtrl.selection;
      if (selection.isValid && selection.start >= 0) {
        final next = current.replaceRange(
          selection.start,
          selection.end,
          snippet,
        );
        formulaCtrl.text = next;
        formulaCtrl.selection = TextSelection.collapsed(
          offset: selection.start + snippet.length,
        );
      } else {
        formulaCtrl.text = current.isEmpty ? snippet : '$current $snippet';
      }
      formulaPreview.value = formulaCtrl.text;
    }

    Get.dialog(
      AlertDialog(
        title: Text('Excel-Style Footer Formula (${module.name})'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: footerNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Footer Field Name (field_name)',
                    hintText: 'e.g., TotalAmount',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Insert Item Fields:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: module.itemFields.map((f) {
                    return ActionChip(
                      avatar: const Icon(Icons.add_box_outlined, size: 16),
                      label: Text('${f.label} (${f.fieldType})'),
                      onPressed: () => appendToFormula('SUM(${f.key})'),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Insert Operations & Operators:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final fn in ['SUM()', 'AVG()', 'MIN()', 'MAX()', 'COUNT()'])
                      ActionChip(
                        label: Text(fn),
                        onPressed: () {
                          final base = fn.replaceAll('()', '');
                          final target = module.itemFields.first.key;
                          appendToFormula('$base($target)');
                        },
                      ),
                    for (final op in ['+', '-', '*', '/', '(', ')'])
                      ActionChip(
                        label: Text(
                          op,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: () => appendToFormula(op),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: formulaCtrl,
                  maxLines: 2,
                  onChanged: (v) => formulaPreview.value = v,
                  decoration: InputDecoration(
                    labelText: 'Formula Expression',
                    hintText: 'e.g., SUM(InvoiceWeight) + SUM(BasePrice)',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Clear Formula',
                      onPressed: () {
                        formulaCtrl.clear();
                        formulaPreview.value = '';
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Obx(
                            () => DropdownButtonFormField<String>(
                          value: selectedType.value,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'num', child: Text('num')),
                            DropdownMenuItem(value: 'str', child: Text('str')),
                          ],
                          onChanged: (v) {
                            if (v != null) selectedType.value = v;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: displayOrderCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Display Order',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Obx(
                      () => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Payload Logic:\n'
                          '{\n'
                          '  "operation": "FORMULA",\n'
                          '  "formula": "${formulaPreview.value.trim()}"\n'
                          '}',
                      style: TextStyle(
                        color: Colors.amber.shade300,
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final fieldName = footerNameCtrl.text.trim();
              final expr = formulaCtrl.text.trim();
              if (fieldName.isEmpty || expr.isEmpty) return;

              final order = int.tryParse(displayOrderCtrl.text.trim()) ??
                  (module.footerRules.length + 2);

              final rule = FooterRule(
                id: 'ftr_${DateTime.now().millisecondsSinceEpoch}',
                footerLabel: fieldName,
                targetFieldKey: module.itemFields.first.key,
                operation: FooterMathOperation.values.firstWhere(
                      (e) => e.name.toUpperCase() == 'FORMULA',
                  orElse: () => FooterMathOperation.sum,
                ),
                customExpression: expr,
                fieldType: selectedType.value,
                displayOrder: order,
                required: true,
              );

              Get.back();
              await controller.addFooterRuleAndSync(module.id, rule);
            },
            child: const Text('Save Footer Formula'),
          ),
        ],
      ),
    );
  }
  // void _showAddFooterFormulaDialog(WorkflowModule module) {
  //   if (module.itemFields.isEmpty) {
  //     Get.snackbar(
  //       'No Item Fields',
  //       'Fetch custom fields or upload an Excel file first.',
  //       snackPosition: SnackPosition.BOTTOM,
  //     );
  //     return;
  //   }
  //
  //   final footerNameCtrl = TextEditingController(text: 'TotalKg');
  //   final selectedFieldKey = module.itemFields.first.key.obs;
  //   final selectedOp = FooterMathOperation.sum.obs;
  //   final selectedType = 'num'.obs;
  //   final displayOrderCtrl =
  //   TextEditingController(text: '${module.footerRules.length + 2}');
  //   final customFormulaCtrl = TextEditingController();
  //
  //   Get.dialog(
  //     AlertDialog(
  //       title: Text('Add Custom Footer Field (${module.name})'),
  //       content: SingleChildScrollView(
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             TextField(
  //               controller: footerNameCtrl,
  //               decoration: const InputDecoration(
  //                 labelText: 'Footer Field Name (field_name)',
  //                 hintText: 'e.g., TotalKg',
  //                 border: OutlineInputBorder(),
  //               ),
  //             ),
  //             const SizedBox(height: 12),
  //             Obx(
  //                   () => DropdownButtonFormField<String>(
  //                 value: selectedFieldKey.value,
  //                 decoration: const InputDecoration(
  //                   labelText: 'Target Item Field',
  //                   border: OutlineInputBorder(),
  //                 ),
  //                 items: module.itemFields
  //                     .map((f) => DropdownMenuItem(
  //                   value: f.key,
  //                   child: Text('${f.label} (${f.fieldType})'),
  //                 ))
  //                     .toList(),
  //                 onChanged: (v) {
  //                   if (v != null) selectedFieldKey.value = v;
  //                 },
  //               ),
  //             ),
  //             const SizedBox(height: 12),
  //             Obx(
  //                   () => DropdownButtonFormField<FooterMathOperation>(
  //                 value: selectedOp.value,
  //                 decoration: const InputDecoration(
  //                   labelText: 'Mathematical Operation',
  //                   border: OutlineInputBorder(),
  //                 ),
  //                 items: FooterMathOperation.values
  //                     .map((op) => DropdownMenuItem(
  //                   value: op,
  //                   child: Text(op.name.toUpperCase()),
  //                 ))
  //                     .toList(),
  //                 onChanged: (v) {
  //                   if (v != null) selectedOp.value = v;
  //                 },
  //               ),
  //             ),
  //             const SizedBox(height: 12),
  //             Row(
  //               children: [
  //                 Expanded(
  //                   child: Obx(
  //                         () => DropdownButtonFormField<String>(
  //                       value: selectedType.value,
  //                       decoration: const InputDecoration(
  //                         labelText: 'Type',
  //                         border: OutlineInputBorder(),
  //                       ),
  //                       items: const [
  //                         DropdownMenuItem(value: 'num', child: Text('num')),
  //                         DropdownMenuItem(value: 'str', child: Text('str')),
  //                       ],
  //                       onChanged: (v) {
  //                         if (v != null) selectedType.value = v;
  //                       },
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(width: 10),
  //                 Expanded(
  //                   child: TextField(
  //                     controller: displayOrderCtrl,
  //                     keyboardType: TextInputType.number,
  //                     decoration: const InputDecoration(
  //                       labelText: 'Display Order',
  //                       border: OutlineInputBorder(),
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             const SizedBox(height: 12),
  //             TextField(
  //               controller: customFormulaCtrl,
  //               decoration: const InputDecoration(
  //                 labelText: 'Formula Expression (Optional)',
  //                 hintText: 'e.g., SUM(InvoiceWeight)',
  //                 border: OutlineInputBorder(),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       actions: [
  //         TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.amber.shade700,
  //             foregroundColor: Colors.white,
  //           ),
  //           onPressed: () async {
  //             if (footerNameCtrl.text.trim().isEmpty) return;
  //             final order = int.tryParse(displayOrderCtrl.text.trim()) ??
  //                 (module.footerRules.length + 2);
  //             final rule = FooterRule(
  //               id: 'ftr_${DateTime.now().millisecondsSinceEpoch}',
  //               footerLabel: footerNameCtrl.text.trim(),
  //               targetFieldKey: selectedFieldKey.value,
  //               operation: selectedOp.value,
  //               customExpression: customFormulaCtrl.text.trim().isEmpty
  //                   ? '${selectedOp.value.name.toUpperCase()}(${selectedFieldKey.value})'
  //                   : customFormulaCtrl.text.trim(),
  //               fieldType: selectedType.value,
  //               displayOrder: order,
  //               required: true,
  //             );
  //             Get.back();
  //             await controller.addFooterRuleAndSync(module.id, rule);
  //           },
  //           child: const Text('Save Footer Field'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final session = controller.session.value;
      final modules = controller.modules;
      final activeMod =
          controller.getModuleById(controller.selectedProfileModuleId.value) ??
              (modules.isNotEmpty ? modules.first : null);

      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.business_rounded,
                        color: Colors.amber.shade900, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session?.companyName ?? 'ABC Tea Industries1',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'User ID: ${controller.currentUserId}  •  Custom Item & Footer Schema Studio',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAddWorkflowDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('New Workflow'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Workflow Module:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                if (activeMod != null)
                  TextButton.icon(
                    onPressed: controller.isApiSyncing.value
                        ? null
                        : () => controller.fetchModuleCustomFields(activeMod.id),
                    icon: const Icon(Icons.sync, size: 18),
                    label: const Text('Fetch Custom Fields API'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: modules.map((m) {
                final isSelected = activeMod?.id == m.id;
                return ChoiceChip(
                  label: Text(m.name),
                  selected: isSelected,
                  selectedColor: Colors.amber.shade600,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.black87,
                    fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) => controller.selectProfileModule(m.id),
                );
              }).toList(),
            ),
            if (activeMod != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '1. Custom Item Fields — ${activeMod.name}',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'POST /UploadExcel (user_id=${controller.currentUserId}, module=${activeMod.uploadExcelModuleName}, level=items)  |  GET /CustomFields/${controller.currentUserId}/${activeMod.apiModuleSlug}',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade600,
                                    fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 10,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _showAddManualItemFieldDialog(activeMod),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Manual Field'),
                            ),
                            ElevatedButton.icon(
                              onPressed: controller.isApiSyncing.value
                                  ? null
                                  : () => _pickSchemaExcel(activeMod),
                              icon: const Icon(Icons.upload_file, size: 18),
                              label: const Text('Upload Item Excel'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (activeMod.itemFields.isEmpty)
                      const Text(
                        'No custom item fields loaded yet. Upload an Excel template or click "Fetch Custom Fields API".',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      )
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: activeMod.itemFields.map((f) {
                          return Chip(
                            avatar: Icon(
                              f.isNumeric ? Icons.numbers : Icons.text_fields,
                              size: 16,
                              color: Colors.amber.shade900,
                            ),
                            label: Text('${f.label} (${f.fieldType})'),
                            backgroundColor: Colors.amber.shade50,
                            side: BorderSide(color: Colors.amber.shade300),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.shade600, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '2. Custom Footer Fields & Formulas — ${activeMod.name}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'POST /AddCustomField  •  module="${activeMod.apiModuleSlug}", level="footer"',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.amber.shade300,
                                    fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                        ),
                        // Chip(
                        //   avatar: Icon(
                        //     f.isNumeric ? Icons.numbers : Icons.text_fields,
                        //     size: 16,
                        //     color: Colors.amber.shade900,
                        //   ),
                        //   label: Text(
                        //     f.logic != null
                        //         ? '${f.label} (${f.fieldType}) • ${f.logic!.summaryText}'
                        //         : '${f.label} (${f.fieldType})',
                        //   ),
                        //   backgroundColor: Colors.amber.shade50,
                        //   side: BorderSide(color: Colors.amber.shade300),
                        // )
                        ElevatedButton.icon(
                          onPressed: controller.isApiSyncing.value
                              ? null
                              : () => _showAddFooterFormulaDialog(activeMod),
                          icon: const Icon(Icons.functions, size: 18),
                          label: const Text('Add Footer Field'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade600,
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (activeMod.footerRules.isEmpty)
                      const Text(
                        'No footer fields configured yet. Click "Add Footer Field" to create formulas like TotalKg.',
                        style: TextStyle(color: Colors.white60, fontSize: 13),
                      )
                    else
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: activeMod.footerRules.map((rule) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.amber.shade500),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${rule.footerLabel} (${rule.fieldType})',
                                      style: TextStyle(
                                          color: Colors.amber.shade400,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5),
                                    ),
                                    Text(
                                      'Formula: ${rule.effectiveFormula}  •  Order: ${rule.displayOrder}',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 18, color: Colors.redAccent),
                                  onPressed: () => controller.removeFooterRule(
                                      activeMod.id, rule.id),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}
/// SECTION 1: Company Profile -> Custom Item Fields (/UploadExcel) & Footer Formula Builder (/CustomFields)
