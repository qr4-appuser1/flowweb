import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;



class DynamicPayloadApp extends StatelessWidget {
  const DynamicPayloadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Payload Testing Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Indigo
          brightness: Brightness.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),
      home: const PayloadDashboardScreen(),
    );
  }
}

// Module Enum
enum ModuleType {
  none,
  po,
  payment,
  invoice,
  receipt,
}

extension ModuleTypeExtension on ModuleType {
  String get displayName {
    switch (this) {
      case ModuleType.po:
        return 'Purchase Order (PO)';
      case ModuleType.payment:
        return 'Payment Processing';
      case ModuleType.invoice:
        return 'Invoice Generator';
      case ModuleType.receipt:
        return 'Receipt';
      case ModuleType.none:
      default:
        return 'Select a Module';
    }
  }

  String? get apiUrl {
    switch (this) {
      case ModuleType.po:
        return 'https://6nbm6cup9j.execute-api.ap-south-1.amazonaws.com/purchase-order';
      case ModuleType.payment:
        return 'https://4w8bbg8ggi.execute-api.ap-south-1.amazonaws.com/payment';
      case ModuleType.invoice:
        return 'https://ef9voybcli.execute-api.ap-south-1.amazonaws.com/CreateInvoice';
      case ModuleType.receipt:
        return 'https://ug78uxwtzk.execute-api.ap-south-1.amazonaws.com/receipt';
      default:
        return null;
    }
  }
}

class PayloadDashboardScreen extends StatefulWidget {
  const PayloadDashboardScreen({super.key});

  @override
  State<PayloadDashboardScreen> createState() => _PayloadDashboardScreenState();
}

class _PayloadDashboardScreenState extends State<PayloadDashboardScreen> {
  ModuleType _selectedModule = ModuleType.none;
  bool _isRawJsonMode = true;
  bool _isLoading = false;

  // Controllers for Raw JSON
  final TextEditingController _rawJsonController = TextEditingController();

  // Controllers for Dynamic Form Fields
  final Map<String, TextEditingController> _formControllers = {};

  // Response States
  dynamic _responseData;
  bool? _isSuccess;
  String? _errorMessage;
  int _responseTimeMs = 0;

  @override
  void dispose() {
    _rawJsonController.dispose();
    _clearFormControllers();
    super.dispose();
  }

  void _clearFormControllers() {
    for (var controller in _formControllers.values) {
      controller.dispose();
    }
    _formControllers.clear();
  }

