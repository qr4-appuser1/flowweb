import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flowweb/screens/widget/po_controller_host.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart'as fp;
//
class DynamicWorkflowApp1 extends StatelessWidget {
  const DynamicWorkflowApp1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: WorkflowShellThree(),
    );
  }
}

class WorkflowShellThree extends StatefulWidget {
  const WorkflowShellThree({super.key});

  @override
  State<WorkflowShellThree> createState() => _WorkflowShellThreeState();
}

class _WorkflowShellThreeState extends State<WorkflowShellThree> {
  bool _isLoadingPoDocuments = false;
  String? _poDocumentsError;
  bool _isSubmitting = false;
  bool isRequired = false;
  bool _isUploadingExcel = false;
  // Workflow Stages Navigation
  final List<dynamic> _stages = [
  {'title': 'Purchase Order (PO)', 'icon': Icons.assignment_rounded, 'key': 'PO', 'color': 0xFF3B82F6},
  {'title': 'Invoice', 'icon': Icons.receipt_long_rounded, 'key': 'INV', 'color': 0xFF8B5CF6},
  {'title': 'Delivery Challan', 'icon': Icons.local_shipping_rounded, 'key': 'DC', 'color': 0xFFF59E0B},
  {'title': 'Unloading Log', 'icon': Icons.inventory_2_rounded, 'key': 'UL', 'color': 0xFF10B981},
  ];

  String? _selectedStageKey; // Null initially for Overview Dashboard
  bool _isPoConfigured = false;

  final Map<String, List<dynamic>> _stageDocuments = {
    'PO': [],
    'INV': [],
    'DC': [],
    'UL': [],
  };
  // Central Mock Document Data Map with rich attributes for tabular inspection
  // final Map<String, List<dynamic>> _stageDocuments = {
  // 'PO': [
  // {
  // 'id': 'PO-2026-801',
  // 'vendor': 'Acme Logistics Corp',
  // 'company_id': 'COMPANY-002',
  // 'user_id': 'USER-002',
  // 'amount': '\$12,450.00',
  // 'status': 'Approved',
  // 'date': '2026-11-01',
  // 'items': [
  // {'sku': 'SKU-001', 'name': 'Industrial Steel Rods', 'qty': '150 pcs', 'price': '\$45.00'},
  // {'sku': 'SKU-002', 'name': 'Heavy Duty Bolts (Box)', 'qty': '50 boxes', 'price': '\$100.00'},
  // ]
  // },
  // {
  // 'id': 'PO-2026-802',
  // 'vendor': 'Global Supply Co',
  // 'company_id': 'COMPANY-002',
  // 'user_id': 'USER-002',
  // 'amount': '\$8,300.00',
  // 'status': 'Draft',
  // 'date': '2026-11-02',
  // 'items': [
  // {'sku': 'SKU-005', 'name': 'Copper Wiring Spools', 'qty': '20 units', 'price': '\$415.00'},
  // ]
  // },
  // ],
  // 'INV': [],
  // 'DC': [],
  // 'UL': [],
  // };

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

