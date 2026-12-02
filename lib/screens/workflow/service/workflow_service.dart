import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../model/workflow_model.dart';
import 'auth_service.dart';
class FetchedDocumentDetails {
  final String documentNumber;
  final String transactionId;
  final Map<String, dynamic> header;
  final List<dynamic> items;
  final Map<String, dynamic> footer;

  FetchedDocumentDetails({
    required this.documentNumber,
    required this.transactionId,
    required this.header,
    required this.items,
    required this.footer,
  });
}

class WorkflowApiService extends GetxService {
  static const String _workflowBaseUrl =
      'https://592bsyvgni.execute-api.ap-south-1.amazonaws.com';
  static const String _purchase_order_import =
      "https://n26t8ccdbg.execute-api.ap-south-1.amazonaws.com";
  static const String _poNumbersUrl =
      'https://8qzq15qc22.execute-api.ap-south-1.amazonaws.com/purchase_order_numbers';
  static const String _workflowStatusUrl =
      'https://lnn77se498.execute-api.ap-south-1.amazonaws.com/workflow_status';

  static const String _poImportFetchUrl =
      'https://n26t8ccdbg.execute-api.ap-south-1.amazonaws.com/purchase_order_import_fetch';
  static const String _createInvoiceUrl =
      'https://ef9voybcli.execute-api.ap-south-1.amazonaws.com/CreateInvoice';
  static const String _getInvoiceUrl =
      'https://ef9voybcli.execute-api.ap-south-1.amazonaws.com/GetInvoice';
  static const String _createDeliveryChallanUrl =
      'https://nncou5u1tk.execute-api.ap-south-1.amazonaws.com/create-delivery-challan';

  final AuthService _authService = Get.find<AuthService>();