  // Exact payloads provided for PO and Payment
  Map<String, dynamic> _getSamplePayload(ModuleType module) {
    switch (module) {
      case ModuleType.po:
        return {
          "company_id": "COMPANY-001",
          "module": "purchase_order",
          "userId": "USER-001",
          "purchase_order_no": "PO-2026-001",
          "vendor_code": "SUP-001",
          "purchase_request_no": "PR-001",
          "godown_no": "WH-001",
          "po_date": "2026-08-10",
          "po_status": "DRAFT",
          "customFields": {
            "gst Number": "1234er",
            "transport Name": "rutvik",
            "vehicle Number": "MH47AZ000"
          },
          "items": [
            {
              "itemId": "ITEM-001",
              "itemName": "Tea",
              "orderedQuantity": 500,
              "unitId": "UNIT-KG",
              "rate": 100.234,
              "taxId": "TAX-001"
            }
          ],
          "taxPercentage": 5
        };
      case ModuleType.payment:
        return {
          "company_id": "COMPANY-001",
          "module": "payment",
          "userId": "USER-001",
          "payment_no": "PAY-2026-001",
          "purchase_order_no": "PO-2026-001",
          "vendor_code": "SUP-001",
          "paid_date": "2026-08-10",
          "payment_type": "BANK_TRANSFER",
          "paid_amount": 10000,
          "payment_status": "PAID",
          "utr_no": "UTR123456",
          "payment_remark": "First payment",
          "items": [
            {
              "itemId": "ITEM-001",
              "itemName": "Tea",
              "paidQuantity": 50,
              "unitId": "UNIT-KG",
              "rate": 100
            }
          ],
          "customFields": {
            "gst Number": "1234er",
            "transport Name": "rutvik",
            "vehicle Number": "MH47AZ000"
          }
        };
      case ModuleType.invoice:
        return {
          "company_id": "COMPANY-001",
          "module":"invoice",

          "invoiceNumber": "INV-2026-001",
          "invoiceType": "SALES",

          "customerId": "CUS-001",
          "salesOrderId": "SO-001",
          "deliveryId": "DEL-001",

          "invoiceDate": "2026-08-10",
          "dueDate": "2026-09-09",

          "customFields":{
            "gst Number":"1234er",
            "transport Name":"rutvik",
            "vehicle Number":"MH47AZ000"
          },

          "items": [
            {
              "itemId": "ITEM-FG-001",
              "itemName": "Finished Tea",
              "quantity": 500,
              "unitId": "UNIT-KG",
              "rate": 100.234,
              "discount": 0,
              "taxId": "TAX-001",
              "taxRate": 5.3,
              "taxAmount": 2500,
              "amount": 50000,
              "totalAmount": 52500
            }
          ],

          "subTotal": 50000,
          "discountAmount": 0,
          "taxAmount": 2500,
          "roundOff": 0,
          "grandTotal": 52500,

          "currency": "INR",

          "paymentTerms": {
            "creditDays": 30,
            "dueDate": "2026-09-09"
          },

          "paymentStatus": "PARTIALLY_PAID",
          "paidAmount": 20000,
          "remainingAmount": 32500,

          "status": "POSTED",

          "billingAddress": {
            "address": "Customer Address",
            "city": "Mumbai",
            "state": "Maharashtra",
            "country": "India",
            "pincode": "400001"
          },

          "shippingAddress": {
            "address": "Warehouse Delivery Address",
            "city": "Mumbai",
            "state": "Maharashtra",
            "country": "India",
            "pincode": "400001"
          },

          "createdBy": "USR-001",
          "createdAt": "2026-08-10T10:00:00Z",
          "updatedAt": "2026-08-10T10:30:00Z"
        };
      case ModuleType.receipt:
        return {

          "company_id": "COMPANY-001",
          "module": "receipt",
          "receiptNumber": "REC-2026-001",
          "receiptType": "PAYMENT_RECEIPT",
          "customerId": "CUS-001",

          "invoiceAllocations": [
            {
              "invoiceId": "INV-2026-001",
              "invoiceNumber": "INV-2026-001",
              "allocatedAmount": 10000
            }
          ],

          "receiptDate": "2026-08-10",
          "amount": 10000,
          "currency": "INR",
          "paymentMethod": "BANK_TRANSFER",
          "status": "COMPLETED",
          "createdBy": "USER-001",

          "paymentDetails": {
            "paymentReference": "UTR123456",
            "paymentDate": "2026-08-10",
            "bankName": "HDFC Bank"
          },

          "customFields": {
            "gst Number": "1234er",
            "transport Name": "rutvik",
            "vehicle Number": "MH47AZ000"
          }
        };
      case ModuleType.none:
        return {};
    }
  }

  void _onModuleChanged(ModuleType? newModule) {
    if (newModule == null || newModule == _selectedModule) return;

    setState(() {
      _selectedModule = newModule;
      _responseData = null;
      _isSuccess = null;
      _errorMessage = null;

      _clearFormControllers();

      if (newModule != ModuleType.none) {
        final samplePayload = _getSamplePayload(newModule);
        _rawJsonController.text =
            const JsonEncoder.withIndent('  ').convert(samplePayload);

        samplePayload.forEach((key, value) {
          // If value is a Map or List, encode it as a string representation for form fields or keep raw
          if (value is Map || value is List) {
            _formControllers[key] = TextEditingController(
              text: jsonEncode(value),
            );
          } else {
            _formControllers[key] = TextEditingController(
              text: value.toString(),
            );
          }
        });
      }
    });
  }