  Future<void> _fetchPoDocuments() async {
    if (!mounted) return;

    setState(() {
      _isLoadingPoDocuments = true;
      _poDocumentsError = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://8qzq15qc22.execute-api.ap-south-1.amazonaws.com/purchase_order_numbers',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }

      final Map<String, dynamic> result = jsonDecode(response.body);

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Unable to fetch PO documents');
      }

      final List<dynamic> data = result['data'] ?? [];

      final List<Map<String, dynamic>> poDocs = [];
      final List<Map<String, dynamic>> invDocs = [];

      for (final item in data) {
        if (item is! Map) continue;

        final String compositeId = item['_id']?.toString() ?? '';
        final List<String> idParts = compositeId.split('#');

        final doc = <String, dynamic>{
          'id': item['poNumber']?.toString() ?? '',
          'record_id': compositeId,
          'module': item['module'],
          'vendor': '-',
          'company_id': idParts.length > 1 ? idParts[1] : '-',
          'user_id': '-',
          'amount': '-',
          'status': 'Fetched',
          'date': '-',
          'items': [],
        };

        final String? moduleValue =
        item['module']?.toString().trim().toLowerCase();

        if (moduleValue == null || moduleValue.isEmpty) {
          // "module" key not present => PO section
          poDocs.add(doc);
        } else if (moduleValue == 'invoice') {
          // "module": "invoice" => Invoice section
          invDocs.add(doc);
        }
      }

      if (!mounted) return;

      setState(() {
        _stageDocuments['PO'] = poDocs;
        _stageDocuments['INV'] = invDocs;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _poDocumentsError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPoDocuments = false;
        });
      }
    }
  }
  // Future<void> _fetchPoDocuments() async {
  //   if (!mounted) return;
  //
  //   setState(() {
  //     _isLoadingPoDocuments = true;
  //     _poDocumentsError = null;
  //   });
  //
  //   try {
  //     final response = await http.get(
  //       Uri.parse(
  //         'https://8qzq15qc22.execute-api.ap-south-1.amazonaws.com/purchase_order_numbers',
  //       ),
  //     );
  //
  //     if (response.statusCode != 200) {
  //       throw Exception('HTTP ${response.statusCode}: ${response.body}');
  //     }
  //
  //     final Map<String, dynamic> result =
  //     jsonDecode(response.body);
  //
  //     if (result['success'] != true) {
  //       throw Exception(result['message'] ?? 'Unable to fetch PO documents');
  //     }
  //
  //     final List<dynamic> data = result['data'] ?? [];
  //
  //     final List<Map<String, dynamic>> documents = data.map((item) {
  //       final String compositeId = item['_id']?.toString() ?? '';
  //       final List<String> idParts = compositeId.split('#');
  //
  //       return <String, dynamic>{
  //         'id': item['poNumber']?.toString() ?? '',
  //         'record_id': compositeId,
  //         'vendor': '-',
  //         'company_id': idParts.length > 1 ? idParts[1] : '-',
  //         'user_id': '-',
  //         'amount': '-',
  //         'status': 'Fetched',
  //         'date': '-',
  //         'items': [],
  //       };
  //     }).toList();
  //
  //     if (!mounted) return;
  //
  //     setState(() {
  //       _stageDocuments['PO'] = documents;
  //     });
  //   } catch (e) {
  //     if (!mounted) return;
  //
  //     setState(() {
  //       _poDocumentsError = e.toString();
  //     });
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _isLoadingPoDocuments = false;
  //       });
  //     }
  //   }
  // }

  @override
  void initState() {
    super.initState();
    _fetchPoDocuments();

  } // 1. Initial Setup Modal
  void _openInitialSetupModal() {
    final fieldNameController = TextEditingController();
    String fieldType = 'str';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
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
                  const Text('Initial Configuration & Headers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Text('Declare required custom fields before processing import batches.', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: const BorderSide(color: Color(0xFF3B82F6)),
                ),

                onPressed: _isUploadingExcel
                    ? null
                    : () async {
                  // Pick Excel or CSV file
                  final pickedFiles = await fp.FilePicker.pickFiles(
                    type: fp.FileType.custom,
                    allowedExtensions: ['xlsx', 'xls', 'csv'],
                  );

                  // Version 13 returns List<PlatformFile> directly
                  if (pickedFiles.isEmpty) return;

                  final file = pickedFiles.first;

                  setState(() {
                    _isUploadingExcel = true;
                  });

                  try {
                    // Read file bytes (Flutter Web compatible)
                    final Uint8List fileBytes =
                    await file.readAsBytes();

                    if (fileBytes.isEmpty) {
                      throw Exception('Selected file is empty.');
                    }

                    final uri = Uri.parse(
                      'https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/UploadExcel',
                    );

                    final request = http.MultipartRequest(
                      'POST',
                      uri,
                    );

                    request.fields['module'] = 'purchase_order';
                    request.fields['user_id'] = 'COMPANY-002';
                    request.fields['level'] = 'items';

                    // Attach Excel/CSV file
                    request.files.add(
                      http.MultipartFile.fromBytes(
                        'file',
                        fileBytes,
                        filename: file.name,
                      ),
                    );

                    // Send API request
                    final streamedResponse = await request.send();

                    final response =
                    await http.Response.fromStream(streamedResponse);

                    if (!mounted) return;

                    if (response.statusCode == 200 ||
                        response.statusCode == 201) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Excel Template Uploaded successfully!',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Upload failed: ${response.body}',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Upload error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isUploadingExcel = false;
                      });
                    }
                  }
                },

                icon: _isUploadingExcel
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF3B82F6),
                  ),
                )
                    : const Icon(
                  Icons.upload_file_rounded,
                  color: Color(0xFF3B82F6),
                ),

                label: Text(
                  _isUploadingExcel
                      ? 'Uploading Excel...'
                      : 'Upload Item Fields Excel Template',
                  style: const TextStyle(
                    color: Color(0xFF3B82F6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Active Custom Headers:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _customHeaders.map((h) => Chip(
                  label: Text(
                    '${h['field_name']} (${h['type']})${h['required'] == true ? ' *' : ''}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: const Color(0xFFEFF6FF),
                  labelStyle: const TextStyle(color: Color(0xFF1D4ED8)),
                )).toList(),
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: fieldNameController,
                          decoration: InputDecoration(
                            labelText: 'New Header Field',
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: fieldType,
                        items: const [
                          DropdownMenuItem(value: 'str', child: Text('Text')),
                          DropdownMenuItem(value: 'int', child: Text('Number')),
                          DropdownMenuItem(value: 'bool', child: Text('Boolean')), // Added Boolean type
                        ],
                        onChanged: (val) => setModalState(() => fieldType = val!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Required Checkbox Toggle
                      Row(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: isRequired,
                              onChanged: (val) => setModalState(() => isRequired = val ?? false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text('Is Required Field', style: TextStyle(fontSize: 13, color: Colors.black87)),
                        ],
                      ),
                      // Submit Button (with loading indicator)
                      _isSubmitting
                          ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                          : IconButton(
                        icon: const Icon(Icons.add_circle_rounded, color: Color(0xFF3B82F6), size: 32),
                        onPressed: () async {
                          if (fieldNameController.text.trim().isNotEmpty) {
                            final newFieldPayload = {
                              "user_id": "COMPANY-002",
                              "module": "purchase_order",
                              "level": "header",
                              "field_name": fieldNameController.text.trim(),
                              "type": fieldType,
                              "display_order": _customHeaders.length + 1,
                              "required": isRequired, // Uses dynamic toggle state
                            };
                            print(newFieldPayload);

                            setModalState(() => _isSubmitting = true);

                            try {
                              final response = await http.post(
                                Uri.parse('https://592bsyvgni.execute-api.ap-south-1.amazonaws.com/CustomFields'),
                                //headers: {'Content-Type': 'application/json'},
                               // body: newFieldPayload
                               body: jsonEncode(newFieldPayload),
                              );
                              print(response.body);

                              if (response.statusCode == 200 || response.statusCode == 201) {
                                setState(() {
                                  _customHeaders.add(newFieldPayload);
                                });
                                fieldNameController.clear();
                                setModalState(() {
                                  isRequired = false; // Reset checkbox
                                  fieldType = 'str'; // Reset dropdown
                                });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to add field: ${response.body}')),
                                );
                              }
                            } catch (e,stack) {
                              print(stack);
                              print(e.toString());
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Network error: $e')),
                              );
                            } finally {
                              setModalState(() => _isSubmitting = false);
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  setState(() => _isPoConfigured = true);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('CustomFields saved successfully!')),
                  );
                },
                child: const Text('Save & Lock Configuration', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Create / Import Purchase Order Modal
  Future<void> _openCreatePoModal() async {
    // final poIdController = TextEditingController(
    //   text: 'PO-2026-${DateTime.now().millisecond}',
    // );
    //
    // final vendorController = TextEditingController(
    //   text: 'Prime Industrial Supplies',
    // );
    //
    // final amountController = TextEditingController();
    List<String> poNumbers = [];

    try {
      poNumbers = await _fetchPoNumbers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to fetch PO numbers: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!mounted) return;

    String? selectedPoNumber =
    poNumbers.isNotEmpty ? poNumbers.first : null;

    bool sheetOpen = true;
    fp.PlatformFile? selectedFile;
    bool isSubmitting = false;
    print("rrrr");
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
       return PoControllerHost(builder: (
           sheetContext,
           poIdController,
           vendorController,
           amountController,
       ){
         return StatefulBuilder(
           builder: (sheetContext, modalSetState) {
             return Padding(
               padding: EdgeInsets.only(
                 bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
                 left: 24,
                 right: 24,
                 top: 24,
               ),
               child: SingleChildScrollView(
                 child: Column(
                   mainAxisSize: MainAxisSize.min,
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [

                     // TITLE
                     const Text(
                       'New Purchase Order',
                       style: TextStyle(
                         fontSize: 18,
                         fontWeight: FontWeight.bold,
                         color: Color(0xFF1E293B),
                       ),
                     ),

                     const SizedBox(height: 16),

                    // PO ID
                     TextField(
                       controller: poIdController,
                       decoration: InputDecoration(
                         labelText: 'PO ID',
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(10),
                         ),
                       ),
                     ),
                     // DropdownButtonFormField<String>(
                     //   value: selectedPoNumber,
                     //   isExpanded: true,
                     //   decoration: InputDecoration(
                     //     labelText: 'Select PO Number',
                     //     border: OutlineInputBorder(
                     //       borderRadius: BorderRadius.circular(10),
                     //     ),
                     //   ),
                     //   hint: const Text('Select PO Number'),
                     //   items: poNumbers.map((number) {
                     //     return DropdownMenuItem<String>(
                     //       value: number,
                     //       child: Text(number),
                     //     );
                     //   }).toList(),
                     //   onChanged: isSubmitting
                     //       ? null
                     //       : (value) {
                     //     modalSetState(() {
                     //       selectedPoNumber = value;
                     //       poIdController.text = value ?? '';
                     //     });
                     //   },
                     // ),

                     const SizedBox(height: 12),

                     // VENDOR
                     TextField(
                       controller: vendorController,
                       decoration: InputDecoration(
                         labelText: 'Vendor Name',
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(10),
                         ),
                       ),
                     ),

                     const SizedBox(height: 12),

                     // AMOUNT
                     TextField(
                       controller: amountController,
                       keyboardType: const TextInputType.numberWithOptions(
                         decimal: true,
                       ),
                       decoration: InputDecoration(
                         labelText: 'Total Amount (\$)',
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(10),
                         ),
                       ),
                     ),

                     const SizedBox(height: 16),

                     // ATTACH EXCEL FILE
                     OutlinedButton.icon(
                       style: OutlinedButton.styleFrom(
                         minimumSize: const Size(double.infinity, 46),
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(10),
                         ),
                       ),
                       onPressed: isSubmitting
                           ? null
                           : () async {
                         try {
                           print("trohan");
                           final pickedFiles = await fp.FilePicker.pickFiles(
                             type: fp.FileType.custom,
                             allowedExtensions: ['xlsx', 'xls', 'csv'],
                           );

                           if (pickedFiles.isEmpty) return;

                           modalSetState(() {
                             selectedFile = pickedFiles.first;
                           });
                         } catch (e,stack) {
                           print(stack);
                           print(e);
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(
                               content: Text('File selection error: $e'),
                             ),
                           );
                         }
                       },
                       icon: const Icon(Icons.attach_file),
                       label: Text(
                         selectedFile == null
                             ? 'Attach PO Excel Payload'
                             : selectedFile!.name,
                         maxLines: 1,
                         overflow: TextOverflow.ellipsis,
                       ),
                     ),

                     if (selectedFile != null) ...[
                       const SizedBox(height: 8),
                       Row(
                         children: [
                           const Icon(
                             Icons.check_circle,
                             color: Colors.green,
                             size: 18,
                           ),
                           const SizedBox(width: 6),
                           Expanded(
                             child: Text(
                               'Selected: ${selectedFile!.name}',
                               style: const TextStyle(
                                 color: Colors.green,
                                 fontSize: 12,
                               ),
                             ),
                           ),
                           IconButton(
                             onPressed: isSubmitting
                                 ? null
                                 : () {
                               modalSetState(() {
                                 selectedFile = null;
                               });
                             },
                             icon: const Icon(
                               Icons.close,
                               size: 18,
                             ),
                           ),
                         ],
                       ),
                     ],

                     const SizedBox(height: 20),

                     // SUBMIT PURCHASE ORDER
                     ElevatedButton(
                       style: ElevatedButton.styleFrom(
                         backgroundColor: const Color(0xFF3B82F6),
                         foregroundColor: Colors.white,
                         minimumSize: const Size(double.infinity, 50),
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                       ),

                       onPressed: isSubmitting
                           ? null
                           : () async {

                         if (selectedFile == null) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(
                               content: Text(
                                 'Please attach a PO Excel file.',
                               ),
                             ),
                           );
                           return;
                         }

                         if (poIdController.text.trim().isEmpty ||
                             vendorController.text.trim().isEmpty) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(
                               content: Text(
                                 'Please enter PO ID and Vendor Name.',
                               ),
                             ),
                           );
                           return;
                         }

                         modalSetState(() {
                           isSubmitting = true;
                         });

                         try {
                           // READ EXCEL FILE BYTES
                           final Uint8List fileBytes =
                           await selectedFile!.readAsBytes();

                           if (fileBytes.isEmpty) {
                             throw Exception(
                               'Selected Excel file is empty.',
                             );
                           }

                           // AWS API URL
                           final uri = Uri.parse(
                             'https://n26t8ccdbg.execute-api.ap-south-1.amazonaws.com/purchase_order_import_post',
                           );

                           // MULTIPART REQUEST
                           final request = http.MultipartRequest(
                             'POST',
                             uri,
                           );

                           // API PAYLOAD FIELDS
                           request.fields['company_id'] =
                           'COMPANY-002';

                           request.fields['userId'] =
                           'USER-002';

                           // ATTACH EXCEL FILE
                           request.files.add(
                             http.MultipartFile.fromBytes(
                               'file',
                               fileBytes,
                               filename: selectedFile!.name,
                             ),
                           );

                           // SEND API REQUEST
                           final streamedResponse =
                           await request.send();

                           final response =
                           await http.Response.fromStream(
                             streamedResponse,
                           );
                           print(response.body);
                           if (!mounted) return;

                           // SUCCESS RESPONSE
                           if (response.statusCode == 200 ||
                               response.statusCode == 201) {
                             Navigator.pop(sheetContext);

                             await _fetchPoDocuments();

                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(
                                 content: Text(
                                   'Purchase Order successfully uploaded!',
                                 ),
                                 backgroundColor: Colors.green,
                               ),
                             );

                           } else {
                             print("Api Error ${response.body}");
                             throw Exception(
                               'API Error ${response.statusCode}: '
                                   '${response.body}',
                             );
                           }

                         } catch (e,stack) {
                           if (!mounted) return;
                           print(e);
                           print(stack);
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(
                               content: Text(
                                 'Purchase Order upload failed: $e',
                               ),
                               backgroundColor: Colors.red,
                             ),
                           );

                         } finally {
                           if (mounted && sheetOpen) {
                             modalSetState(() {
                               isSubmitting = false;
                             });
                           }
                         }
                       },

                       child: isSubmitting
                           ? const Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           SizedBox(
                             height: 20,
                             width: 20,
                             child: CircularProgressIndicator(
                               strokeWidth: 2,
                               color: Colors.white,
                             ),
                           ),
                           SizedBox(width: 12),
                           Text('Uploading Purchase Order...'),
                         ],
                       )
                           : const Text(
                         'Submit Purchase Order',
                         style: TextStyle(
                           fontWeight: FontWeight.bold,
                         ),
                       ),
                     ),
                   ],
                 ),
               ),
             );
           },
         );
       });
      },
    ).whenComplete(() {
      sheetOpen = false;
      // poIdController.dispose();
      // vendorController.dispose();
      // amountController.dispose();
    });
  }

  // 3. Move document to next stage confirmation dialog
  void _advanceDocumentStage(Map<String, dynamic> doc, String currentStageKey) {
    String nextStageKey = 'INV';
    if (currentStageKey == 'INV') nextStageKey = 'DC';
    if (currentStageKey == 'DC') nextStageKey = 'UL';

    showDialog(
      context: context,
      builder: (context1) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Stage Advancement'),
        content: Text('Send document ${doc['id']} forward to the $nextStageKey stage?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              setState(() {
                _stageDocuments[currentStageKey]!.remove(doc);
                _stageDocuments[nextStageKey]!.add({...doc, 'status': 'Active ($nextStageKey)'});
              });
              //Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail view if open
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Successfully advanced document to $nextStageKey! 🎉')));
            },
            child: const Text('Confirm & Proceed'),
          )
        ],
      ),
    );
  }
  Future<List<String>> _fetchPoNumbers() async {
    final uri = Uri.parse(
      'https://8qzq15qc22.execute-api.ap-south-1.amazonaws.com/purchase_order_numbers',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch PO numbers: ${response.statusCode} ${response.body}',
      );
    }

    final Map<String, dynamic> result = jsonDecode(response.body);

    if (result['success'] != true) {
      throw Exception(
        result['message'] ?? 'Failed to fetch PO numbers',
      );
    }

    final List<dynamic> data = result['data'] ?? [];

    return data
        .whereType<Map>()
        .where((item) {
      // Only PO-section records: "module" key missing or empty
      final String moduleValue =
          item['module']?.toString().trim() ?? '';
      return moduleValue.isEmpty;
    })
        .map((item) => item['poNumber']?.toString() ?? '')
        .where((number) => number.isNotEmpty)
        .toSet()   // remove duplicates (e.g. same PO for different companies)
        .toList();
  }

  // Future<List<String>> _fetchPoNumbers() async {
  //   final uri = Uri.parse(
  //     'https://8qzq15qc22.execute-api.ap-south-1.amazonaws.com/purchase_order_numbers',
  //   );
  //
  //   final response = await http.get(uri);
  //
  //   if (response.statusCode == 200) {
  //     final Map<String, dynamic> result = jsonDecode(response.body);
  //
  //     if (result['success'] == true) {
  //       final List<dynamic> data = result['data'] ?? [];
  //
  //       final List<Map<String, dynamic>> poDocs = [];
  //       final List<Map<String, dynamic>> invDocs = [];
  //
  //       for (final item in data) {
  //         if (item is! Map) continue;
  //
  //         final String compositeId = item['_id']?.toString() ?? '';
  //         final List<String> idParts = compositeId.split('#');
  //
  //         final doc = <String, dynamic>{
  //           'id': item['poNumber']?.toString() ?? '',
  //           'record_id': compositeId,
  //           'module': item['module'],
  //           'vendor': '-',
  //           'company_id': idParts.length > 1 ? idParts[1] : '-',
  //           'user_id': '-',
  //           'amount': '-',
  //           'status': 'Fetched',
  //           'date': '-',
  //           'items': [],
  //         };
  //
  //         final String? moduleValue =
  //         item['module']?.toString().trim().toLowerCase();
  //
  //         if (moduleValue == null || moduleValue.isEmpty) {
  //           // module key missing => PO section
  //           poDocs.add(doc);
  //         } else if (moduleValue == 'invoice') {
  //           // module == invoice => Invoice section
  //           invDocs.add(doc);
  //         }
  //       }
  //
  //     //  if (!mounted) return;
  //
  //       setState(() {
  //         _stageDocuments['PO'] = poDocs;
  //         _stageDocuments['INV'] = invDocs;
  //       });
  //       // final List<dynamic> data = result['data'] ?? [];
  //       //
  //       // return data
  //       //     .map((item) => item['poNumber'].toString())
  //       //     .where((number) => number.isNotEmpty)
  //       //     .toSet()
  //       //     .toList();
  //     }
  //   }
  //
  //   throw Exception(
  //     'Failed to fetch PO numbers: ${response.statusCode} ${response.body}',
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Text(_selectedStageKey == null ? 'Enterprise Workflow Hub' : 'Stage: $_selectedStageKey Hub', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        elevation: 0,
        actions: [
          IconButton(
            color:  Colors.amberAccent,
              onPressed: (){
    _fetchPoDocuments();

    }, icon: Icon(Icons.refresh)),
          if (_selectedStageKey == 'PO')
            IconButton(
              icon: Icon(Icons.settings_suggest_rounded, color: _isPoConfigured ? Colors.greenAccent : Colors.amberAccent),
              tooltip: 'Configure PO Fields',
              onPressed: _openInitialSetupModal,
            ),
        ],
      ),
      drawer: _buildNavigationDrawer(),
      body: _selectedStageKey == null ? _buildWelcomeOverview() : _buildStageDocumentHub(_selectedStageKey!),
    );
  }

  // Navigation Drawer
  Drawer _buildNavigationDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1E3A8A)),
            accountName: const Text('Supply Chain Manager', style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text('COMPANY-002 | USER-002'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text('SC', style: TextStyle(color: const Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('WORKFLOW PIPELINE STAGES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
            ),
          ),
          ..._stages.map((stage) {
            bool isSelected = _selectedStageKey == stage['key'];
            return ListTile(
              leading: Icon(stage['icon'], color: isSelected ? const Color(0xFF3B82F6) : Colors.blueGrey),
              title: Text(stage['title'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? const Color(0xFF1E3A8A) : Colors.black87)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(10)),
                child: Text('${_stageDocuments[stage['key']]?.length ?? 0}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              selected: isSelected,
              selectedTileColor: const Color(0xFFEFF6FF),
              onTap: () {
                setState(() => _selectedStageKey = stage['key']);
                Navigator.pop(context);
              },
            );
          }),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.dashboard_rounded),
            title: const Text('Overview Dashboard'),
            onTap: () {
              setState(() => _selectedStageKey = null);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Overview Dashboard
  Widget _buildWelcomeOverview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Supply Chain Control Center', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 6),
          const Text('Select a stage below to inspect documents, view tabular attributes, and progress payloads.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.15,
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
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            backgroundColor: Color(stage['color']).withOpacity(0.1),
                            child: Icon(stage['icon'], color: Color(stage['color'])),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Color(stage['color']).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                            child: Text('$count Docs', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(stage['color']))),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stage['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                          const SizedBox(height: 2),
                          const Text('Tap to view hub', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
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

  // Stage Document Hub
  Widget _buildStageDocumentHub(String stageKey) {
   // final docs = _stageDocuments[stageKey] ?? [];
    final docs = _stageDocuments[stageKey] ?? [];
    final bool isFetchedStage = stageKey == 'PO' || stageKey == 'INV';
    return Column(
      children: [
        if (stageKey == 'PO' && !_isPoConfigured)
          Container(
            color: const Color(0xFFFEF3C7),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('PO initial headers and fields are not configured yet.', style: TextStyle(fontSize: 12, color: Color(0xFF92400E), fontWeight: FontWeight.w500)),
                ),
                TextButton(onPressed: _openInitialSetupModal, child: const Text('Configure', style: TextStyle(fontWeight: FontWeight.bold)))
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
                    Text('Active $stageKey Documents', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    if (stageKey == 'PO')
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          print(_isPoConfigured);
                          if (!_isPoConfigured) {
                            print("one");
                            _openInitialSetupModal();
                          } else {
                            print("two");
                            _openCreatePoModal();
                          }
                        },
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Create PO'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _isLoadingPoDocuments && stageKey == 'PO'
                      ? const Center(
                    child: CircularProgressIndicator(),
                  )
                   //   : _poDocumentsError != null && stageKey == 'PO'
                      : _poDocumentsError != null && isFetchedStage
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Failed to load PO documents\n$_poDocumentsError',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _fetchPoDocuments,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                      : docs.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No documents in $stageKey stage.',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            print(doc);
                            print(stageKey);
                            _openDocumentDetailModal(
                              Map<String, dynamic>.from(doc),
                              stageKey,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: Color(0xFFEFF6FF),
                                  child: Icon(
                                    Icons.description_rounded,
                                    color: Color(0xFF3B82F6),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc['id']?.toString() ?? '-',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Company: ${doc['company_id'] ?? '-'}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      Text(
                                        'Module: ${doc['module'] ?? '-'}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      doc['amount']?.toString() ?? '-',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        doc['status']?.toString() ?? '-',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2563EB),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(width: 8),
                                if (stageKey != 'UL')
                                  IconButton(
                                    icon: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 16,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    onPressed: () =>
                                        _openDocumentDetailModal(doc, stageKey),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
                // Expanded(
                //   child: docs.isEmpty
                //       ? Center(
                //     child: Column(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Icon(Icons.folder_open_rounded, size: 48, color: Colors.grey.shade400),
                //         const SizedBox(height: 8),
                //         Text('No documents in $stageKey stage.', style: TextStyle(color: Colors.grey.shade600)),
                //       ],
                //     ),
                //   )
                //       : ListView.builder(
                //     itemCount: docs.length,
                //     itemBuilder: (context, index) {
                //       final doc = docs[index];
                //       return Card(
                //         margin: const EdgeInsets.only(bottom: 12),
                //         elevation: 0,
                //         shape: RoundedRectangleBorder(
                //           borderRadius: BorderRadius.circular(14),
                //           side: BorderSide(color: Colors.grey.shade200),
                //         ),
                //         child: InkWell(
                //           borderRadius: BorderRadius.circular(14),
                //           onTap: () => _openDocumentDetailModal(doc, stageKey),
                //           child: Padding(
                //             padding: const EdgeInsets.all(16),
                //             child: Row(
                //               children: [
                //                 CircleAvatar(
                //                   backgroundColor: const Color(0xFFEFF6FF),
                //                   child: const Icon(Icons.description_rounded, color: Color(0xFF3B82F6)),
                //                 ),
                //                 const SizedBox(width: 14),
                //                 Expanded(
                //                   child: Column(
                //                     crossAxisAlignment: CrossAxisAlignment.start,
                //                     children: [
                //                       Text(doc['id'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                //                       const SizedBox(height: 2),
                //                       Text('Vendor: ${doc['vendor']} • Date: ${doc['date']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                //                     ],
                //                   ),
                //                 ),
                //                 Column(
                //                   crossAxisAlignment: CrossAxisAlignment.end,
                //                   children: [
                //                     Text(doc['amount'], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                //                     const SizedBox(height: 4),
                //                     Container(
                //                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                //                       decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                //                       child: Text(doc['status'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                //                     ),
                //                   ],
                //                 ),
                //                 const SizedBox(width: 8),
                //                 if (stageKey != 'UL')
                //                   IconButton(
                //                     icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF94A3B8)),
                //                     onPressed: () => _openDocumentDetailModal(doc, stageKey),
                //                   ),
                //               ],
                //             ),
                //           ),
                //         ),
                //       );
                //     },
                //   ),
                // )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openDocumentDetailModal(
      Map<String, dynamic> doc,
      String stageKey,
      ) async {
    // Get values from the selected purchase order.
    bool loadingOpen = true;
    final String companyId =
        doc['company_id']?.toString() ?? 'COMPANY-002';

    final String poNumber =
        doc['poNumber']?.toString() ??
            doc['id']?.toString() ??
            'PO-2026-001';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    try {
      final uri = Uri.parse(
        'https://n26t8ccdbg.execute-api.ap-south-1.amazonaws.com/purchase_order_import_fetch',
      ).replace(
        queryParameters: {
          'company_id': companyId,
          'poNumber': poNumber,
          'page': '1',
          'per_page': '20',
        },
      );

      final response = await http.get(uri);

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData =
        jsonDecode(response.body);

        if (responseData['success'] != true) {
          throw Exception(
            responseData['message'] ?? 'Unable to fetch purchase order',
          );
        }

        final List<dynamic> data = responseData['data'] ?? [];

        if (data.isEmpty) {
          throw Exception('No purchase order data found');
        }

        final Map<String, dynamic> result =
        Map<String, dynamic>.from(data[0]);

        final Map<String, dynamic> purchaseOrder =
        Map<String, dynamic>.from(
          result['purchaseOrder'] ?? {},
        );

        final List<dynamic> items = result['items'] ?? [];

        _showPurchaseOrderDetails(
          purchaseOrder: purchaseOrder,
          items: items,
          stageKey: stageKey,
          pagination: result['pagination'] ?? {},
        );
        loadingOpen = false;
      } else {
        throw Exception(
          'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Close loading dialog if still open.
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
        loadingOpen = false;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

// --------------------------------------------------
// PURCHASE ORDER DETAIL DIALOG
// --------------------------------------------------
// Module value sent to the API for each stage key.
// Check the DC / UL values against what your backend expects.
  final Map<String, String> _stageModuleValues = {
    'INV': 'invoice',
    'DC': 'delivery_challan',
    'UL': 'unloading_log',
  };

  String _moduleLabel(String module) {
    switch (module) {
      case 'invoice':
        return 'Invoice';
      case 'delivery_challan':
        return 'Delivery Challan';
      case 'unloading_log':
        return 'Unloading Log';
      default:
        return module;
    }
  }

  /// Lets the user pick a module, then calls the workflow_status API.
  Future<void> _openMoveToModuleDialog({
    required BuildContext detailDialogContext,
    required String companyId,
    required String poNumber,
    required String currentStageKey,
  }) async {
    // Modules the user can choose from (hide the current one)
    final List<String> modules = _stageModuleValues.entries
        .where((e) => e.key != currentStageKey)
        .map((e) => e.value)
        .toList();

    String? selectedModule = modules.isNotEmpty ? modules.first : null;
    bool isMoving = false;

    await showDialog(
      context: detailDialogContext,
      barrierDismissible: false,
      builder: (pickerContext) {
        return StatefulBuilder(
          builder: (pickerContext, setPickerState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('Move to Module'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PO: $poNumber\nCompany: $companyId',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedModule,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Select Module',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: modules
                        .map((m) => DropdownMenuItem<String>(
                      value: m,
                      child: Text(_moduleLabel(m)),
                    ))
                        .toList(),
                    onChanged: isMoving
                        ? null
                        : (val) => setPickerState(() => selectedModule = val),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                  isMoving ? null : () => Navigator.pop(pickerContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: (isMoving || selectedModule == null)
                      ? null
                      : () async {
                    setPickerState(() => isMoving = true);

                    try {
                      final response = await http.post(
                        Uri.parse(
                          'https://lnn77se498.execute-api.ap-south-1.amazonaws.com/workflow_status',
                        ),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({
                          'company_id': companyId,
                          'poNumber': poNumber,
                          'module': selectedModule,
                        }),
                      );

                      if (response.statusCode == 200 ||
                          response.statusCode == 201) {
                        if (!mounted) return;

                        Navigator.pop(pickerContext);        // close picker
                        Navigator.pop(detailDialogContext);  // close details

                        await _fetchPoDocuments();           // refresh lists

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '$poNumber moved to '
                                  '${_moduleLabel(selectedModule!)}',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        throw Exception(
                          'API Error ${response.statusCode}: ${response.body}',
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      setPickerState(() => isMoving = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Move failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: isMoving
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Move'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _showPurchaseOrderDetails({
    required Map<String, dynamic> purchaseOrder,
    required List<dynamic> items,
    required String stageKey,
    required dynamic pagination,
  }) {
    // Collect all unique item keys dynamically.
    // This also handles fields missing in some rows.
    final List<String> columns = [];

    for (final item in items) {
      if (item is Map) {
        for (final key in item.keys) {
          if (key.toString() != '_idx' &&
              !columns.contains(key.toString())) {
            columns.add(key.toString());
          }
        }
      }
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(context).size.height * 0.85,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- HEADER ----------------
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFEFF6FF),
                            child: Icon(
                              Icons.description_rounded,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Purchase Order Details',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  purchaseOrder['poNumber']?.toString() ??
                                      '-',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),

                    // ---------------- ORDER INFORMATION ----------------
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 24,
                        runSpacing: 12,
                        children: [
                          _buildInfoItem(
                            'Company ID',
                            purchaseOrder['company_id'],
                          ),
                          _buildInfoItem(
                            'PO Number',
                            purchaseOrder['poNumber'],
                          ),
                          _buildInfoItem(
                            'Created At',
                            purchaseOrder['createdAt'],
                          ),
                          _buildInfoItem(
                            'Updated At',
                            purchaseOrder['updatedAt'],
                          ),
                          _buildInfoItem(
                            'Total Items',
                            items.length,
                          ),
                          _buildInfoItem(
                            'Stage',
                            stageKey,
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // ---------------- TABLE TITLE ----------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16, 14, 16, 10,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Purchase Order Items',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          Text(
                            '${items.length} Records',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ---------------- DYNAMIC TABLE ----------------
                    Expanded(
                      child: items.isEmpty
                          ? const Center(
                        child: Text('No items found'),
                      )
                          : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          child: DataTable(
                            headingRowColor:
                            WidgetStateProperty.all(
                              const Color(0xFFEFF6FF),
                            ),
                            headingTextStyle:
                            const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF1E293B),
                            ),
                            dataTextStyle:
                            const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF334155),
                            ),
                            border: TableBorder.all(
                              color: Colors.grey.shade200,
                              width: 0.7,
                            ),
                            columnSpacing: 24,
                            horizontalMargin: 12,
                            columns: columns.map((column) {
                              return DataColumn(
                                label: Text(column),
                              );
                            }).toList(),

                            rows: items.map((item) {
                              final Map<String, dynamic> row =
                              Map<String, dynamic>.from(item);

                              return DataRow(
                                cells: columns.map((column) {
                                  return DataCell(
                                    Text(
                                      row[column]?.toString() ?? '-',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),

                    // ---------------- FOOTER ----------------
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Page ${pagination['page'] ?? 1} '
                                'of ${pagination['totalPages'] ?? 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          Row(
                            children: [
                              if (stageKey != 'UL')
                                ElevatedButton.icon(
                                  onPressed: () => _openMoveToModuleDialog(
                                    detailDialogContext: dialogContext,
                                    companyId:
                                    purchaseOrder['company_id']?.toString() ?? '',
                                    poNumber:
                                    purchaseOrder['poNumber']?.toString() ?? '',
                                    currentStageKey: stageKey,
                                  ),
                                  icon: const Icon(Icons.send_rounded, size: 16),
                                  label: const Text('Move to Module'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF10B981),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

// --------------------------------------------------
// HEADER INFORMATION WIDGET
// --------------------------------------------------

  Widget _buildInfoItem(String label, dynamic value) {
    return SizedBox(
      width: 145,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  // Document Detail Screen / Modal showing all data as a table & Send to Next Stage Button
  // void _openDocumentDetailModal(Map<String, dynamic> doc, String stageKey) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  //     builder: (context) => DraggableScrollableSheet(
  //       initialChildSize: 0.75,
  //       minChildSize: 0.5,
  //       maxChildSize: 0.95,
  //       expand: false,
  //       builder: (context, scrollController) => Padding(
  //         padding: const EdgeInsets.all(24),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Row(
  //                   children: [
  //                     const Icon(Icons.receipt_rounded, color: Color(0xFF3B82F6)),
  //                     const SizedBox(width: 8),
  //                     Text('Document: ${doc['id']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
  //                   ],
  //                 ),
  //                 IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
  //               ],
  //             ),
  //             const Divider(height: 24),
  //             Expanded(
  //               child: ListView(
  //                 controller: scrollController,
  //                 children: [
  //                   const Text('Header & Metadata', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B))),
  //                   const SizedBox(height: 8),
  //                   Container(
  //                     padding: const EdgeInsets.all(12),
  //                     decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
  //                     child: Column(
  //                       children: [
  //                         _buildDetailRow('Vendor Name', doc['vendor']),
  //                         _buildDetailRow('Company ID', doc['company_id']),
  //                         _buildDetailRow('User ID', doc['user_id']),
  //                         _buildDetailRow('Total Valuation', doc['amount']),
  //                         _buildDetailRow('Creation Date', doc['date']),
  //                         _buildDetailRow('Current Status', doc['status']),
  //                       ],
  //                     ),
  //                   ),
  //                   const SizedBox(height: 20),
  //                   const Text('Item Table Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B))),
  //                   const SizedBox(height: 8),
  //                   Container(
  //                     decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
  //                     child: ClipRRect(
  //                       borderRadius: BorderRadius.circular(12),
  //                       child: Table(
  //                         border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade200, width: 1)),
  //                         columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1)},
  //                         children: [
  //                           const TableRow(
  //                             decoration: BoxDecoration(color: Color(0xFFF1F5F9)),
  //                             children: [
  //                               Padding(padding: EdgeInsets.all(10), child: Text('SKU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
  //                               Padding(padding: EdgeInsets.all(10), child: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
  //                               Padding(padding: EdgeInsets.all(10), child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
  //                               Padding(padding: EdgeInsets.all(10), child: Text('Price', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
  //                             ],
  //                           ),
  //                           ...(doc['items'] as List).map((item) => TableRow(
  //                             children: [
  //                               Padding(padding: const EdgeInsets.all(10), child: Text(item['sku'], style: const TextStyle(fontSize: 12))),
  //                               Padding(padding: const EdgeInsets.all(10), child: Text(item['name'], style: const TextStyle(fontSize: 12))),
  //                               Padding(padding: const EdgeInsets.all(10), child: Text(item['qty'], style: const TextStyle(fontSize: 12))),
  //                               Padding(padding: const EdgeInsets.all(10), child: Text(item['price'], style: const TextStyle(fontSize: 12))),
  //                             ],
  //                           ))
  //                         ],
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             const SizedBox(height: 16),
  //             if (stageKey != 'UL')
  //               SizedBox(
  //                 width: double.infinity,
  //                 child: ElevatedButton.icon(
  //                   style: ElevatedButton.styleFrom(
  //                     backgroundColor: const Color(0xFF10B981),
  //                     foregroundColor: Colors.white,
  //                     padding: const EdgeInsets.symmetric(vertical: 14),
  //                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //                   ),
  //                   onPressed: () => _advanceDocumentStage(doc, stageKey),
  //                   icon: const Icon(Icons.send_rounded, size: 18),
  //                   label: const Text('Send Document to Next Stage', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
  //                 ),
  //               ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }
}