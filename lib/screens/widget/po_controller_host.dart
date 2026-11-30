import 'package:flutter/material.dart';

class PoControllerHost extends StatefulWidget {
  final Widget Function(
      BuildContext context,
      TextEditingController poIdController,
      TextEditingController vendorController,
      TextEditingController amountController,
      ) builder;

  const PoControllerHost({
    required this.builder,
  });

  @override
  State<PoControllerHost> createState() => PoControllerHostState();
}

class PoControllerHostState extends State<PoControllerHost> {
  late final TextEditingController poIdController;
  late final TextEditingController vendorController;
  late final TextEditingController amountController;

  @override
  void initState() {
    super.initState();

    poIdController = TextEditingController(
      text: 'PO-2026-${DateTime.now().millisecond}',
    );

    vendorController = TextEditingController(
      text: 'Prime Industrial Supplies',
    );

    amountController = TextEditingController();
  }

  @override
  void dispose() {
    poIdController.dispose();
    vendorController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      poIdController,
      vendorController,
      amountController,
    );
  }
}