  void _submitPayload() async {
    if (_selectedModule == ModuleType.none) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a module first!')),
      );
      return;
    }

    Map<String, dynamic> payloadToSubmit = {};

    if (_isRawJsonMode) {
      try {
        payloadToSubmit = jsonDecode(_rawJsonController.text);
      } catch (e) {
        setState(() {
          _isSuccess = false;
          _errorMessage = "Invalid JSON Format: ${e.toString()}";
          _responseData = null;
        });
        return;
      }
    } else {
      _formControllers.forEach((key, controller) {
        String textVal = controller.text;
        // Try parsing nested JSON objects/lists back if they look like it
        if ((textVal.startsWith('{') && textVal.endsWith('}')) ||
            (textVal.startsWith('[') && textVal.endsWith(']'))) {
          try {
            payloadToSubmit[key] = jsonDecode(textVal);
            return;
          } catch (_) {}
        }

        // Try number parsing
        if (num.tryParse(textVal) != null) {
          payloadToSubmit[key] = num.parse(textVal);
        } else {
          payloadToSubmit[key] = textVal;
        }
      });
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final stopwatch = Stopwatch()..start();

    try {
      final apiUrl = _selectedModule.apiUrl;

      if (apiUrl == null) {
        // Fallback simulation if endpoint not mapped yet
        await Future.delayed(const Duration(milliseconds: 600));
        stopwatch.stop();
        setState(() {
          _isLoading = false;
          _responseTimeMs = stopwatch.elapsedMilliseconds;
          _isSuccess = true;
          _responseData = {
            "status": 200,
            "message": "Simulated success response",
            "data": payloadToSubmit
          };
        });
        return;
      }

      // Real HTTP POST Request to AWS API Gateway
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payloadToSubmit),
      );

      stopwatch.stop();

      setState(() {
        _isLoading = false;
        _responseTimeMs = stopwatch.elapsedMilliseconds;
        _isSuccess = response.statusCode >= 200 && response.statusCode < 300;

        try {
          _responseData = jsonDecode(response.body);
        } catch (_) {
          _responseData = {"raw_response": response.body};
        }

        if (!_isSuccess!) {
          _errorMessage = "Server responded with status code: ${response.statusCode}";
        }
      });
    } catch (e) {
      stopwatch.stop();
      setState(() {
        _isLoading = false;
        _responseTimeMs = stopwatch.elapsedMilliseconds;
        _isSuccess = false;
        _errorMessage = "Network Error / CORS Block: ${e.toString()}";
        _responseData = {
          "error": true,
          "details": e.toString(),
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'API Payload Testing Studio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _onModuleChanged(_selectedModule),
            tooltip: 'Reset Payload',
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildModuleSelectorCard(),
                const SizedBox(height: 20),
                if (_selectedModule != ModuleType.none) ...[
                  _buildPayloadInputCard(),
                  const SizedBox(height: 20),
                ],
                if (_responseData != null || _errorMessage != null)
                  _buildResponseCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleSelectorCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select Target Module",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ModuleType>(
              value: _selectedModule,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.dashboard_outlined),
                labelText: 'Module Name',
              ),
              items: ModuleType.values.map((ModuleType module) {
                return DropdownMenuItem<ModuleType>(
                  value: module,
                  child: Text(module.displayName),
                );
              }).toList(),
              onChanged: _onModuleChanged,
            ),
            if (_selectedModule.apiUrl != null) ...[
              const SizedBox(height: 8),
              Text(
                "Endpoint: ${_selectedModule.apiUrl}",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontFamily: 'monospace'),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildPayloadInputCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Configure Payload (${_selectedModule.displayName})",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    const Text("Form", style: TextStyle(fontSize: 12)),
                    Switch(
                      value: _isRawJsonMode,
                      onChanged: (val) {
                        setState(() {
                          _isRawJsonMode = val;
                          // Sync text when switching back
                          if (!_isRawJsonMode) {
                            try {
                              Map<String, dynamic> decoded = jsonDecode(_rawJsonController.text);
                              _clearFormControllers();
                              decoded.forEach((key, value) {
                                if (value is Map || value is List) {
                                  _formControllers[key] = TextEditingController(text: jsonEncode(value));
                                } else {
                                  _formControllers[key] = TextEditingController(text: value.toString());
                                }
                              });
                            } catch (_) {}
                          }
                        });
                      },
                    ),
                    const Text("Raw JSON", style: TextStyle(fontSize: 12)),
                  ],
                )
              ],
            ),
            const Divider(height: 24),
            _isRawJsonMode ? _buildRawJsonEditor() : _buildDynamicFormFields(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _submitPayload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _isLoading ? 'Sending to AWS API...' : 'Submit Payload',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRawJsonEditor() {
    return TextField(
      controller: _rawJsonController,
      maxLines: 12,
      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
      decoration: const InputDecoration(
        hintText: 'Enter RAW JSON Payload here...',
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildDynamicFormFields() {
    return Column(
      children: _formControllers.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: TextField(
            controller: entry.value,
            maxLines: entry.value.text.contains('\n') || entry.value.text.length > 50 ? 3 : 1,
            decoration: InputDecoration(
              labelText: entry.key.toUpperCase(),
              prefixIcon: const Icon(Icons.code_rounded, size: 20),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildResponseCard() {
    final bool success = _isSuccess ?? false;
    final color = success ? Colors.green.shade700 : Colors.red.shade700;
    final bgColor = success ? Colors.green.shade50 : Colors.red.shade50;

    String prettyJson = "";
    try {
      prettyJson = const JsonEncoder.withIndent('  ').convert(_responseData);
    } catch (_) {
      prettyJson = _responseData.toString();
    }

    return Card(
      elevation: 2,
      color: bgColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  success ? Icons.check_circle : Icons.error,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  success ? "API Response Received (Success)" : "API Request Failed",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text('${_responseTimeMs}ms'),
                  backgroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                )
              ],
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.w500),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              "Response Payload:",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                prettyJson,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Color(0xFF4EC9B0),
                  fontSize: 13,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}