import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../shared/widgets/snackbar_helper.dart';
import '../../sales/providers/seller_sales_provider.dart';
import '../widgets/bill_location_picker.dart';
import '../widgets/bill_payment_mode_picker.dart';

/// Default charges (UI prefill only; backend accepts any positive amount).
const _defaultAmounts = <String, num>{
  'BATTERY_CHECK_2W': 30,
  'BATTERY_CHECK_4W': 70,
  'BATTERY_CHARGING': 0,
  'JUMPSTART': 0,
  'INVERTER_SERVICE': 1000,
};

const _serviceLabels = <String, String>{
  'BATTERY_CHECK_2W': 'Battery check (2W)',
  'BATTERY_CHECK_4W': 'Battery check (4W)',
  'BATTERY_CHARGING': 'Battery charging',
  'JUMPSTART': 'Jumpstart',
  'INVERTER_SERVICE': 'Inverter service',
};

class CreateServiceBillScreen extends ConsumerStatefulWidget {
  const CreateServiceBillScreen({super.key, this.initialLocationId});

  final int? initialLocationId;

  @override
  ConsumerState<CreateServiceBillScreen> createState() =>
      _CreateServiceBillScreenState();
}

class _CreateServiceBillScreenState
    extends ConsumerState<CreateServiceBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerMobileController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _amountController = TextEditingController(text: '30');
  final _placeController = TextEditingController();

  String _serviceType = 'BATTERY_CHECK_2W';
  String _paymentMode = 'CASH';
  int? _locationId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _locationId = widget.initialLocationId;
  }

  bool get _needsPlace => _serviceType == 'JUMPSTART';

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerMobileController.dispose();
    _vehicleNumberController.dispose();
    _amountController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  void _onServiceTypeChanged(String? type) {
    if (type == null) return;
    setState(() {
      _serviceType = type;
      final def = _defaultAmounts[type];
      if (def != null && def > 0) {
        _amountController.text = def.toStringAsFixed(0);
      } else if (def == 0) {
        _amountController.clear();
      }
    });
  }

  void _showShareModal(
    BuildContext context, {
    required String billNumber,
    required String serviceTypeLabel,
    required num amount,
    required String customerName,
    required String customerNumber,
    String? vehicleNumber,
    String? place,
    String? shopName,
  }) {
    final dateStr = DateFormat('MMM dd, yyyy').format(DateTime.now());
    final shareText = StringBuffer()
      ..writeln('🧾 *SERVICE RECEIPT*')
      ..writeln('--------------------------------')
      ..writeln('🧾 Bill: $billNumber')
      ..writeln('📅 Date: $dateStr');
    if (shopName != null && shopName.isNotEmpty) {
      shareText.writeln('🏪 Shop: $shopName');
    }
    shareText
      ..writeln('👤 Customer: $customerName ($customerNumber)')
      ..writeln('🛠️ Service: $serviceTypeLabel')
      ..writeln('💰 Amount Paid: ₹${amount.toStringAsFixed(0)}');

    if (vehicleNumber != null && vehicleNumber.isNotEmpty) {
      shareText.writeln('🚗 Vehicle: $vehicleNumber');
    }
    if (place != null && place.isNotEmpty) {
      shareText.writeln('📍 Location: $place');
    }
    shareText.writeln('--------------------------------');
    shareText.writeln('Thank you for choosing Friends Battery!');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF166534), size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Service Bill Created!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '₹${amount.toStringAsFixed(0)} for $serviceTypeLabel',
              style: const TextStyle(fontSize: 15, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      if (context.mounted) context.pop();
                    },
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Done'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      // ignore: deprecated_member_use
                      await Share.share(shareText.toString(), subject: 'Service Bill Receipt');
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        if (context.mounted) context.pop();
                      }
                    },
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share Receipt'),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    final amount = num.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      context.showErrorSnackBar('Enter a valid amount');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final billId = await ref.read(sellerSalesRepositoryProvider).createServiceBill(
            serviceType: _serviceType,
            amount: amount,
            customerName: _customerNameController.text.trim(),
            customerNumber: _customerMobileController.text.trim(),
            vehicleNumber: _vehicleNumberController.text.trim().isEmpty
                ? null
                : _vehicleNumberController.text.trim(),
            place: _needsPlace ? _placeController.text.trim() : null,
            paymentMode: _paymentMode,
            locationId: _locationId,
          );
      if (!mounted) return;
      _showShareModal(
        context,
        billNumber: 'SRV-$billId',
        serviceTypeLabel: _serviceLabels[_serviceType] ?? _serviceType,
        amount: amount,
        customerName: _customerNameController.text.trim(),
        customerNumber: _customerMobileController.text.trim(),
        vehicleNumber: _vehicleNumberController.text.trim().isEmpty
            ? null
            : _vehicleNumberController.text.trim(),
        place: _needsPlace ? _placeController.text.trim() : null,
        shopName: resolveSelectedLocationName(ref, _locationId),
      );
    } catch (e) {
      // DioExceptions handled by ApiInterceptor (same as CreateBillScreen)
      if (mounted && e is! DioException) {
        context.showErrorSnackBar(e.toString());
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Service bill')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              BillLocationPicker(
                selectedLocationId: _locationId,
                onChanged: (nextId) => setState(() => _locationId = nextId),
              ),
              DropdownButtonFormField<String>(
                key: ValueKey(_serviceType),
                initialValue: _serviceType,
                decoration: const InputDecoration(labelText: 'Service type'),
                items: _serviceLabels.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: _onServiceTypeChanged,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  hintText: 'Charge amount',
                ),
                validator: (v) {
                  final n = num.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) return 'Amount required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(labelText: 'Customer name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customerMobileController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration:
                    const InputDecoration(labelText: 'Mobile (10 digits)'),
                validator: (v) {
                  if (v == null || v.trim().length != 10) {
                    return '10 digit mobile required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vehicleNumberController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle number (optional)',
                ),
              ),
              if (_needsPlace) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _placeController,
                  decoration: const InputDecoration(
                    labelText: 'Place / site',
                    hintText: 'Where jumpstart is done',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Place required' : null,
                ),
              ],
              const SizedBox(height: 16),
              BillPaymentModePicker(
                value: _paymentMode,
                onChanged: (v) => setState(() => _paymentMode = v),
                allowCredit: false,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create service bill'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
