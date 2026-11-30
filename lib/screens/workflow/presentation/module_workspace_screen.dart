import 'dart:typed_data';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/app_controller.dart';
import '../model/workflow_model.dart';

import 'dart:typed_data';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../service/workflow_service.dart';


class ModuleWorkspaceScreen extends GetView<AppController> {
  final String moduleId;
  const ModuleWorkspaceScreen({super.key, required this.moduleId});

Future<void> _uploadNewSheet(WorkflowModule module) async {
    try {
      print("ddddddddd");
      // Pick Excel file
      // final file = await FilePicker.pickFile(
      //   type: FileType.custom,
      //   allowedExtensions: ['xlsx', 'xls'],
      // );
      final pickedFiles = await fp.FilePicker.pickFiles(
        type: fp.FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );
      print(pickedFiles);

      // User cancelled file selection
      if (pickedFiles == null) return;
      final file = pickedFiles.first;
      // Read file bytes
      //final fileBytes = await file.readAsBytes();
      final Uint8List fileBytes =
      await file.readAsBytes();
      if (fileBytes.isEmpty) {
        Get.snackbar(
          'Error',
          'Selected Excel file is empty.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Upload operational sheet
      await controller.uploadOperationalSheet(
        moduleId: module.id,
        fileName: file.name,
        fileBytes: fileBytes,
      );

      Get.snackbar(
        'Success',
        'Operational sheet uploaded successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      debugPrint('Operational sheet upload error: $e');

      Get.snackbar(
        'Upload Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showRowImportDialog(WorkflowModule module, WorkflowTransaction tx) {
    final slug = module.apiModuleSlug;
    final compact = module.uploadExcelModuleName;
    final isInvoice = slug.contains('invoice');
    final isDeliveryChallan =
        slug.contains('delivery_challan') || compact.contains('deliverychallan');

    final txnCtrl = TextEditingController(text: tx.transactionId);

    // Invoice fields
    final totalCasesCtrl = TextEditingController(text: '500');
    final totalKgCtrl = TextEditingController(text: '25000');
    final totalAmountCtrl = TextEditingController(text: '500000');
    final totalChargesCtrl = TextEditingController(text: '5000');
    final percentCtrl = TextEditingController(text: '2');

    // Delivery Challan fields
    final dcTotalCasesCtrl = TextEditingController(text: '50');
    final dcTotalKgCtrl = TextEditingController(text: '5000');

    final pickedFile = Rx<fp.PlatformFile?>(null);

    Get.dialog(
      AlertDialog(
        title: Text('Import Excel — ${tx.transactionId}'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: txnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'transaction_id',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (isInvoice) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: totalCasesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total_cases',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: totalKgCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total_kg',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: totalAmountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total_amount',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: totalChargesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total_charges',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: percentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'percent',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ] else if (isDeliveryChallan) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: dcTotalCasesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'TotalCases',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dcTotalKgCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'TotalKg',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Obx(
                      () => OutlinedButton.icon(
                    onPressed: () async {
try {
                        final res = await fp.FilePicker.pickFiles(
                          type: fp.FileType.custom,
                          allowedExtensions: [
                            'xlsx',
                            'xls',
                            'csv',
                          ],
                        );

                        if (res.isNotEmpty) {
                          pickedFile.value = res.first;
                        }
                      } catch (e) {
                        Get.snackbar(
                          'File Selection Failed',
                          e.toString(),
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    },
                    icon: const Icon(Icons.attach_file),
                    label: Text(
                      pickedFile.value?.name ??
                          'Select Excel File',
                      overflow: TextOverflow.ellipsis,
                    ),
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
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.upload_file, size: 16),
            label: const Text('Import'),

            onPressed: () async {
              // 1. Validate transaction ID
              final transactionId = txnCtrl.text.trim();

              if (transactionId.isEmpty) {
                Get.snackbar(
                  'Transaction Required',
                  'Please enter transaction ID.',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              // 2. Validate selected file
              final file = pickedFile.value;

              if (file == null) {
                Get.snackbar(
                  'File Required',
                  'Please select an Excel file first.',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              try {
                // 3. Read already selected file
                final bytes = await file.readAsBytes();

                if (bytes.isEmpty) {
                  Get.snackbar(
                    'File Error',
                    'Selected file is empty.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }

                // 4. Build additional payload
                Map<String, dynamic>? payloadData;

                if (isInvoice) {
                  payloadData = {
                    "transaction_id": transactionId,
                    "Total_cases":
                    num.tryParse(totalCasesCtrl.text.trim()) ??
                        totalCasesCtrl.text.trim(),
                    "Total_kg":
                    num.tryParse(totalKgCtrl.text.trim()) ??
                        totalKgCtrl.text.trim(),
                    "Total_amount":
                    num.tryParse(totalAmountCtrl.text.trim()) ??
                        totalAmountCtrl.text.trim(),
                    "Total_charges":
                    num.tryParse(totalChargesCtrl.text.trim()) ??
                        totalChargesCtrl.text.trim(),
                    "percent":
                    num.tryParse(percentCtrl.text.trim()) ??
                        percentCtrl.text.trim(),
                  };
                } else if (isDeliveryChallan) {
                  payloadData = {
                    "transaction_id": transactionId,
                    "TotalCases":
                    num.tryParse(dcTotalCasesCtrl.text.trim()) ??
                        dcTotalCasesCtrl.text.trim(),
                    "TotalKg":
                    num.tryParse(dcTotalKgCtrl.text.trim()) ??
                        dcTotalKgCtrl.text.trim(),
                  };
                }

                // 5. Close dialog
                Get.back();

                // 6. Call import API
                await controller.importExcelForTransaction(
                  module: module,
                  tx: tx,
                  fileName: file.name,
                  fileBytes: bytes,
                  extraData: payloadData,
                );

              } catch (e) {
                Get.snackbar(
                  'Import Failed',
                  e.toString().replaceAll('Exception: ', ''),
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
          ),
          // ElevatedButton.icon(
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: Colors.amber.shade700,
          //     foregroundColor: Colors.white,
          //   ),
          //   icon: const Icon(Icons.upload_file, size: 16),
          //   label: const Text('Import'),
          //   onPressed: () async {
          //     final file = pickedFile.value;
          //     if (file == null) {
          //       Get.snackbar(
          //         'File Required',
          //         'Please pick an Excel file first.',
          //         snackPosition: SnackPosition.BOTTOM,
          //       );
          //       return;
          //     }
          //     final bytes = file.bytes ?? await file.readAsBytes();
          //     if (bytes.isEmpty) return;
          //
          //     Map<String, dynamic>? payloadData;
          //     if (isInvoice) {
          //       payloadData = {
          //         "transaction_id": txnCtrl.text.trim(),
          //         "Total_cases": num.tryParse(totalCasesCtrl.text.trim()) ??
          //             totalCasesCtrl.text.trim(),
          //         "Total_kg": num.tryParse(totalKgCtrl.text.trim()) ??
          //             totalKgCtrl.text.trim(),
          //         "Total_amount": num.tryParse(totalAmountCtrl.text.trim()) ??
          //             totalAmountCtrl.text.trim(),
          //         "Total_charges":
          //         num.tryParse(totalChargesCtrl.text.trim()) ??
          //             totalChargesCtrl.text.trim(),
          //         "percent": num.tryParse(percentCtrl.text.trim()) ??
          //             percentCtrl.text.trim(),
          //       };
          //     } else if (isDeliveryChallan) {
          //       payloadData = {
          //         "transaction_id": txnCtrl.text.trim(),
          //         "TotalCases": num.tryParse(dcTotalCasesCtrl.text.trim()) ??
          //             dcTotalCasesCtrl.text.trim(),
          //         "TotalKg": num.tryParse(dcTotalKgCtrl.text.trim()) ??
          //             dcTotalKgCtrl.text.trim(),
          //       };
          //     }
          //
          //     Get.back();
          //     await controller.importExcelForTransaction(
          //       module: module,
          //       tx: tx,
          //       fileName: file.name,
          //       fileBytes: bytes,
          //       extraData: payloadData,
          //     );
          //   },
          // ),
        ],
      ),
    );
  }

  void _showForwardDialog(
      WorkflowModule currentModule, WorkflowTransaction tx) {
    final availableTargets =
    controller.modules.where((m) => m.id != currentModule.id).toList();
    if (availableTargets.isEmpty) {
      Get.snackbar(
          'No Target Modules', 'Create another workflow module first.');
      return;
    }

    final nextDefault = controller.getNextWorkflowModule(currentModule) ??
        availableTargets.first;
    final selectedTargetId = nextDefault.id.obs;

    Get.dialog(
      AlertDialog(
        title: const Text('Send Document to Next Workflow'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Document ID: ${tx.id}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              'Transaction ID: ${tx.transactionId}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            Obx(
                  () => DropdownButtonFormField<String>(
                value: selectedTargetId.value,
                decoration: const InputDecoration(
                  labelText: 'Select Destination Module',
                  border: OutlineInputBorder(),
                ),
                items: availableTargets
                    .map((m) => DropdownMenuItem(
                  value: m.id,
                  child: Text('${m.name} (${m.apiModuleSlug})'),
                ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) selectedTargetId.value = v;
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text('Send Now'),
            onPressed: () async {
              final target = availableTargets
                  .firstWhere((m) => m.id == selectedTargetId.value);
              Get.back();
              await controller.forwardTransactionToModule(
                tx: tx,
                targetModule: target,
              );
            },
          ),
        ],
      ),
    );
  }

  /// Renders dynamic items table + API footer & calculated footer rules
  Widget _buildFetchedDocumentViewer(
      WorkflowModule module,
      FetchedDocumentDetails doc,
      ) {
    // Collect ordered columns from items (excluding `_idx`)
    final columnKeys = <String>[];
    for (final item in doc.items) {
      for (final key in item.keys) {
        if (key != '_idx' && !columnKeys.contains(key)) {
          columnKeys.add(key);
        }
      }
    }

    // Filter out empty footer entries if any, or show all non-empty values
    final nonEmptyFooterEntries = doc.footer.entries
        .where((e) => e.value != null && e.value.toString().trim().isNotEmpty)
        .toList();


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Viewing Items: ${doc.documentNumber}  (${doc.transactionId}) — ${doc.items.length} Items',
                style:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton.icon(
              onPressed: () => controller.viewedApiDocument.value = null,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Close View'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (doc.items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Text('No line items found for this transaction.'),
          )
        else
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade700, width: 1.2),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor:
                WidgetStateProperty.all(Colors.amber.shade600),
                dataRowMinHeight: 38,
                dataRowMaxHeight: 44,
                border: TableBorder.all(
                    color: Colors.grey.shade300, width: 0.8),
                columns: [
                  const DataColumn(
                    label: Text('#',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black)),
                  ),
                  ...columnKeys.map(
                        (colKey) => DataColumn(
                      label: Text(
                        colKey,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black),
                      ),
                    ),
                  ),
                ],
                rows: List.generate(doc.items.length, (idx) {
                  final row = doc.items[idx];
                  return DataRow(
                    color: WidgetStateProperty.all(
                      idx % 2 == 0 ? Colors.white : Colors.amber.shade50,
                    ),
                    cells: [
                      DataCell(Text('${idx + 1}')),
                      ...columnKeys.map(
                            (colKey) => DataCell(
                          Text(row[colKey]?.toString() ?? '-'),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

        // Footer Calculation & Summary Card
        if (nonEmptyFooterEntries.isNotEmpty ||
            module.footerRules.isNotEmpty) ...[

          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade600),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Footer Totals & Calculated Summary',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    // 1. Server-returned Footer values (e.g., TotalNoOfPacks, Total_cases, Total_kg, Total_amount)
                    ...nonEmptyFooterEntries.map((entry) {
                      final val = entry.value;
                      final displayVal = val is num
                          ? (val % 1 == 0
                          ? val.toInt().toString()
                          : val.toStringAsFixed(2))
                          : val.toString();
                      final matchingRule = module.footerRules.where(
                            (rule) => rule.footerLabel == entry.key,
                      );

                      final formula = matchingRule.isNotEmpty
                          ? matchingRule.first.effectiveFormula
                          : '';
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber.shade500),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: TextStyle(
                                  color: Colors.amber.shade400,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              displayVal,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold),
                            ),
                            //  Text(
                            //   formula,
                            //   style: TextStyle(
                            //       color: Colors.white54, fontSize: 11),
                            // ),
                          ],
                        ),
                      );
                    }),

                   // 2. Calculated Footer Rules from Company Profile formulas
                   //  ...module.footerRules.map((rule) {
                   //    final total =
                   //    controller.calculateFooterForRows(doc.items, rule);
                   //    return Container(
                   //      padding: const EdgeInsets.symmetric(
                   //          horizontal: 16, vertical: 10),
                   //      decoration: BoxDecoration(
                   //        color: const Color(0xFF1E293B),
                   //        borderRadius: BorderRadius.circular(10),
                   //        border: Border.all(color: Colors.tealAccent.shade400),
                   //      ),
                   //      child: Column(
                   //        crossAxisAlignment: CrossAxisAlignment.start,
                   //        children: [
                   //          Text(
                   //            rule.footerLabel,
                   //            style: TextStyle(
                   //                color: Colors.tealAccent.shade200,
                   //                fontWeight: FontWeight.bold,
                   //                fontSize: 12.5),
                   //          ),
                   //          const SizedBox(height: 4),
                   //          Text(
                   //            total.toStringAsFixed(2),
                   //            style: const TextStyle(
                   //                color: Colors.white,
                   //                fontSize: 19,
                   //                fontWeight: FontWeight.bold),
                   //          ),
                   //          Text(
                   //            rule.effectiveFormula,
                   //            style: const TextStyle(
                   //                color: Colors.white54, fontSize: 11),
                   //          ),
                   //        ],
                   //      ),
                   //    );
                   //  }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final module = controller.getModuleById(moduleId);
      if (module == null) return const SizedBox.shrink();

      final moduleTransactions = controller.getTransactionsForModule(module);
      final viewedApiDoc = controller.viewedApiDocument.value;

      final activeSheetId = controller.viewingSheetRecordId.value;
      final selectedSheet = module.uploadedSheets
          .firstWhereOrNull((s) => s.id == activeSheetId) ??
          (module.uploadedSheets.isNotEmpty
              ? module.uploadedSheets.first
              : null);

      return SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Action Bar
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${module.name} — Operational Flow',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Module Key: "${module.apiModuleSlug}"  •  ${moduleTransactions.length} Active Transactions  •  ${module.itemFields.length} Fields',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: controller.isFetchingTransactions.value
                            ? null
                            : () => controller.loadTransactionsFromApi(),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Refresh Records'),
                      ),
                      ElevatedButton.icon(
                        onPressed: controller.isApiSyncing.value
                            ? null
                            : () => _uploadNewSheet(module),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text('Upload ${module.name} Excel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade600,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          textStyle:
                          const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Live Backend Records Table with View + Import Excel + Export Excel + Next Step Action
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.shade700, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${module.name} Records (${moduleTransactions.length})',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (controller.isFetchingTransactions.value ||
                          controller.isApiSyncing.value ||
                          controller.isFetchingDocumentDetails.value)
                        const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (moduleTransactions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      child: Center(
                        child: Text(
                          'No documents currently assigned to "${module.apiModuleSlug}". Upload an Excel sheet or forward a document from a previous stage.',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor:
                        WidgetStateProperty.all(Colors.amber.shade600),
                        dataRowMinHeight: 46,
                        dataRowMaxHeight: 54,
                        border: TableBorder.all(
                            color: Colors.grey.shade300, width: 0.8),
                        columns: const [
                          DataColumn(
                              label: Text('Document ID (_id)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('Transaction ID',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('Company / User',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('Workflow Stages',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('View Items',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('Import Excel',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('Export Excel',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                          DataColumn(
                              label: Text('Next Step Action',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black))),
                        ],
                        rows: List.generate(moduleTransactions.length, (idx) {
                          final tx = moduleTransactions[idx];
                          final nextMod =
                          controller.getNextWorkflowModule(module);
                          final isCurrentlyViewed =
                              viewedApiDoc?.transactionId == tx.transactionId;

                          return DataRow(
                            color: WidgetStateProperty.all(
                              isCurrentlyViewed
                                  ? Colors.amber.shade100
                                  : (idx % 2 == 0
                                  ? Colors.white
                                  : Colors.amber.shade50),
                            ),
                            cells: [
                              DataCell(Text(tx.id,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                              DataCell(Text(tx.transactionId,
                                  style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12.5))),
                              DataCell(
                                  Text('${tx.companyId} • ${tx.userId}')),
                              DataCell(
                                SizedBox(
                                  width: 220,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: tx.modules.map((m) {
                                        return Padding(
                                          padding:
                                          const EdgeInsets.only(right: 8),
                                          child: Chip(
                                            visualDensity:
                                            VisualDensity.compact,
                                            padding: EdgeInsets.zero,
                                            label: Text(
                                              m,
                                              style:
                                              const TextStyle(fontSize: 11),
                                            ),
                                            backgroundColor:
                                            m == module.apiModuleSlug
                                                ? Colors.amber.shade200
                                                : Colors.grey.shade200,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                ElevatedButton.icon(
                                  onPressed: controller
                                      .isFetchingDocumentDetails.value
                                      ? null
                                      : () => controller.viewTransactionDetails(
                                    tx,
                                    module: module,
                                  ),
                                  icon: const Icon(Icons.visibility_outlined,
                                      size: 16),
                                  label: Text(
                                      isCurrentlyViewed ? 'Viewing' : 'View'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isCurrentlyViewed
                                        ? const Color(0xFF0F172A)
                                        : Colors.blue.shade700,
                                    foregroundColor: isCurrentlyViewed
                                        ? Colors.amber.shade400
                                        : Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ),
                              DataCell(
                                ElevatedButton.icon(
                                  onPressed: controller.isApiSyncing.value
                                      ? null
                                      : () => _showRowImportDialog(module, tx),
                                  icon: const Icon(Icons.file_upload_outlined,
                                      size: 16),
                                  label: const Text('Import Excel'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ),
                              DataCell(
                                ElevatedButton.icon(
                                  onPressed: controller.isApiSyncing.value
                                      ? null
                                      : () =>
                                      controller.exportTransactionToExcel(
                                        tx,
                                        module: module,
                                      ),
                                  icon: const Icon(Icons.download_rounded,
                                      size: 16),
                                  label: const Text('Export Excel'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ),
                              DataCell(
                                ElevatedButton.icon(
                                  onPressed: controller.isApiSyncing.value
                                      ? null
                                      : () => _showForwardDialog(module, tx),
                                  icon: const Icon(Icons.arrow_forward_rounded,
                                      size: 16),
                                  label: Text(nextMod != null
                                      ? 'Send to ${nextMod.name}'
                                      : 'Send to Next'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F172A),
                                    foregroundColor: Colors.amber.shade400,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),

            // Fetched API Document Items & Footer Viewer (triggered by "View" button)
            if (viewedApiDoc != null)
              _buildFetchedDocumentViewer(module, viewedApiDoc),

            // Recently Uploaded Local Excel Sheets & Line Items Viewer
            // if (module.uploadedSheets.isNotEmpty) ...[
            //   const SizedBox(height: 22),
            //   Container(
            //     padding: const EdgeInsets.all(18),
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: BorderRadius.circular(14),
            //       border: Border.all(color: Colors.grey.shade300),
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Text(
            //           'Recently Uploaded Excel Sheets (${module.uploadedSheets.length})',
            //           style: const TextStyle(
            //               fontSize: 16, fontWeight: FontWeight.bold),
            //         ),
            //         const SizedBox(height: 12),
            //         ListView.separated(
            //           shrinkWrap: true,
            //           physics: const NeverScrollableScrollPhysics(),
            //           itemCount: module.uploadedSheets.length,
            //           separatorBuilder: (_, __) => const Divider(height: 12),
            //           itemBuilder: (_, i) {
            //             final item = module.uploadedSheets[i];
            //             final isViewing = selectedSheet?.id == item.id;
            //             return Container(
            //               padding: const EdgeInsets.symmetric(
            //                   horizontal: 14, vertical: 10),
            //               decoration: BoxDecoration(
            //                 color: isViewing
            //                     ? Colors.amber.shade50
            //                     : Colors.grey.shade50,
            //                 borderRadius: BorderRadius.circular(10),
            //                 border: Border.all(
            //                   color: isViewing
            //                       ? Colors.amber.shade600
            //                       : Colors.grey.shade200,
            //                 ),
            //               ),
            //               child: Row(
            //                 children: [
            //                   Icon(Icons.description_outlined,
            //                       color: Colors.amber.shade900),
            //                   const SizedBox(width: 12),
            //                   Expanded(
            //                     child: Column(
            //                       crossAxisAlignment: CrossAxisAlignment.start,
            //                       children: [
            //                         Text(
            //                           item.fileName,
            //                           style: const TextStyle(
            //                               fontWeight: FontWeight.bold,
            //                               fontSize: 14),
            //                         ),
            //                         Text(
            //                           '${item.rows.length} Line Items  •  Uploaded: ${item.uploadedAt.toLocal().toString().substring(0, 16)}',
            //                           style: TextStyle(
            //                               color: Colors.grey.shade600,
            //                               fontSize: 12),
            //                         ),
            //                       ],
            //                     ),
            //                   ),
            //                   ElevatedButton.icon(
            //                     onPressed: () => controller
            //                         .viewingSheetRecordId.value = item.id,
            //                     icon: const Icon(Icons.visibility_outlined,
            //                         size: 16),
            //                     label: Text(isViewing ? 'Viewing' : 'View'),
            //                     style: ElevatedButton.styleFrom(
            //                       backgroundColor: isViewing
            //                           ? const Color(0xFF0F172A)
            //                           : Colors.white,
            //                       foregroundColor: isViewing
            //                           ? Colors.amber.shade400
            //                           : Colors.black87,
            //                       side: BorderSide(color: Colors.grey.shade300),
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //             );
            //           },
            //         ),
            //       ],
            //     ),
            //   ),
            // ],

            // if (selectedSheet != null) ...[
            //   const SizedBox(height: 22),
            //   Text(
            //     'Sheet Line Items: ${selectedSheet.fileName}',
            //     style:
            //     const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            //   ),
            //   const SizedBox(height: 10),
            //   Container(
            //     width: double.infinity,
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: BorderRadius.circular(10),
            //       border: Border.all(color: Colors.amber.shade700, width: 1.2),
            //     ),
            //     child: SingleChildScrollView(
            //       scrollDirection: Axis.horizontal,
            //       child: DataTable(
            //         headingRowColor:
            //         WidgetStateProperty.all(Colors.amber.shade600),
            //         dataRowMinHeight: 38,
            //         dataRowMaxHeight: 42,
            //         border: TableBorder.all(
            //             color: Colors.grey.shade300, width: 0.8),
            //         columns: [
            //           const DataColumn(
            //             label: Text('#',
            //                 style: TextStyle(
            //                     fontWeight: FontWeight.bold,
            //                     color: Colors.black)),
            //           ),
            //           ...module.itemFields.map(
            //                 (f) => DataColumn(
            //               label: Text(
            //                 f.label,
            //                 style: const TextStyle(
            //                     fontWeight: FontWeight.bold,
            //                     color: Colors.black),
            //               ),
            //             ),
            //           ),
            //         ],
            //         rows: List.generate(selectedSheet.rows.length, (idx) {
            //           final row = selectedSheet.rows[idx];
            //           return DataRow(
            //             color: WidgetStateProperty.all(
            //               idx % 2 == 0 ? Colors.white : Colors.amber.shade50,
            //             ),
            //             cells: [
            //               DataCell(Text('${idx + 1}')),
            //               ...module.itemFields.map(
            //                     (f) => DataCell(
            //                   Text(row[f.key]?.toString() ?? '-'),
            //                 ),
            //               ),
            //             ],
            //           );
            //         }),
            //       ),
            //     ),
            //   ),
            //   const SizedBox(height: 18),
            //   Container(
            //     width: double.infinity,
            //     padding: const EdgeInsets.all(18),
            //     decoration: BoxDecoration(
            //       color: const Color(0xFF0F172A),
            //       borderRadius: BorderRadius.circular(12),
            //       border: Border.all(color: Colors.amber.shade600),
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         const Text(
            //           'Custom Footer Summary (Auto-Calculated from Company Profile Formulas)',
            //           style: TextStyle(
            //               color: Colors.white70,
            //               fontSize: 12.5,
            //               fontWeight: FontWeight.w600),
            //         ),
            //         const SizedBox(height: 12),
            //         if (module.footerRules.isEmpty)
            //           const Text(
            //             'No footer formulas configured for this module yet.',
            //             style: TextStyle(color: Colors.white54, fontSize: 13),
            //           )
            //         else
            //           Wrap(
            //             spacing: 14,
            //             runSpacing: 14,
            //             children: module.footerRules.map((rule) {
            //               final total = controller.calculateFooterForRows(
            //                   selectedSheet.rows, rule);
            //               return Container(
            //                 padding: const EdgeInsets.symmetric(
            //                     horizontal: 16, vertical: 10),
            //                 decoration: BoxDecoration(
            //                   color: const Color(0xFF1E293B),
            //                   borderRadius: BorderRadius.circular(10),
            //                   border: Border.all(color: Colors.amber.shade500),
            //                 ),
            //                 child: Column(
            //                   crossAxisAlignment: CrossAxisAlignment.start,
            //                   children: [
            //                     Text(
            //                       rule.footerLabel,
            //                       style: TextStyle(
            //                           color: Colors.amber.shade400,
            //                           fontWeight: FontWeight.bold,
            //                           fontSize: 12.5),
            //                     ),
            //                     const SizedBox(height: 4),
            //                     Text(
            //                       total.toStringAsFixed(2),
            //                       style: const TextStyle(
            //                           color: Colors.white,
            //                           fontSize: 19,
            //                           fontWeight: FontWeight.bold),
            //                     ),
            //                     Text(
            //                       rule.effectiveFormula,
            //                       style: const TextStyle(
            //                           color: Colors.white54, fontSize: 11),
            //                     ),
            //                   ],
            //                 ),
            //               );
            //             }).toList(),
            //           ),
            //       ],
            //     ),
            //   ),
            // ],
          ],
        ),
      );
    });
  }
}
// class ModuleWorkspaceScreen extends GetView<AppController> {
//   final String moduleId;
//   const ModuleWorkspaceScreen({super.key, required this.moduleId});
//   Future<void> _uploadNewSheet(WorkflowModule module) async {
//     try {
//       print("ddddddddd");
//       // Pick Excel file
//       // final file = await FilePicker.pickFile(
//       //   type: FileType.custom,
//       //   allowedExtensions: ['xlsx', 'xls'],
//       // );
//       final pickedFiles = await fp.FilePicker.pickFiles(
//         type: fp.FileType.custom,
//         allowedExtensions: ['xlsx', 'xls', 'csv'],
//       );
//       print(pickedFiles);
//
//       // User cancelled file selection
//       if (pickedFiles == null) return;
//       final file = pickedFiles.first;
//       // Read file bytes
//       //final fileBytes = await file.readAsBytes();
//       final Uint8List fileBytes =
//       await file.readAsBytes();
//       if (fileBytes.isEmpty) {
//         Get.snackbar(
//           'Error',
//           'Selected Excel file is empty.',
//           snackPosition: SnackPosition.BOTTOM,
//         );
//         return;
//       }
//
//       // Upload operational sheet
//       await controller.uploadOperationalSheet(
//         moduleId: module.id,
//         fileName: file.name,
//         fileBytes: fileBytes,
//       );
//
//       Get.snackbar(
//         'Success',
//         'Operational sheet uploaded successfully.',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//
//     } catch (e) {
//       debugPrint('Operational sheet upload error: $e');
//
//       Get.snackbar(
//         'Upload Failed',
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }
//   }
//
//
//   /// Opens dialog for per-row Import Excel (Invoice / Delivery Challan / Generic)
//
//   void _showRowImportDialog(
//       WorkflowModule module,
//       WorkflowTransaction tx,
//       ) {
//     final slug = module.apiModuleSlug;
//     final compact = module.uploadExcelModuleName;
//
//     final isInvoice = slug.contains('invoice');
//
//     final isDeliveryChallan =
//         slug.contains('delivery_challan') ||
//             compact.contains('deliverychallan');
//
//     final txnCtrl = TextEditingController(
//       text: tx.transactionId,
//     );
//
//     // Invoice fields
//     final totalCasesCtrl = TextEditingController(text: '500');
//     final totalKgCtrl = TextEditingController(text: '25000');
//     final totalAmountCtrl = TextEditingController(text: '500000');
//     final totalChargesCtrl = TextEditingController(text: '5000');
//     final percentCtrl = TextEditingController(text: '2');
//
//     // Delivery Challan fields
//     final dcTotalCasesCtrl = TextEditingController(text: '50');
//     final dcTotalKgCtrl = TextEditingController(text: '5000');
//
//     final pickedFile = Rx<fp.PlatformFile?>(null);
//
//     Get.dialog(
//       AlertDialog(
//         title: Text('Import Excel — ${tx.transactionId}'),
//         content: SingleChildScrollView(
//           child: SizedBox(
//             width: 420,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 TextField(
//                   controller: txnCtrl,
//                   decoration: const InputDecoration(
//                     labelText: 'transaction_id',
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//
//                 // Invoice fields
//                 // if (isInvoice) ...[
//                 //   const SizedBox(height: 12),
//                 //   TextField(
//                 //     controller: totalCasesCtrl,
//                 //     keyboardType: TextInputType.number,
//                 //     decoration: const InputDecoration(
//                 //       labelText: 'Total_cases',
//                 //       border: OutlineInputBorder(),
//                 //     ),
//                 //   ),
//                 //   const SizedBox(height: 12),
//                 //   TextField(
//                 //     controller: totalKgCtrl,
//                 //     keyboardType: TextInputType.number,
//                 //     decoration: const InputDecoration(
//                 //       labelText: 'Total_kg',
//                 //       border: OutlineInputBorder(),
//                 //     ),
//                 //   ),
//                 //   const SizedBox(height: 12),
//                 //   TextField(
//                 //     controller: totalAmountCtrl,
//                 //     keyboardType: TextInputType.number,
//                 //     decoration: const InputDecoration(
//                 //       labelText: 'Total_amount',
//                 //       border: OutlineInputBorder(),
//                 //     ),
//                 //   ),
//                 //   const SizedBox(height: 12),
//                 //   TextField(
//                 //     controller: totalChargesCtrl,
//                 //     keyboardType: TextInputType.number,
//                 //     decoration: const InputDecoration(
//                 //       labelText: 'Total_charges',
//                 //       border: OutlineInputBorder(),
//                 //     ),
//                 //   ),
//                 //   const SizedBox(height: 12),
//                 //   TextField(
//                 //     controller: percentCtrl,
//                 //     keyboardType: TextInputType.number,
//                 //     decoration: const InputDecoration(
//                 //       labelText: 'percent',
//                 //       border: OutlineInputBorder(),
//                 //     ),
//                 //   ),
//                 // ]
//
//                 // Delivery Challan fields
//                  if (isDeliveryChallan) ...[
//                   const SizedBox(height: 12),
//                   TextField(
//                     controller: dcTotalCasesCtrl,
//                     keyboardType: TextInputType.number,
//                     decoration: const InputDecoration(
//                       labelText: 'TotalCases',
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   TextField(
//                     controller: dcTotalKgCtrl,
//                     keyboardType: TextInputType.number,
//                     decoration: const InputDecoration(
//                       labelText: 'TotalKg',
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                 ],
//
//                 const SizedBox(height: 14),
//
//                 // Select Excel File
//                 Obx(
//                       () => OutlinedButton.icon(
//                     onPressed: () async {
//                       try {
//                         final res = await fp.FilePicker.pickFiles(
//                           type: fp.FileType.custom,
//                           allowedExtensions: [
//                             'xlsx',
//                             'xls',
//                             'csv',
//                           ],
//                         );
//
//                         if (res.isNotEmpty) {
//                           pickedFile.value = res.first;
//                         }
//                       } catch (e) {
//                         Get.snackbar(
//                           'File Selection Failed',
//                           e.toString(),
//                           snackPosition: SnackPosition.BOTTOM,
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.attach_file),
//                     label: Text(
//                       pickedFile.value?.name ??
//                           'Select Excel File',
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('Cancel'),
//           ),
//
//           // IMPORT BUTTON
//           ElevatedButton.icon(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.amber.shade700,
//               foregroundColor: Colors.white,
//             ),
//             icon: const Icon(Icons.upload_file, size: 16),
//             label: const Text('Import'),
//
//             onPressed: () async {
//               // 1. Validate transaction ID
//               final transactionId = txnCtrl.text.trim();
//
//               if (transactionId.isEmpty) {
//                 Get.snackbar(
//                   'Transaction Required',
//                   'Please enter transaction ID.',
//                   snackPosition: SnackPosition.BOTTOM,
//                 );
//                 return;
//               }
//
//               // 2. Validate selected file
//               final file = pickedFile.value;
//
//               if (file == null) {
//                 Get.snackbar(
//                   'File Required',
//                   'Please select an Excel file first.',
//                   snackPosition: SnackPosition.BOTTOM,
//                 );
//                 return;
//               }
//
//               try {
//                 // 3. Read already selected file
//                 final bytes = await file.readAsBytes();
//
//                 if (bytes.isEmpty) {
//                   Get.snackbar(
//                     'File Error',
//                     'Selected file is empty.',
//                     snackPosition: SnackPosition.BOTTOM,
//                   );
//                   return;
//                 }
//
//                 // 4. Build additional payload
//                 Map<String, dynamic>? payloadData;
//
//                 if (isInvoice) {
//                   payloadData = {
//                     "transaction_id": transactionId,
//                     "Total_cases":
//                     num.tryParse(totalCasesCtrl.text.trim()) ??
//                         totalCasesCtrl.text.trim(),
//                     "Total_kg":
//                     num.tryParse(totalKgCtrl.text.trim()) ??
//                         totalKgCtrl.text.trim(),
//                     "Total_amount":
//                     num.tryParse(totalAmountCtrl.text.trim()) ??
//                         totalAmountCtrl.text.trim(),
//                     "Total_charges":
//                     num.tryParse(totalChargesCtrl.text.trim()) ??
//                         totalChargesCtrl.text.trim(),
//                     "percent":
//                     num.tryParse(percentCtrl.text.trim()) ??
//                         percentCtrl.text.trim(),
//                   };
//                 } else if (isDeliveryChallan) {
//                   payloadData = {
//                     "transaction_id": transactionId,
//                     "TotalCases":
//                     num.tryParse(dcTotalCasesCtrl.text.trim()) ??
//                         dcTotalCasesCtrl.text.trim(),
//                     "TotalKg":
//                     num.tryParse(dcTotalKgCtrl.text.trim()) ??
//                         dcTotalKgCtrl.text.trim(),
//                   };
//                 }
//
//                 // 5. Close dialog
//                 Get.back();
//
//                 // 6. Call import API
//                 await controller.importExcelForTransaction(
//                   module: module,
//                   tx: tx,
//                   fileName: file.name,
//                   fileBytes: bytes,
//                   extraData: payloadData,
//                 );
//
//               } catch (e) {
//                 Get.snackbar(
//                   'Import Failed',
//                   e.toString().replaceAll('Exception: ', ''),
//                   snackPosition: SnackPosition.BOTTOM,
//                 );
//               }
//             },
//           ),
//         ],
//       ),
//       barrierDismissible: false,
//     );
//   }
//
//   void _showForwardDialog(
//       WorkflowModule currentModule, WorkflowTransaction tx) {
//     final availableTargets =
//     controller.modules.where((m) => m.id != currentModule.id).toList();
//     if (availableTargets.isEmpty) {
//       Get.snackbar(
//           'No Target Modules', 'Create another workflow module first.');
//       return;
//     }
//
//     final nextDefault = controller.getNextWorkflowModule(currentModule) ??
//         availableTargets.first;
//     final selectedTargetId = nextDefault.id.obs;
//
//     Get.dialog(
//       AlertDialog(
//         title: const Text('Send Document to Next Workflow'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Document ID: ${tx.id}',
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
//             ),
//             Text(
//               'Transaction ID: ${tx.transactionId}',
//               style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5),
//             ),
//             const SizedBox(height: 16),
//             Obx(
//                   () => DropdownButtonFormField<String>(
//                 value: selectedTargetId.value,
//                 decoration: const InputDecoration(
//                   labelText: 'Select Destination Module',
//                   border: OutlineInputBorder(),
//                 ),
//                 items: availableTargets
//                     .map((m) => DropdownMenuItem(
//                   value: m.id,
//                   child: Text('${m.name} (${m.apiModuleSlug})'),
//                 ))
//                     .toList(),
//                 onChanged: (v) {
//                   if (v != null) selectedTargetId.value = v;
//                 },
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
//           ElevatedButton.icon(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.amber.shade700,
//               foregroundColor: Colors.white,
//             ),
//             icon: const Icon(Icons.send_rounded, size: 16),
//             label: const Text('Send Now'),
//             onPressed: () async {
//               final target = availableTargets
//                   .firstWhere((m) => m.id == selectedTargetId.value);
//               Get.back();
//               await controller.forwardTransactionToModule(
//                 tx: tx,
//                 targetModule: target,
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       final module = controller.getModuleById(moduleId);
//       if (module == null) return const SizedBox.shrink();
//
//       final moduleTransactions = controller.getTransactionsForModule(module);
//
//       final activeSheetId = controller.viewingSheetRecordId.value;
//       final selectedSheet = module.uploadedSheets
//           .firstWhereOrNull((s) => s.id == activeSheetId) ??
//           (module.uploadedSheets.isNotEmpty
//               ? module.uploadedSheets.first
//               : null);
//
//       return SingleChildScrollView(
//         padding: const EdgeInsets.all(22),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Top Action Bar
//             Container(
//               padding: const EdgeInsets.all(18),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(color: Colors.grey.shade300),
//               ),
//               child: Wrap(
//                 spacing: 12,
//                 runSpacing: 12,
//                 alignment: WrapAlignment.spaceBetween,
//                 crossAxisAlignment: WrapCrossAlignment.center,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${module.name} — Operational Flow',
//                         style: const TextStyle(
//                             fontSize: 20, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         'Module Key: "${module.apiModuleSlug}"  •  ${moduleTransactions.length} Active Transactions  •  ${module.itemFields.length} Fields',
//                         style: TextStyle(
//                             color: Colors.grey.shade600, fontSize: 13),
//                       ),
//                     ],
//                   ),
//                   Wrap(
//                     spacing: 10,
//                     children: [
//                       OutlinedButton.icon(
//                         onPressed: controller.isFetchingTransactions.value
//                             ? null
//                             : () => controller.loadTransactionsFromApi(),
//                         icon: const Icon(Icons.refresh_rounded, size: 18),
//                         label: const Text('Refresh Records'),
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: controller.isApiSyncing.value
//                             ? null
//                             : () => _uploadNewSheet(module),
//                         icon: const Icon(Icons.upload_file_rounded),
//                         label: Text('Upload ${module.name} Excel'),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.amber.shade600,
//                           foregroundColor: Colors.black,
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 20, vertical: 14),
//                           textStyle:
//                           const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Live Backend Records Table with Import Excel + Export Excel + Next Step Action
//             Container(
//               padding: const EdgeInsets.all(18),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(color: Colors.amber.shade700, width: 1.2),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         '${module.name} Records (${moduleTransactions.length})',
//                         style: const TextStyle(
//                             fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                       if (controller.isFetchingTransactions.value ||
//                           controller.isApiSyncing.value)
//                         const SizedBox(
//                           height: 18,
//                           width: 18,
//                           child: CircularProgressIndicator(strokeWidth: 2),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   if (moduleTransactions.isEmpty)
//                     Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 22),
//                       child: Center(
//                         child: Text(
//                           'No documents currently assigned to "${module.apiModuleSlug}". Upload an Excel sheet or forward a document from a previous stage.',
//                           style: TextStyle(color: Colors.grey.shade600),
//                         ),
//                       ),
//                     )
//                   else
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: DataTable(
//                         headingRowColor:
//                         WidgetStateProperty.all(Colors.amber.shade600),
//                         dataRowMinHeight: 46,
//                         dataRowMaxHeight: 54,
//                         border: TableBorder.all(
//                             color: Colors.grey.shade300, width: 0.8),
//                         columns: const [
//                           DataColumn(
//                               label: Text('Document ID (_id)',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                           DataColumn(
//                               label: Text('Transaction ID',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                           DataColumn(
//                               label: Text('Company / User',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                           DataColumn(
//                               label: Text('Workflow Stages',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                           DataColumn(
//                               label: Text('Import Excel',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                           DataColumn(
//                               label: Text('Export Excel',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                           DataColumn(
//                               label: Text('Next Step Action',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black))),
//                         ],
//                         rows: List.generate(moduleTransactions.length, (idx) {
//                           final tx = moduleTransactions[idx];
//                           final nextMod =
//                           controller.getNextWorkflowModule(module);
//
//                           return DataRow(
//                             color: WidgetStateProperty.all(
//                               idx % 2 == 0
//                                   ? Colors.white
//                                   : Colors.amber.shade50,
//                             ),
//                             cells: [
//                               DataCell(Text(tx.id,
//                                   style: const TextStyle(
//                                       fontWeight: FontWeight.bold))),
//                               DataCell(Text(tx.transactionId,
//                                   style: const TextStyle(
//                                       fontFamily: 'monospace',
//                                       fontSize: 12.5))),
//                               DataCell(
//                                   Text('${tx.companyId} • ${tx.userId}')),
//
//                               DataCell(
//                                 SizedBox(
//                                   width: 220,
//                                   child: SingleChildScrollView(
//                                     scrollDirection: Axis.horizontal,
//                                     child: Row(
//                                       children: tx.modules.map((m) {
//                                         return Padding(
//                                           padding: const EdgeInsets.only(right: 8),
//                                           child: Chip(
//                                             visualDensity: VisualDensity.compact,
//                                             padding: EdgeInsets.zero,
//                                             label: Text(
//                                               m,
//                                               style: const TextStyle(fontSize: 11),
//                                             ),
//                                             backgroundColor: m == module.apiModuleSlug
//                                                 ? Colors.amber.shade200
//                                                 : Colors.grey.shade200,
//                                           ),
//                                         );
//                                       }).toList(),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//
//                               DataCell(
//                                 ElevatedButton.icon(
//                                   onPressed: controller.isApiSyncing.value
//                                       ? null
//                                       : () => _showRowImportDialog(module, tx),
//                                   icon: const Icon(Icons.file_upload_outlined,
//                                       size: 16),
//                                   label: const Text('Import Excel'),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.amber.shade700,
//                                     foregroundColor: Colors.white,
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 12, vertical: 8),
//                                   ),
//                                 ),
//                               ),
//                               DataCell(
//                                 ElevatedButton.icon(
//                                   onPressed: controller.isApiSyncing.value
//                                       ? null
//                                       : () => controller.exportTransactionToExcel(
//                                     tx,
//                                     module: module,
//                                   ),
//                                   icon: const Icon(Icons.download_rounded,
//                                       size: 16),
//                                   label: const Text('Export Excel'),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.green.shade700,
//                                     foregroundColor: Colors.white,
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 12, vertical: 8),
//                                   ),
//                                 ),
//                               ),
//                               DataCell(
//                                 ElevatedButton.icon(
//                                   onPressed: controller.isApiSyncing.value
//                                       ? null
//                                       : () => _showForwardDialog(module, tx),
//                                   icon: const Icon(Icons.arrow_forward_rounded,
//                                       size: 16),
//                                   label: Text(nextMod != null
//                                       ? 'Send to ${nextMod.name}'
//                                       : 'Send to Next'),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: const Color(0xFF0F172A),
//                                     foregroundColor: Colors.amber.shade400,
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 12, vertical: 8),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           );
//                         }),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//
//             // Recently Uploaded Excel Sheets & Line Items Viewer
//             // if (module.uploadedSheets.isNotEmpty) ...[
//             //   const SizedBox(height: 22),
//             //   Container(
//             //     padding: const EdgeInsets.all(18),
//             //     decoration: BoxDecoration(
//             //       color: Colors.white,
//             //       borderRadius: BorderRadius.circular(14),
//             //       border: Border.all(color: Colors.grey.shade300),
//             //     ),
//             //     child: Column(
//             //       crossAxisAlignment: CrossAxisAlignment.start,
//             //       children: [
//             //         Text(
//             //           'Recently Uploaded Excel Sheets (${module.uploadedSheets.length})',
//             //           style: const TextStyle(
//             //               fontSize: 16, fontWeight: FontWeight.bold),
//             //         ),
//             //         const SizedBox(height: 12),
//             //         ListView.separated(
//             //           shrinkWrap: true,
//             //           physics: const NeverScrollableScrollPhysics(),
//             //           itemCount: module.uploadedSheets.length,
//             //           separatorBuilder: (_, __) => const Divider(height: 12),
//             //           itemBuilder: (_, i) {
//             //             final item = module.uploadedSheets[i];
//             //             final isViewing = selectedSheet?.id == item.id;
//             //             return Container(
//             //               padding: const EdgeInsets.symmetric(
//             //                   horizontal: 14, vertical: 10),
//             //               decoration: BoxDecoration(
//             //                 color: isViewing
//             //                     ? Colors.amber.shade50
//             //                     : Colors.grey.shade50,
//             //                 borderRadius: BorderRadius.circular(10),
//             //                 border: Border.all(
//             //                   color: isViewing
//             //                       ? Colors.amber.shade600
//             //                       : Colors.grey.shade200,
//             //                 ),
//             //               ),
//             //               child: Row(
//             //                 children: [
//             //                   Icon(Icons.description_outlined,
//             //                       color: Colors.amber.shade900),
//             //                   const SizedBox(width: 12),
//             //                   Expanded(
//             //                     child: Column(
//             //                       crossAxisAlignment: CrossAxisAlignment.start,
//             //                       children: [
//             //                         Text(
//             //                           item.fileName,
//             //                           style: const TextStyle(
//             //                               fontWeight: FontWeight.bold,
//             //                               fontSize: 14),
//             //                         ),
//             //                         Text(
//             //                           '${item.rows.length} Line Items  •  Uploaded: ${item.uploadedAt.toLocal().toString().substring(0, 16)}',
//             //                           style: TextStyle(
//             //                               color: Colors.grey.shade600,
//             //                               fontSize: 12),
//             //                         ),
//             //                       ],
//             //                     ),
//             //                   ),
//             //                   ElevatedButton.icon(
//             //                     onPressed: () => controller
//             //                         .viewingSheetRecordId.value = item.id,
//             //                     icon: const Icon(Icons.visibility_outlined,
//             //                         size: 16),
//             //                     label: Text(isViewing ? 'Viewing' : 'View'),
//             //                     style: ElevatedButton.styleFrom(
//             //                       backgroundColor: isViewing
//             //                           ? const Color(0xFF0F172A)
//             //                           : Colors.white,
//             //                       foregroundColor: isViewing
//             //                           ? Colors.amber.shade400
//             //                           : Colors.black87,
//             //                       side: BorderSide(color: Colors.grey.shade300),
//             //                     ),
//             //                   ),
//             //                 ],
//             //               ),
//             //             );
//             //           },
//             //         ),
//             //       ],
//             //     ),
//             //   ),
//             // ],
//
//             if (selectedSheet != null) ...[
//               const SizedBox(height: 22),
//               Text(
//                 'Sheet Line Items: ${selectedSheet.fileName}',
//                 style:
//                 const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 10),
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: Colors.amber.shade700, width: 1.2),
//                 ),
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: DataTable(
//                     headingRowColor:
//                     WidgetStateProperty.all(Colors.amber.shade600),
//                     dataRowMinHeight: 38,
//                     dataRowMaxHeight: 42,
//                     border: TableBorder.all(
//                         color: Colors.grey.shade300, width: 0.8),
//                     columns: [
//                       const DataColumn(
//                         label: Text('#',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black)),
//                       ),
//                       ...module.itemFields.map(
//                             (f) => DataColumn(
//                           label: Text(
//                             f.label,
//                             style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black),
//                           ),
//                         ),
//                       ),
//                     ],
//                     rows: List.generate(selectedSheet.rows.length, (idx) {
//                       final row = selectedSheet.rows[idx];
//                       return DataRow(
//                         color: WidgetStateProperty.all(
//                           idx % 2 == 0 ? Colors.white : Colors.amber.shade50,
//                         ),
//                         cells: [
//                           DataCell(Text('${idx + 1}')),
//                           ...module.itemFields.map(
//                                 (f) => DataCell(
//                               Text(row[f.key]?.toString() ?? '-'),
//                             ),
//                           ),
//                         ],
//                       );
//                     }),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 18),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0F172A),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.amber.shade600),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Custom Footer Summary (Auto-Calculated from Company Profile Formulas)',
//                       style: TextStyle(
//                           color: Colors.white70,
//                           fontSize: 12.5,
//                           fontWeight: FontWeight.w600),
//                     ),
//                     const SizedBox(height: 12),
//                     if (module.footerRules.isEmpty)
//                       const Text(
//                         'No footer formulas configured for this module yet.',
//                         style: TextStyle(color: Colors.white54, fontSize: 13),
//                       )
//                     else
//                       Wrap(
//                         spacing: 14,
//                         runSpacing: 14,
//                         children: module.footerRules.map((rule) {
//                           final total = controller.calculateFooterForRows(
//                               selectedSheet.rows, rule);
//                           return Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 16, vertical: 10),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFF1E293B),
//                               borderRadius: BorderRadius.circular(10),
//                               border: Border.all(color: Colors.amber.shade500),
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   rule.footerLabel,
//                                   style: TextStyle(
//                                       color: Colors.amber.shade400,
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 12.5),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   total.toStringAsFixed(2),
//                                   style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 19,
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                                 Text(
//                                   rule.effectiveFormula,
//                                   style: const TextStyle(
//                                       color: Colors.white54, fontSize: 11),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       );
//     });
//   }
// }