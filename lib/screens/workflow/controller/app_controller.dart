import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:file_saver/file_saver.dart';

import '../model/workflow_model.dart';
import '../service/auth_service.dart';
import '../service/workflow_service.dart';

class CompanySession {
  final String companyId;
  final String companyName;
  final String accessToken;

  CompanySession({
    required this.companyId,
    required this.companyName,
    required this.accessToken,
  });
}

class AppController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final WorkflowApiService _workflowApi = Get.find<WorkflowApiService>();

  final Rx<CompanySession?> session = Rx<CompanySession?>(null);
  final RxString selectedRouteId = 'profile'.obs;
  final RxString selectedProfileModuleId = 'wf_po'.obs;
  final RxnString viewingSheetRecordId = RxnString(null);
  final RxList<WorkflowTransaction> transactions = <WorkflowTransaction>[].obs;
  final RxBool isAuthLoading = false.obs;
  final RxBool isApiSyncing = false.obs;
  final RxBool isFetchingTransactions = false.obs;
  final Rx<FetchedDocumentDetails?> viewedApiDocument =
  Rx<FetchedDocumentDetails?>(null);
  final RxBool isFetchingDocumentDetails = false.obs;
  final RxList<WorkflowModule> modules = <WorkflowModule>[
    WorkflowModule(
      id: 'wf_po',
      name: 'Purchase Order',
      itemFields: [
        CustomField(
          id: 'f1',
          label: 'Item Name',
          key: 'item_name',
          fieldType: 'str',
          displayOrder: 1,
        ),
        CustomField(
          id: 'f2',
          label: 'Cases',
          key: 'cases',
          fieldType: 'num',
          displayOrder: 2,
        ),
        CustomField(
          id: 'f3',
          label: 'Rate',
          key: 'rate',
          fieldType: 'num',
          displayOrder: 3,
        ),
      ],
      footerRules: [
        // FooterRule(
        //   id: 'r1',
        //   footerLabel: 'totalcasessum',
        //   targetFieldKey: 'cases',
        //   operation: FooterMathOperation.sum,
        //   customExpression: 'SUM(cases)',
        //   fieldType: 'num',
        //   displayOrder: 1,
        // ),
      ],
      uploadedSheets: [
        UploadedSheetRecord(
          id: 'po_sample_1',
          fileName: 'PO_Assam_Tea_Batch01.xlsx',
          uploadedAt: DateTime.now().subtract(const Duration(hours: 2)),
          rows: [
            {'item_name': 'Assam Gold Tea 500g', 'cases': 120, 'rate': 450.0},
            {'item_name': 'Darjeeling Leaf 250g', 'cases': 85, 'rate': 620.0},
          ],
        ),
      ],
    ),
    WorkflowModule(id: 'wf_inv', name: 'Invoice'),
    WorkflowModule(id: 'wf_dc', name: 'deliverychallan'),
    WorkflowModule(id: 'wf_unl', name: 'Unloading'),
  ].obs;

  String get currentUserId => session.value?.companyId ?? 'COMPANY-001';

  @override
  void onInit() {
    super.onInit();
    // Fetch custom fields for initial selected module
    fetchModuleCustomFields(selectedProfileModuleId.value, silent: true);
    loadTransactionsFromApi(silent: true);
  }

  void selectRoute(String routeId) {
    selectedRouteId.value = routeId;
    viewingSheetRecordId.value = null;
    if (routeId != 'profile') {
      fetchModuleCustomFields(routeId, silent: true);
    }
  }

  void selectProfileModule(String moduleId) {
    selectedProfileModuleId.value = moduleId;
    fetchModuleCustomFields(moduleId, silent: true);
  }

  WorkflowModule? getModuleById(String id) {
    return modules.firstWhereOrNull((m) => m.id == id);
  }

  List<WorkflowTransaction> getTransactionsForModule(WorkflowModule module) {
    final targetSlug = module.apiModuleSlug;
    final compactSlug = module.uploadExcelModuleName;
    return transactions.where((tx) {
      return tx.modules.any((m) {
        final normalized = m.toLowerCase().trim();
        final compact = normalized.replaceAll(RegExp(r'[^a-z0-9]+'), '');
        return normalized == targetSlug || compact == compactSlug;
      });
    }).toList();
  }

  WorkflowModule? getNextWorkflowModule(WorkflowModule currentModule) {
    final idx = modules.indexWhere((m) => m.id == currentModule.id);
    if (idx != -1 && idx + 1 < modules.length) {
      return modules[idx + 1];
    }
    return null;
  }

  Future<void> loadTransactionsFromApi({bool silent = false}) async {
    isFetchingTransactions.value = true;
    try {
      final list = await _workflowApi.fetchPurchaseOrderNumbers(
        companyId: currentUserId,
      );
      transactions.assignAll(list);
      if (!silent) {
        Get.snackbar(
          'Synced',
          'Loaded ${list.length} workflow records.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      if (!silent) {
        Get.snackbar(
          'Fetch Error',
          e.toString().replaceAll('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isFetchingTransactions.value = false;
    }
  }

  Future<void> forwardTransactionToModule({
    required WorkflowTransaction tx,
    required WorkflowModule targetModule,
  }) async {
    isApiSyncing.value = true;
    try {
      await _workflowApi.forwardWorkflowStatus(
        companyId: tx.companyId.isNotEmpty ? tx.companyId : currentUserId,
        transactionId: tx.transactionId,
        targetModuleSlug: targetModule.apiModuleSlug,
      );

      // Update local state immediately so it shows up in targetModule right away
      final idx = transactions.indexWhere(
        (element) => element.transactionId == tx.transactionId,
      );
      if (idx != -1 &&
          !transactions[idx].modules.contains(targetModule.apiModuleSlug)) {
        final updatedModules = [
          ...transactions[idx].modules,
          targetModule.apiModuleSlug,
        ];
        transactions[idx] = WorkflowTransaction(
          id: transactions[idx].id,
          companyId: transactions[idx].companyId,
          userId: transactions[idx].userId,
          transactionId: transactions[idx].transactionId,
          modules: updatedModules,
        );
      }

      // Refresh from backend to stay 100% in sync
      await loadTransactionsFromApi(silent: true);

      Get.snackbar(
        'Document Forwarded',
        '${tx.id} (${tx.transactionId}) sent to ${targetModule.name}.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Forward Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApiSyncing.value = false;
    }
  }

  Future<bool> login(String companyId, String password) async {
    isAuthLoading.value = true;
    try {
      final data = await _authService.login(
        companyId: companyId,
        password: password,
      );
      session.value = CompanySession(
        companyId: data['company_id'],
        companyName: data['company_name'],
        accessToken: data['access_token'],
      );
      selectedRouteId.value = 'profile';
      await fetchModuleCustomFields(
        selectedProfileModuleId.value,
        silent: true,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Login Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isAuthLoading.value = false;
    }
  }

  Future<dynamic> signup({
    required String companyName,
    required String companyEmail,
    required String companyPhone,
    required String password,
    required String country,
    required String state,
    required String city,
    required String address,
  }) async {
    isAuthLoading.value = true;
    try {
      return await _authService.signup(
        companyName: companyName,
        companyEmail: companyEmail,
        companyPhone: companyPhone,
        password: password,
        country: country,
        state: state,
        city: city,
        address: address,
      );
    } catch (e) {
      Get.snackbar(
        'Registration Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isAuthLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    session.value = null;
    selectedRouteId.value = 'profile';
    Get.offAllNamed('/login');
  }

  void addWorkflowModule(String name) {
    final newId = 'wf_${DateTime.now().millisecondsSinceEpoch}';
    modules.add(WorkflowModule(id: newId, name: name.trim()));
    selectedProfileModuleId.value = newId;
  }

  void removeWorkflowModule(String id) {
    modules.removeWhere((m) => m.id == id);
    if (selectedProfileModuleId.value == id && modules.isNotEmpty) {
      selectedProfileModuleId.value = modules.first.id;
    }
    if (selectedRouteId.value == id) {
      selectedRouteId.value = 'profile';
    }
  }

  /// Fetches custom fields from GET /CustomFields/{user_id}/{module}
  /// and merges `data.items` and `data.footer` into the module.
  Future<void> fetchModuleCustomFields(
    String moduleId, {
    bool silent = false,
  }) async {
    print("rohan");
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx == -1) return;
    final mod = modules[idx];
    print(mod.apiModuleSlug);
    isApiSyncing.value = true;
    try {
      final res = await _workflowApi.fetchCustomFields(
        userId: currentUserId,
        moduleSlug: mod.apiModuleSlug,
      );
      print("response hai ${res}");

      final data = res['data'] as Map<String, dynamic>?;
      if (data == null) return;

      // Parse data.items map -> List<CustomField>
      final itemsMap = data['items'] as Map<String, dynamic>? ?? {};
      final parsedItemFields = <CustomField>[];
      int orderCounter = 1;

      itemsMap.forEach((fieldName, meta) {
        final metaMap = meta is Map<String, dynamic>
            ? meta
            : <String, dynamic>{};
        final rawType = (metaMap['type'] ?? 'str').toString();
        final dispOrder = (metaMap['display_order'] is num)
            ? (metaMap['display_order'] as num).toInt()
            : orderCounter;
        final isReq = metaMap['required'] is bool
            ? metaMap['required'] as bool
            : true;

        parsedItemFields.add(
          CustomField(
            id: 'api_item_$fieldName',
            label: fieldName,
            key: fieldName,
            fieldType: rawType,
            displayOrder: dispOrder,
            required: isReq,
          ),
        );
        orderCounter++;
      });

      parsedItemFields.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

      // Parse data.footer map -> List<FooterRule>
      final footerMap = data['footer'] as Map<String, dynamic>? ?? {};
      final existingRulesByLabel = {
        for (final r in mod.footerRules) r.footerLabel: r,
      };
      final parsedFooterRules = <FooterRule>[];
      int footerOrder = 1;

      footerMap.forEach((footerName, meta) {
        final metaMap = meta is Map<String, dynamic>
            ? meta
            : <String, dynamic>{};
        final rawType = (metaMap['type'] ?? 'num').toString();
        final dispOrder = (metaMap['display_order'] is num)
            ? (metaMap['display_order'] as num).toInt()
            : footerOrder;
        final isReq = metaMap['required'] is bool
            ? metaMap['required'] as bool
            : true;

        final existing = existingRulesByLabel[footerName];
        if (existing != null) {
          parsedFooterRules.add(existing);
        } else {
          // Default target to first numeric field if available
          final defaultTarget =
              parsedItemFields.firstWhereOrNull((f) => f.isNumeric)?.key ??
              (parsedItemFields.isNotEmpty ? parsedItemFields.first.key : '');
          parsedFooterRules.add(
            FooterRule(
              id: 'api_footer_$footerName',
              footerLabel: footerName,
              targetFieldKey: defaultTarget,
              operation: FooterMathOperation.sum,
              customExpression: 'SUM($defaultTarget)',
              fieldType: rawType,
              displayOrder: dispOrder,
              required: isReq,
            ),
          );
        }
        footerOrder++;
      });

      final headerMap = data['header'] as Map<String, dynamic>? ?? {};

      modules[idx] = mod.copyWith(
        itemFields: parsedItemFields.isNotEmpty
            ? parsedItemFields
            : mod.itemFields,
        headerSchema: headerMap.isNotEmpty ? headerMap : mod.headerSchema,
        footerRules: parsedFooterRules.isNotEmpty
            ? parsedFooterRules
            : mod.footerRules,
      );

      if (!silent) {
        Get.snackbar(
          'Custom Fields Loaded',
          'Fetched ${parsedItemFields.length} item fields & ${parsedFooterRules.length} footer fields for ${mod.name}.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e, stack) {
      print(e);
      print(stack);
      if (!silent) {
        Get.snackbar(
          'Fetch Error',
          e.toString().replaceAll('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isApiSyncing.value = false;
    }
  }

  ({List<CustomField> fields, List<dynamic> rows}) _parseExcelBytes(
    Uint8List bytes,
  ) {
    final excel = xl.Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) {
      return (fields: <CustomField>[], rows: <dynamic>[]);
    }

    final sheet = excel.tables[excel.tables.keys.first]!;
    if (sheet.rows.isEmpty) {
      return (fields: <CustomField>[], rows: <dynamic>[]);
    }

    final headerRow = sheet.rows.first;
    final extractedFields = <CustomField>[];
    final keys = <String>[];

    for (int c = 0; c < headerRow.length; c++) {
      final rawHeader = headerRow[c]?.value?.toString().trim() ?? '';
      final label = rawHeader.isEmpty ? 'Column ${c + 1}' : rawHeader;
      // Preserve exact header label as key so Excel columns match API field names
      keys.add(label);

      bool isNum = false;
      if (sheet.rows.length > 1 && c < sheet.rows[1].length) {
        final sampleVal = sheet.rows[1][c]?.value?.toString().trim() ?? '';
        if (double.tryParse(sampleVal) != null) {
          isNum = true;
        }
      }

      extractedFields.add(
        CustomField(
          id: 'fld_${DateTime.now().millisecondsSinceEpoch}_$c',
          label: label,
          key: label,
          fieldType: isNum ? 'num' : 'str',
          displayOrder: c + 1,
          required: true,
        ),
      );
    }

    final parsedRows = <dynamic>[];
    for (int r = 1; r < sheet.rows.length; r++) {
      final rowCells = sheet.rows[r];
      final rowMap = <String, dynamic>{};
      bool hasAnyValue = false;

      for (int c = 0; c < keys.length; c++) {
        final cellStr = c < rowCells.length
            ? (rowCells[c]?.value?.toString().trim() ?? '')
            : '';
        if (cellStr.isNotEmpty) hasAnyValue = true;
        final numVal = double.tryParse(cellStr);
        rowMap[keys[c]] = numVal ?? cellStr;
      }

      if (hasAnyValue) {
        parsedRows.add(rowMap);
      }
    }

    return (fields: extractedFields, rows: parsedRows);
  }

  /// Upload Excel schema to POST /UploadExcel (user_id, module, level="items", file)
  /// then refresh schema from GET /CustomFields/{user_id}/{module}
  Future<void> uploadItemSchemaExcel({
    required String moduleId,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx == -1) return;
    final mod = modules[idx];

    isApiSyncing.value = true;
    try {
      final parsed = _parseExcelBytes(fileBytes);
      if (parsed.fields.isNotEmpty) {
        modules[idx] = mod.copyWith(itemFields: parsed.fields);
      }

      await _workflowApi.uploadCustomExcelFile(
        userId: currentUserId,
        moduleName: mod.uploadExcelModuleName,
        level: 'items',
        fileName: fileName,
        fileBytes: fileBytes,
      );

      await fetchModuleCustomFields(moduleId, silent: true);
    } finally {
      isApiSyncing.value = false;
    }
  }

  void addManualCustomField(String moduleId, CustomField field) {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx != -1) {
      modules[idx] = modules[idx].copyWith(
        itemFields: [...modules[idx].itemFields, field],
      );
    }
  }
  /// Saves manual item field locally and syncs payload with `level: "items"` to `/AddCustomField`.
  Future<void> addManualCustomFieldAndSync(
      String moduleId,
      CustomField field,
      ) async {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx == -1) return;
    final mod = modules[idx];

    modules[idx] = mod.copyWith(
      itemFields: [...mod.itemFields, field],
    );

    isApiSyncing.value = true;
    try {
      await _workflowApi.addCustomItemField(
        userId: currentUserId,
        moduleSlug: mod.apiModuleSlug,
        field: field,
      );
      Get.snackbar(
        'Item Field Saved',
        'Added "${field.label}" (${field.fieldType}) for ${mod.name}.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'API Sync Warning',
        'Added locally. API error: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApiSyncing.value = false;
    }
  }

  /// Evaluates a row-wise item `logic` rule (like Excel row formulas) on a single item row map.
  double? evaluateRowFormula(
      Map<String, dynamic> row,
      ItemFieldLogic? logic,
      ) {
    if (logic == null || logic.targetFields.isEmpty) return null;

    // Evaluate condition if present
    if (logic.condition != null) {
      final cond = logic.condition!;
      final rowCondVal = row[cond.field]?.toString().trim() ?? '';
      if (cond.operator == 'EQUALS') {
        if (rowCondVal != cond.value.toString().trim()) return null;
      } else if (cond.operator == 'IN') {
        final allowed = cond.value is List
            ? (cond.value as List).map((e) => e.toString().trim()).toSet()
            : cond.value
            .toString()
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet();
        if (!allowed.contains(rowCondVal)) return null;
      }
    }

    final nums = <double>[];
    for (final key in logic.targetFields) {
      final raw = row[key];
      final val =
      raw is num ? raw.toDouble() : double.tryParse(raw?.toString().trim() ?? '');
      if (val == null) return null;
      nums.add(val);
    }

    switch (logic.operation.toUpperCase()) {
      case 'MULTIPLY':
        return nums.fold(1.0, (a, b) => a! * b);
      case 'ADD':
        return nums.fold(0.0, (a, b) => a! + b);
      case 'SUBTRACT':
        return nums.skip(1).fold(nums.first, (a, b) => a! - b);
      case 'DIVIDE':
        return nums.skip(1).fold(nums.first, (a, b) => b == 0 ? 0.0 : a! / b);
      default:
        return null;
    }
  }
  /// Adds footer rule locally AND sends payload (schema + formula logic) to POST /AddCustomField
  Future<void> addFooterRuleAndSync(String moduleId, FooterRule rule) async {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx == -1) return;
    final mod = modules[idx];

    modules[idx] = mod.copyWith(footerRules: [...mod.footerRules, rule]);

    isApiSyncing.value = true;
    try {
      await _workflowApi.addCustomFooterField(
        userId: currentUserId,
        moduleSlug: mod.apiModuleSlug,
        rule: rule,
      );
      Get.snackbar(
        'Footer Field Saved',
        'Added "${rule.footerLabel}" (${rule.effectiveFormula}) to ${mod.name}.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'API Sync Warning',
        'Saved locally. API error: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApiSyncing.value = false;
    }
  }

  void removeFooterRule(String moduleId, String ruleId) {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx != -1) {
      modules[idx] = modules[idx].copyWith(
        footerRules: modules[idx].footerRules
            .where((r) => r.id != ruleId)
            .toList(),
      );
    }
  }

  Future<void> uploadOperationalSheet({
    required String moduleId,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    print(idx);
    if (idx == -1) return;
    final mod = modules[idx];

    isApiSyncing.value = true;
    try {
      // final parsed = _parseExcelBytes(fileBytes);
      // print(parsed);
      // final recordId = 'rec_${DateTime.now().millisecondsSinceEpoch}';
      //
      // final newRecord = UploadedSheetRecord(
      //   id: recordId,
      //   fileName: fileName,
      //   uploadedAt: DateTime.now(),
      //   rows: parsed.rows,
      // );
      //
      // print("newRecord ${newRecord}");
      // final updatedFields =
      // mod.itemFields.isEmpty ? parsed.fields : mod.itemFields;
      //
      // modules[idx] = mod.copyWith(
      //   itemFields: updatedFields,
      //   uploadedSheets: [newRecord, ...mod.uploadedSheets],
      // );
      //
      // viewingSheetRecordId.value = recordId;

      await _workflowApi.uploadExcelFile(
        userId: currentUserId,
        moduleName: mod.uploadExcelModuleName,
        level: 'items',
        fileName: fileName,
        fileBytes: fileBytes,
      );

      Get.snackbar(
        'Sheet Uploaded',
        '"$fileName" added to ${mod.name} ( rows).',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Uploaded Locally',
        'Sheet stored in list. Backend notice: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApiSyncing.value = false;
    }
  }

  Future<void> exportTransactionToExcel(
      WorkflowTransaction tx, {
        required WorkflowModule module,
      }) async {
    isApiSyncing.value = true;
    try {
      final companyId =
      tx.companyId.isNotEmpty ? tx.companyId : currentUserId;
      final isInvoiceModule = module.apiModuleSlug.contains('invoice');

      final items = isInvoiceModule
          ? await _workflowApi.fetchInvoiceItemsForExport(
        transactionId: tx.transactionId,
        companyId: companyId,
      )
          : await _workflowApi.fetchPurchaseOrderItemsForExport(
        transactionId: tx.transactionId,
        companyId: companyId,
      );

      await _writeItemsToExcelAndSave(
        items: items,
        fileName: isInvoiceModule
            ? '${tx.transactionId}_invoice_items.xlsx'
            : '${tx.transactionId}_items.xlsx',
        dialogTitle: isInvoiceModule
            ? 'Save Exported Invoice Excel'
            : 'Save Exported Excel File',
      );
    } catch (e) {
      Get.snackbar(
        'Export Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApiSyncing.value = false;
    }
  }

  Future<void> _writeItemsToExcelAndSave({
    required List<dynamic> items,
    required String fileName,
    required String dialogTitle,
  }) async {
    try {
      if (items.isEmpty) {
        Get.snackbar(
          'No Items Found',
          'No exportable line items were returned.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Create Excel workbook
      final workbook = xl.Excel.createExcel();

      final defaultSheetName =
          workbook.getDefaultSheet() ?? 'Sheet1';

      final sheet = workbook[defaultSheetName];

      // Collect ordered headers
      final headers = <String>[];

      for (final item in items) {
        for (final key in item.keys) {
          if (key != '_idx' && !headers.contains(key)) {
            headers.add(key);
          }
        }
      }

      // Add header row
      sheet.appendRow(
        headers.map((h) => xl.TextCellValue(h)).toList(),
      );

      // Add data rows
      for (final item in items) {
        final rowCells = headers.map<xl.CellValue>((key) {
          final val = item[key];

          if (val == null) {
            return xl.TextCellValue('');
          }

          if (val is int) {
            return xl.IntCellValue(val);
          }

          if (val is double) {
            return xl.DoubleCellValue(val);
          }

          final parsedNum =
          double.tryParse(val.toString().trim());

          if (parsedNum != null &&
              !val.toString().contains('-')) {
            return xl.DoubleCellValue(parsedNum);
          }

          return xl.TextCellValue(val.toString());
        }).toList();

        sheet.appendRow(rowCells);
      }

      // Encode Excel workbook
      final encodedBytes = workbook.encode();

      if (encodedBytes == null || encodedBytes.isEmpty) {
        throw Exception('Failed to encode Excel bytes.');
      }

      final fileBytes = Uint8List.fromList(encodedBytes);

      // Remove extension because FileSaver adds it
      final exportName = fileName.toLowerCase().endsWith('.xlsx')
          ? fileName.substring(0, fileName.length - 5)
          : fileName;

      // Download Excel file (Flutter Web)
      await FileSaver.instance.saveFile(
        name: exportName,
        bytes: fileBytes,
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );

      // Success notification
      Get.snackbar(
        'Excel Exported',
        'Successfully exported $fileName (${items.length} items).',
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      Get.snackbar(
        'Export Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> importExcelForTransaction({
    required WorkflowModule module,
    required WorkflowTransaction tx,
    required String fileName,
    required Uint8List fileBytes,
    Map<String, dynamic>? extraData,
  }) async {
    isApiSyncing.value = true;
    try {
      final slug = module.apiModuleSlug;
      final compact = module.uploadExcelModuleName;

      if (slug.contains('invoice')) {
        await _workflowApi.createInvoiceWithExcel(
          invoiceData: extraData ??
              {
                "transaction_id": tx.transactionId,
                "Total_cases": 0,
                "Total_kg": 0,
                "Total_amount": 0,
                "Total_charges": 0,
                "percent": 0,
              },
          fileName: fileName,
          fileBytes: fileBytes,
        );
        Get.snackbar(
          'Invoice Imported',
          'Uploaded "$fileName" for ${tx.transactionId}.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else if (slug.contains('delivery_challan') ||
          compact.contains('deliverychallan')) {
        await _workflowApi.createDeliveryChallanWithExcel(
          deliveryChallanData: extraData ??
              {
                "transaction_id": tx.transactionId,
                "TotalCases": 0,
                "TotalKg": 0,
              },
          fileName: fileName,
          fileBytes: fileBytes,
        );
        Get.snackbar(
          'Delivery Challan Imported',
          'Uploaded "$fileName" for ${tx.transactionId}.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        await _workflowApi.uploadExcelFile(
          userId: tx.companyId.isNotEmpty ? tx.companyId : currentUserId,
          moduleName: compact,
          level: 'items',
          fileName: fileName,
          fileBytes: fileBytes,
        );
        Get.snackbar(
          'Excel Imported',
          'Uploaded "$fileName" for ${tx.transactionId}.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      await loadTransactionsFromApi(silent: true);
    } catch (e) {
      Get.snackbar(
        'Import Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApiSyncing.value = false;
    }
  }

  /// Fetches full items + footer for a transaction row using the module's corresponding fetch API:
  /// - Invoice -> POST /GetInvoice
  /// - Purchase Order / Delivery Challan -> POST /purchase_order_import_fetch
  Future<void> viewTransactionDetails(
      WorkflowTransaction tx, {
        required WorkflowModule module,
      }) async {
    isFetchingDocumentDetails.value = true;
    try {
      final companyId =
      tx.companyId.isNotEmpty ? tx.companyId : currentUserId;
      final isInvoiceModule = module.apiModuleSlug.contains('invoice');

      final details = isInvoiceModule
          ? await _workflowApi.fetchInvoiceDetails(
        transactionId: tx.transactionId,
        companyId: companyId,
      )
          : await _workflowApi.fetchPurchaseOrderDetails(
        transactionId: tx.transactionId,
        companyId: companyId,
      );

      viewedApiDocument.value = details;
    } catch (e) {
      Get.snackbar(
        'View Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isFetchingDocumentDetails.value = false;
    }
  }



  double calculateFooterForRows(List<dynamic> rows, FooterRule rule) {
    if (rows.isEmpty) return 0.0;
    if (rule.operation == FooterMathOperation.count) {
      return rows.length.toDouble();
    }

    final values = <double>[];
    for (final row in rows) {
      final raw = row[rule.targetFieldKey];
      final parsed = raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString().trim() ?? '');
      if (parsed != null) {
        values.add(parsed);
      }
    }

    if (values.isEmpty) return 0.0;

    switch (rule.operation) {
      case FooterMathOperation.sum:
      case FooterMathOperation.customFormula:
        return values.fold(0.0, (prev, el) => prev + el);
      case FooterMathOperation.average:
        return values.fold(0.0, (prev, el) => prev + el) / values.length;
      case FooterMathOperation.min:
        return values.reduce((a, b) => a < b ? a : b);
      case FooterMathOperation.max:
        return values.reduce((a, b) => a > b ? a : b);
      case FooterMathOperation.count:
        return values.length.toDouble();
    }
  }
}
