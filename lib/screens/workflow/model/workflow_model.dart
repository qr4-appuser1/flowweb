enum FooterMathOperation { sum, average, count, min, max, customFormula }

class CustomField {
  final String id;
  final String label;
  final String key;
  final String fieldType; // "str" or "num"
  final int displayOrder;
  final bool required;
  final ItemFieldLogic? logic;

  CustomField({
    required this.id,
    required this.label,
    required this.key,
    this.fieldType = 'str',
    this.displayOrder = 1,
    this.required = true,
    this.logic,
  });

  bool get isNumeric => fieldType == 'num' || fieldType == 'number';
  Map<String, dynamic> toAddCustomFieldPayload({
    required String userId,
    required String moduleSlug,
  }) {
    return {
      'user_id': userId,
      'module': moduleSlug,
      'level': 'items',
      'field_name': label,
      'type': fieldType,
      'display_order': displayOrder,
      'required': required,
      if (logic != null) 'logic': logic!.toJson(),
    };
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'key': key,
    'type': fieldType,
    'display_order': displayOrder,
    'required': required,
    if (logic != null) 'logic': logic!.toJson(),
  };
}

class FooterRule {
  final String id;
  final String footerLabel;
  final String targetFieldKey;
  final FooterMathOperation operation;
  final String? customExpression;
  final String fieldType;
  final int displayOrder;
  final bool required;

  FooterRule({
    required this.id,
    required this.footerLabel,
    required this.targetFieldKey,
    required this.operation,
    this.customExpression,
    this.fieldType = 'num',
    this.displayOrder = 1,
    this.required = true,
  });

  String get effectiveFormula =>
      (customExpression != null && customExpression!.trim().isNotEmpty)
          ? customExpression!.trim()
          : '${operation.name.toUpperCase()}($targetFieldKey)';

  Map<String, dynamic> toAddCustomFieldPayload({
    required String userId,
    required String moduleSlug,
  }) {
    return {
      "user_id": userId,
      "module": moduleSlug,
      "level": "footer",
      "field_name": footerLabel,
      "type": fieldType,
      "display_order": displayOrder,
      "required": required,
      "logic": {
       // "operation": operation.name.toUpperCase(),
        "operation": 'FORMULA',
        "target_field": targetFieldKey,
        "formula": effectiveFormula,
      },
    };
  }
}

/// Represents a transaction/document returned by /purchase_order_numbers
class WorkflowTransaction {
  final String id; // e.g., "PO-COMPANY-001-2026-001"
  final String companyId; // e.g., "COMPANY-001"
  final String userId; // e.g., "USER-001"
  final String transactionId; // e.g., "TXN-COMPANY-001-2026-001"
  final List<String> modules; // e.g., ["purchase_order", "invoice"]

  WorkflowTransaction({
    required this.id,
    required this.companyId,
    required this.userId,
    required this.transactionId,
    required this.modules,
  });

  factory WorkflowTransaction.fromJson(Map<String, dynamic> json) {
    final rawModules = json['module'];
    final parsedModules = <String>[];
    if (rawModules is List) {
      for (final m in rawModules) {
        parsedModules.add(m.toString().trim().toLowerCase());
      }
    } else if (rawModules is String && rawModules.isNotEmpty) {
      parsedModules.add(rawModules.trim().toLowerCase());
    }

    return WorkflowTransaction(
      id: (json['_id'] ?? '').toString(),
      companyId: (json['company_id'] ?? '').toString(),
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      transactionId: (json['transaction_id'] ?? '').toString(),
      modules: parsedModules,
    );
  }
}

class UploadedSheetRecord {
  final String id;
  final String fileName;
  final DateTime uploadedAt;
  final List<dynamic> rows;

  UploadedSheetRecord({
    required this.id,
    required this.fileName,
    required this.uploadedAt,
    required this.rows,
  });
}

class WorkflowModule {
  final String id;
  final String name;
  final List<CustomField> itemFields;
  final Map<String, dynamic> headerSchema;
  final List<FooterRule> footerRules;
  final List<UploadedSheetRecord> uploadedSheets;

  WorkflowModule({
    required this.id,
    required this.name,
    this.itemFields = const [],
    this.headerSchema = const {},
    this.footerRules = const [],
    this.uploadedSheets = const [],
  });

  /// Lowercase alphanumeric without spaces for /UploadExcel (e.g., "deliverychallan")
  String get uploadExcelModuleName =>
      name.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  /// Lowercase underscore slug matching backend `module` array (e.g., "purchase_order", "invoice")
  String get apiModuleSlug => name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');

  WorkflowModule copyWith({
    String? name,
    List<CustomField>? itemFields,
    Map<String, dynamic>? headerSchema,
    List<FooterRule>? footerRules,
    List<UploadedSheetRecord>? uploadedSheets,
  }) {
    return WorkflowModule(
      id: id,
      name: name ?? this.name,
      itemFields: itemFields ?? this.itemFields,
      headerSchema: headerSchema ?? this.headerSchema,
      footerRules: footerRules ?? this.footerRules,
      uploadedSheets: uploadedSheets ?? this.uploadedSheets,
    );
  }
}

class ItemCondition {
  final String field;
  final String operator; // "EQUALS" or "IN"
  final dynamic value; // String or List<String>

  ItemCondition({
    required this.field,
    required this.operator,
    required this.value,
  });

  Map<String, dynamic> toJson() => {
    'field': field,
    'operator': operator,
    'value': value,
  };
}

class ItemFieldLogic {
  final String operation; // "MULTIPLY", "ADD", "SUBTRACT", "DIVIDE"
  final List<String> targetFields;
  final ItemCondition? condition;

  ItemFieldLogic({
    required this.operation,
    required this.targetFields,
    this.condition,
  });

  String get summaryText {
    final targets = targetFields.join(' × ');
    if (condition == null) {
      return '$operation($targets)';
    }
    final condVal = condition!.value is List
        ? '[${(condition!.value as List).join(', ')}]'
        : '${condition!.value}';
    return '$operation($targets) when ${condition!.field} ${condition!.operator} $condVal';
  }

  Map<String, dynamic> toJson() => {
    'operation': operation,
    'target_fields': targetFields,
    if (condition != null) 'condition': condition!.toJson(),
  };
}