  Future<dynamic> _authHeaders({bool jsonContent = true}) async {
    final token = await _authService.getToken();
    return {
      if (jsonContent) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// 1. Upload Excel to register custom item fields or upload sheets:
  /// POST https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/UploadExcel
  Future<dynamic> uploadExcelFile({
    required String userId, // e.g., "COMPANY-001"
    required String moduleName, // e.g., "deliverychallan"
    required String level, // "items"
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    try {
      final uri = Uri.parse(
        '$_purchase_order_import/purchase_order_import_post',
      );
      final request = http.MultipartRequest('POST', uri);
      print(uri);
      final token = await _authService.getToken();
      print(token);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // request.fields['user_id'] = userId;
      // request.fields['module'] = moduleName;
      // request.fields['level'] = level;

      request.files.add(
        http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
      );
      print(request.fields);

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      print("response haaaaa ${response}");
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'ok': true};
      } else {
        throw Exception(
          'UploadExcel failed (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e, stack) {
      print(e);
      print(stack);
      throw Exception('UploadExcel failed (${e})');
    }
  }

  Future<dynamic> uploadCustomExcelFile({
    required String userId, // e.g., "COMPANY-001"
    required String moduleName, // e.g., "deliverychallan"
    required String level, // "items"
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    try {
      final uri = Uri.parse(
        '$_workflowBaseUrl/UploadExcel',
      );

      final request = http.MultipartRequest('POST', uri);
      print(uri);
      final token = await _authService.getToken();
      print(token);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['user_id'] = userId;
      request.fields['module'] = moduleName;
      request.fields['level'] = level;

      request.files.add(
        http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
      );
      print("MY payllooo");
      print(request.fields);

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      print("response haaaaa ${response}");
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'ok': true};
      } else {
        throw Exception(
          'UploadExcel failed (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e, stack) {
      print(e);
      print(stack);
      throw Exception('UploadExcel failed (${e})');
    }
  }

  /// 2. Fetch all custom fields (items, header, footer):
  /// GET https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/CustomFields/{user_id}/{module}
  Future<dynamic> fetchCustomFields({
    required String userId, // e.g., "COMPANY-001"
    required String moduleSlug, // e.g., "purchase_order"
  }) async {
    final uri = Uri.parse('$_workflowBaseUrl/CustomFields/$userId/$moduleSlug');
    print(uri);
    final response = await http.get(uri);

    ///headers: await _authHeaders()

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Get CustomFields failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// 3. Add custom footer field with schema + formula logic:
  /// POST https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/AddCustomField
  /// Adds a custom item field (including row-wise Excel calculation `logic`):
  /// POST $_workflowBaseUrl/AddCustomField
  Future<dynamic> addCustomItemField({
    required String userId,
    required String moduleSlug,
    required CustomField field,
  }) async {
    final uri = Uri.parse('$_workflowBaseUrl/CustomFields');
    final payload = field.toAddCustomFieldPayload(
      userId: userId,
      moduleSlug: moduleSlug,
    );

    print("manual item ${payload}");

    final response = await http.post(
      uri,
      headers: await _authHeaders(jsonContent: true),
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty ? jsonDecode(response.body) : {'ok': true};
    } else {
      throw Exception(
          'AddCustomItemField failed (${response.statusCode}): ${response.body}');
    }
  }
  Future<dynamic> addCustomFooterField({
    required String userId,
    required String moduleSlug,
    required FooterRule rule,
  }) async {
    final uri = Uri.parse('$_workflowBaseUrl/CustomFields');
    final payload = rule.toAddCustomFieldPayload(
      userId: userId,
      moduleSlug: moduleSlug,
    );
    print(payload);
    print("url for footer ${uri}");
    final response = await http.post(
      uri,
      //  headers: await _authHeaders(jsonContent: true),
      body: jsonEncode(payload),
    );
    print("response hai2 ${response}");

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty
          ? jsonDecode(response.body)
          : {'ok': true};
    } else {
      throw Exception(
        'AddCustomField failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<List<WorkflowTransaction>> fetchPurchaseOrderNumbers({
    String? companyId,
  }) async {
    final uri = Uri.parse(_poNumbersUrl);
    final response = await http.get(uri);

    ///headers: await _authHeaders()

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      print("resmy ${decoded}");
      final rawList = decoded['data'] as List<dynamic>? ?? [];
      final all = rawList
          .whereType<dynamic>()
          .map((e) => WorkflowTransaction.fromJson(e))
          .toList();

      if (companyId != null && companyId.isNotEmpty) {
        return all.where((t) => t.companyId == companyId).toList();
      }
      return all;
    } else {
      throw Exception(
        'Fetch purchase_order_numbers failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// 5. Forward document to the next workflow module:
  /// POST https://lnn77se498.execute-api.ap-south-1.amazonaws.com/workflow_status
  Future<dynamic> forwardWorkflowStatus({
    required String companyId,
    required String transactionId,
    required String targetModuleSlug,
  }) async {
    final uri = Uri.parse(_workflowStatusUrl);
    final payload = {
      "company_id": companyId,
      "transaction_id": transactionId,
      "module": targetModuleSlug,
    };

    final response = await http.post(
      uri,
      // headers: await _authHeaders(jsonContent: true),
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty
          ? jsonDecode(response.body)
          : {'ok': true};
    } else {
      throw Exception(
        'Workflow status update failed (${response.statusCode}): ${response.body}',
      );
    }
  }
  Future<dynamic> createInvoiceWithExcel({
    required Map<String, dynamic> invoiceData,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    final uri = Uri.parse(_createInvoiceUrl);
    final request = http.MultipartRequest('POST', uri);

    final token = await _authService.getToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['invoice_data'] = jsonEncode(invoiceData);
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty ? jsonDecode(response.body) : {'ok': true};
    } else {
      throw Exception(
          'CreateInvoice failed (${response.statusCode}): ${response.body}');
    }
  }
  Future<dynamic> createDeliveryChallanWithExcel({
    required Map<String, dynamic> deliveryChallanData,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    final uri = Uri.parse(_createDeliveryChallanUrl);
    final request = http.MultipartRequest('POST', uri);

    final token = await _authService.getToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['deliverychallan_data'] = jsonEncode(deliveryChallanData);
    request.files.add(
      http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty
          ? jsonDecode(response.body)
          : {'ok': true};
    } else {
      throw Exception(
        'CreateDeliveryChallan failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<List<dynamic>> fetchPurchaseOrderItemsForExport({
    required String transactionId,
    required String companyId,
  }) async {
    // Pass parameters as GET query parameters
    final uri = Uri.parse(_poImportFetchUrl).replace(
      queryParameters: {
        'transaction_id': transactionId,
        'company_id': companyId,
      },
    );

    final response = await http.get(
      uri,
      headers: await _authHeaders(jsonContent: true),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid API response format.');
      }

      final dataList = decoded['data'] as List<dynamic>? ?? [];

      final extractedItems = <Map<String, dynamic>>[];

      for (final block in dataList) {
        if (block is! Map<String, dynamic>) continue;

        final poList = block['purchaseOrders'] as List<dynamic>? ?? [];

        // Match the requested transaction ID
        final matchingPOs = poList.where((po) {
          return po is Map<String, dynamic> &&
              po['transaction_id']?.toString() == transactionId;
        }).toList();

        // Use matching POs; fallback to all only if no match exists
        final targetPOs = matchingPOs.isNotEmpty
            ? matchingPOs
            : poList.whereType<Map<String, dynamic>>().toList();

        for (final po in targetPOs) {
          final items = po['items'] as List<dynamic>? ?? [];

          for (final rawItem in items) {
            if (rawItem is Map<String, dynamic>) {
              final cleaned = Map<String, dynamic>.from(rawItem)
                ..remove('_idx');

              extractedItems.add(cleaned);
            }
          }
        }
      }

      return extractedItems;
    } else {
      throw Exception(
        'Export fetch failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<List> fetchInvoiceItemsForExport({
    required String transactionId,
    required String companyId,
  }) async {
    final uri = Uri.parse(_getInvoiceUrl).replace(
      queryParameters: {
        'transaction_id': transactionId,
        'company_id': companyId,
      },
    );


    final response = await http.get(
      uri,
      headers: await _authHeaders(jsonContent: true),
     // body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      final data = decoded['data'];
      final extractedItems = <dynamic>[];

      if (data is Map<String, dynamic>) {
        final items = data['items'] as List<dynamic>? ?? [];
        for (final rawItem in items) {
          if (rawItem is Map<String, dynamic>) {
            final cleaned = Map<String, dynamic>.from(rawItem)..remove('_idx');
            extractedItems.add(cleaned);
          }
        }
      } else if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            final items = entry['items'] as List<dynamic>? ?? [];
            for (final rawItem in items) {
              if (rawItem is Map<String, dynamic>) {
                final cleaned = Map<String, dynamic>.from(rawItem)
                  ..remove('_idx');
                extractedItems.add(cleaned);
              }
            }
          }
        }
      }

      return extractedItems;
    } else {
      throw Exception(
        'GetInvoice failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<FetchedDocumentDetails> fetchPurchaseOrderDetails1({
    required String transactionId,
    required String companyId,
  }) async {
    // final uri = Uri.parse(_poImportFetchUrl);
    // final payload = {
    //   "transaction_id": transactionId,
    //   "company_id": companyId,
    // };

    final uri = Uri.parse(_poImportFetchUrl).replace(
      queryParameters: {
        'transaction_id': transactionId,
        'company_id': companyId,
      },
    );
    final response = await http.get(
      uri,
      headers: await _authHeaders(jsonContent: true),
     // body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      final dataList = decoded['data'] as List<dynamic>? ?? [];
      final extractedItems = <dynamic>[];
    Map<String, dynamic> mergedFooter = {};
    Map<String, dynamic> mergedHeader = {};
    String docNumber = transactionId;

    for (final block in dataList) {
    if (block is Map<String, dynamic>) {
      print("MYY ${block}");
    final poList = block['purchaseOrder'] as List<dynamic>? ?? [];
    final matchingPOs = poList
        .whereType<dynamic>()
        .where((po) => po['transaction_id'] == transactionId)
        .toList();

    final targetPOs = matchingPOs.isNotEmpty
    ? matchingPOs
        : poList.whereType<dynamic>().toList();

    for (final po in targetPOs) {
    if (po['_id'] != null) {
    docNumber = po['_id'].toString();
    }
    if (po['header'] is Map<String, dynamic>) {
    mergedHeader.addAll(po['header'] as Map<String, dynamic>);
    }
    if (po['footer'] is Map<String, dynamic>) {
    mergedFooter.addAll(po['footer'] as Map<String, dynamic>);
    }
    final items = po['items'] as List<dynamic>? ?? [];
    for (final rawItem in items) {
    if (rawItem is Map<String, dynamic>) {
    final cleaned = Map<String, dynamic>.from(rawItem)
    ..remove('_idx');
    extractedItems.add(cleaned);
    }
    }
    }
    }
    }

    return FetchedDocumentDetails(
    documentNumber: docNumber,
    transactionId: transactionId,
    header: mergedHeader,
    items: extractedItems,
    footer: mergedFooter,
    );
    } else {
      print(response.body);
    throw Exception(
    'Purchase order fetch failed (${response.statusCode}): ${response.body}');
    }
  }


  Future<FetchedDocumentDetails> fetchPurchaseOrderDetails({
    required String transactionId,
    required String companyId,
  }) async {
    final uri = Uri.parse(_poImportFetchUrl).replace(
      queryParameters: {
        'transaction_id': transactionId,
        'company_id': companyId,
      },
    );

    final response = await http.get(
      uri,
      headers: await _authHeaders(jsonContent: true),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);

      final dataList = decoded['data'] as List<dynamic>? ?? [];

      final extractedItems = <dynamic>[];

      Map<String, dynamic> mergedFooter = {};
      Map<String, dynamic> mergedHeader = {};

      String docNumber = transactionId;

      for (final block in dataList) {
        if (block is! Map) continue;

        print("MYY $block");

        // purchaseOrder is a MAP, not a List
        final purchaseOrder = block['purchaseOrder'];

        if (purchaseOrder is! Map) continue;

        final po = Map<String, dynamic>.from(purchaseOrder);

        // Match transaction ID
        if (po['transaction_id'] != transactionId) {
          continue;
        }

        // Document number
        if (po['_id'] != null) {
          docNumber = po['_id'].toString();
        }

        // Header
        if (po['header'] is Map) {
          mergedHeader.addAll(
            Map<String, dynamic>.from(po['header']),
          );
        }

        // Footer
        if (po['footer'] is Map) {
          mergedFooter.addAll(
            Map<String, dynamic>.from(po['footer']),
          );
        }

        // Items
        final items = block['items'] as List<dynamic>? ?? [];
        for (final rawItem in items) {
          if (rawItem is Map<String, dynamic>) {
            final cleaned = Map<String, dynamic>.from(rawItem)
              ..remove('_idx');
            extractedItems.add(cleaned);
          }
        }
        print("itemsssss ${items}");
        // for (final rawItem in items) {
        //   if (rawItem is Map) {
        //     final cleaned = Map<String, dynamic>.from(rawItem)
        //       ..remove('_idx');
        //
        //     extractedItems.add(cleaned);
        //   }
        // }
      }

      return FetchedDocumentDetails(
        documentNumber: docNumber,
        transactionId: transactionId,
        header: mergedHeader,
        items: extractedItems,
        footer: mergedFooter,
      );
    } else {
      print(response.body);

      throw Exception(
        'Purchase order fetch failed '
            '(${response.statusCode}): ${response.body}',
      );
    }
  }


  /// 9. Fetch full Invoice details (items + footer + header):
  /// POST https://ef9voybcli.execute-api.ap-south-1.amazonaws.com/GetInvoice
  Future<FetchedDocumentDetails> fetchInvoiceDetails({
    required String transactionId,
    required String companyId,
  }) async {
    // final uri = Uri.parse(_getInvoiceUrl);
    // final payload = {
    //   "company_id": companyId,
    //   "transaction_id": transactionId,
    // };

    final uri = Uri.parse(_getInvoiceUrl).replace(
      queryParameters: {
        'transaction_id': transactionId,
        'company_id': companyId,
      },
    );
    final response = await http.get(
      uri,
      headers: await _authHeaders(jsonContent: true),
     // body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      final data = decoded['data'];
      final extractedItems = <dynamic>[];
    Map<String, dynamic> footerMap = {};
    Map<String, dynamic> headerMap = {};
    String invoiceNo = transactionId;

    void parseEntry(Map<String, dynamic> entry) {
    if (entry['invoice_number'] != null) {
    invoiceNo = entry['invoice_number'].toString();
    }
    if (entry['header'] is Map<String, dynamic>) {
    headerMap.addAll(entry['header'] as Map<String, dynamic>);
    }
    if (entry['footer'] is Map<String, dynamic>) {
    footerMap.addAll(entry['footer'] as Map<String, dynamic>);
    }
    final items = entry['items'] as List<dynamic>? ?? [];
    for (final rawItem in items) {
    if (rawItem is Map<String, dynamic>) {
    final cleaned = Map<String, dynamic>.from(rawItem)..remove('_idx');
    extractedItems.add(cleaned);
    }
    }
    }

    if (data is Map<String, dynamic>) {
    parseEntry(data);
    } else if (data is List) {
    for (final entry in data) {
    if (entry is Map<String, dynamic>) {
    parseEntry(entry);
    }
    }
    }

    return FetchedDocumentDetails(
    documentNumber: invoiceNo,
    transactionId: transactionId,
    header: headerMap,
    items: extractedItems,
    footer: footerMap,
    );
    } else {
    throw Exception(
    'GetInvoice failed (${response.statusCode}): ${response.body}');
    }
  }



}
