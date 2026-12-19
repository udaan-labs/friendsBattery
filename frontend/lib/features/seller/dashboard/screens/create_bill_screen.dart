import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/widgets/responsive_helper.dart';
import '../../../../core/state/data_sync.dart';
import '../../../../shared/widgets/snackbar_helper.dart';
import '../../../../shared/widgets/scanner_screen.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../sales/providers/seller_sales_provider.dart';
import '../models/sale_success_data.dart';
import '../widgets/bill_location_picker.dart';
import '../widgets/bill_payment_mode_picker.dart';

class CreateBillScreen extends ConsumerStatefulWidget {
  const CreateBillScreen({super.key, this.initialLocationId});

  final int? initialLocationId;

  @override
  ConsumerState<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends ConsumerState<CreateBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serialNumberController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerMobileController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _sellPriceController = TextEditingController();
  final _scrapSerialController = TextEditingController();
  final _creditPaidController = TextEditingController(text: '0');

  /// NORMAL | SCRAP | MECHANIC
  String _saleType = 'NORMAL';
  String _paymentMode = 'CASH';
  int? _locationId;

  bool _isFetchingDetails = false;
  bool _isSubmitting = false;

  bool get _waiveMinPrice =>
      _saleType == 'SCRAP' || _saleType == 'MECHANIC';

  String? _selectedProductNameId;
  String? _selectedProductModelId;
  String? _selectedProductName;
  String? _selectedProductModel;
  String? _fetchedSerialNumber;

  int? _productId;
  num? _minPrice;
  num? _userSellPrice;

  @override
  void initState() {
    super.initState();
    _locationId = widget.initialLocationId;
    _sellPriceController.addListener(() {
      final val = num.tryParse(_sellPriceController.text);
      setState(() {
        _userSellPrice = val;
      });
    });
  }

  @override
  void dispose() {
    _serialNumberController.dispose();
    _customerNameController.dispose();
    _customerMobileController.dispose();
    _vehicleNumberController.dispose();
    _sellPriceController.dispose();
    _scrapSerialController.dispose();
    _creditPaidController.dispose();
    super.dispose();
  }

  Future<void> _scanSerialNumber() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScannerScreen()),
    );
    
    if (result != null && result.isNotEmpty) {
      _serialNumberController.text = result;
      _fetchProductDetails(result);
    }
  }

  Future<void> _fetchProductDetails(String serial) async {
    if (serial.trim().isEmpty) return;
    if (_isFetchingDetails) return;

    setState(() {
      _isFetchingDetails = true;
      _productId = null;
      _selectedProductNameId = null;
      _selectedProductModelId = null;
      _selectedProductName = null;
      _selectedProductModel = null;
      _fetchedSerialNumber = null;
      _minPrice = null;
    });

    try {
      final data = await ref
          .read(sellerSalesRepositoryProvider)
          .scanForSale(serial.trim(), locationId: _locationId);
      setState(() {
        _productId = data.productId;
        _selectedProductNameId = data.productNameId?.toString();
        _selectedProductModelId = data.productModelId?.toString();
        _selectedProductName = data.productName;
        _selectedProductModel = data.productModel;
        _fetchedSerialNumber = serial.trim();
        _minPrice = data.minSellPrice;
      });
      if (mounted) {
        context.showSuccessSnackBar('Product details fetched successfully!');
      }
    } catch (e) {
      if (mounted) {
        if (e is DioException && e.response != null) {
          final data = e.response!.data;
          final errorMsg = (data is Map && data['message'] != null)
              ? data['message'].toString()
              : 'Product not found in your available inventory';
          context.showErrorSnackBar(errorMsg);
        } else {
          context.showErrorSnackBar('Error: $e');
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingDetails = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_productId == null || _selectedProductNameId == null || _selectedProductModelId == null) {
      context.showErrorSnackBar('Please scan a valid serial number and fetch product details');
      return;
    }

    final serialValue = _serialNumberController.text.trim();
    if (_fetchedSerialNumber == null || _fetchedSerialNumber != serialValue) {
      context.showErrorSnackBar('Serial number changed. Please fetch product details again.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Min price enforced by form validator; backend re-checks.
      final sellPrice = double.parse(_sellPriceController.text.trim());
      final customerName = _customerNameController.text.trim();
      final customerNumber = _customerMobileController.text.trim();
      final vehicleRaw = _vehicleNumberController.text.trim();

      final scrapRaw = _scrapSerialController.text.trim();
      final creditPaid = _paymentMode == 'CREDIT'
          ? double.tryParse(_creditPaidController.text.trim()) ?? 0
          : sellPrice;
      final saleId = await ref.read(sellerSalesRepositoryProvider).createSale(
            productNameId: int.parse(_selectedProductNameId!),
            productModelId: int.parse(_selectedProductModelId!),
            serialNumber: serialValue,
            customerName: customerName,
            customerNumber: customerNumber,
            vehicleNumber: vehicleRaw.isNotEmpty ? vehicleRaw.toUpperCase() : null,
            sellPrice: sellPrice,
            saleType: _saleType,
            paymentMode: _paymentMode,
            amountPaid: _paymentMode == 'CREDIT' ? creditPaid : null,
            scrapSerial: _saleType == 'SCRAP' ? scrapRaw : null,
            locationId: _locationId,
          );

      if (mounted) {
        context.showSuccessSnackBar('Sale recorded successfully');
        DataSync.afterSaleMutation(ref);
        final role = ref.read(authProvider).role;
        final successPath = switch (role) {
          UserRole.admin || UserRole.superAdmin => '/admin/sale-success',
          UserRole.employee => '/employee/sale-success',
          _ => '/seller/sale-success',
        };
        final shopLabel = resolveSelectedLocationName(ref, _locationId);
        final sellerLabel = shopLabel ??
            switch (role) {
              UserRole.admin || UserRole.superAdmin => 'Friends Battery Admin',
              UserRole.employee => 'Friends Battery Employee',
              _ => 'Friends Battery Seller',
            };
        context.go(
          successPath,
          extra: SaleSuccessData(
            customerName: customerName,
            customerNumber: customerNumber,
            productName: '$_selectedProductName $_selectedProductModel',
            serialNumber: serialValue,
            sellPrice: sellPrice,
            invoiceNumber: 'SALE-$saleId',
            saleDate: DateTime.now(),
            sellerName: sellerLabel,
            paymentMode: _paymentMode,
            amountPaid: _paymentMode == 'CREDIT' ? creditPaid : sellPrice,
          ),
        );
      }
    } catch (e) {
      if (mounted && e is! DioException) {
        context.showErrorSnackBar('Error: $e');
      }
      // DioExceptions are handled automatically by ApiInterceptor
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  bool _hasUnsavedChanges() {
    return _serialNumberController.text.isNotEmpty ||
        _customerNameController.text.isNotEmpty ||
        _customerMobileController.text.isNotEmpty ||
        _vehicleNumberController.text.isNotEmpty ||
        _sellPriceController.text.isNotEmpty;
  }

  String get _homePath {
    final role = ref.read(authProvider).role;
    return homePathForRole(role);
  }

  Future<void> _onBackPressed() async {
    if (!_hasUnsavedChanges()) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(_homePath);
      }
      return;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('You have unsaved changes. Are you sure you want to discard them and leave?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (shouldDiscard == true && mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(_homePath);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedChanges(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBackPressed();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FB),
        appBar: AppBar(
          title: const Text('Create Bill'),
          backgroundColor: const Color(0xFFF7F9FB),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF3E4A3D)),
            onPressed: _onBackPressed,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(ResponsiveHelper.responsivePadding(context)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BillLocationPicker(
                              selectedLocationId: _locationId,
                              onChanged: (nextId) {
                                if (nextId == _locationId) return;
                                setState(() {
                                  _locationId = nextId;
                                  _productId = null;
                                  _selectedProductNameId = null;
                                  _selectedProductModelId = null;
                                  _selectedProductName = null;
                                  _selectedProductModel = null;
                                  _fetchedSerialNumber = null;
                                  _minPrice = null;
                                });
                              },
                            ),
                            // Serial Number First
                            const Text(
                              'Serial Number',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191C1E)),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Scan Serial Number'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                backgroundColor: const Color(0xFF006B2C),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: _scanSerialNumber,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _serialNumberController,
                                    decoration: InputDecoration(
                                      hintText: 'Manual Add (Fallback)',
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Serial Number is required';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (val) {
                                      _fetchProductDetails(val);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _isFetchingDetails
                                      ? null
                                      : () => _fetchProductDetails(_serialNumberController.text),
                                  style: ElevatedButton.styleFrom(
                                    fixedSize: const Size(130, 48),
                                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                                    backgroundColor: const Color(0xFF191C1E),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: _isFetchingDetails
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                        )
                                      : const Text('Fetch Details'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Product Information Card
                            if (_productId != null) ...[
                              Container(
                                padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF006B2C)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Color(0xFF006B2C), size: 16),
                                        SizedBox(width: 6),
                                        Text(
                                          'Product Verified',
                                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF006B2C)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Brand: $_selectedProductName',
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF191C1E), fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Model: $_selectedProductModel',
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF191C1E), fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Min Sell Price: ₹${_minPrice ?? 0}',
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF3E4A3D)),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            // Sale type: normal / scrap trade-in / mechanic B2B
                            const Text(
                              'Sale type',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191C1E)),
                            ),
                            const SizedBox(height: 8),
                            SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'NORMAL', label: Text('Normal')),
                                ButtonSegment(value: 'SCRAP', label: Text('Scrap')),
                                ButtonSegment(value: 'MECHANIC', label: Text('Mechanic')),
                              ],
                              selected: {_saleType},
                              onSelectionChanged: (s) {
                                setState(() => _saleType = s.first);
                              },
                            ),
                            if (_saleType == 'SCRAP') ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _scrapSerialController,
                                decoration: const InputDecoration(
                                  labelText: 'Old battery serial (trade-in)',
                                  hintText: 'Scrap battery serial',
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Scrap serial required';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 16),
                            BillPaymentModePicker(
                              value: _paymentMode,
                              onChanged: (v) => setState(() => _paymentMode = v),
                              creditExtra: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: TextFormField(
                                  controller: _creditPaidController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Paid now',
                                    hintText: '0 if unpaid',
                                  ),
                                  validator: (value) {
                                    if (_paymentMode != 'CREDIT') return null;
                                    final n = double.tryParse((value ?? '').trim()) ?? 0;
                                    final price = double.tryParse(_sellPriceController.text.trim()) ?? 0;
                                    if (n < 0) return 'Cannot be negative';
                                    if (price > 0 && n > price) return 'Cannot exceed sell price';
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            if (_waiveMinPrice)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  'Min sell price not enforced for this sale type.',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF545F73)),
                                ),
                              ),
                            const SizedBox(height: 20),

                            // Customer Name
                            const Text(
                              'Customer Name',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191C1E)),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _customerNameController,
                              decoration: const InputDecoration(
                                hintText: 'Enter Customer Name',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Customer Name is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Customer Mobile Number
                            const Text(
                              'Customer Mobile Number',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191C1E)),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _customerMobileController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              decoration: const InputDecoration(
                                hintText: 'Enter Mobile Number',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Mobile number is required';
                                }
                                if (value.trim().length != 10) {
                                  return 'Mobile number must be exactly 10 digits';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Vehicle Number
                            const Text(
                              'Vehicle Number',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191C1E)),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _vehicleNumberController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'e.g. MH12AB1234 (optional)',
                              ),
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  final vehicleRegex = RegExp(r'^[A-Z]{2}\s?\d{1,2}\s?[A-Z]{1,3}\s?\d{4}$');
                                  if (!vehicleRegex.hasMatch(value.trim().toUpperCase())) {
                                    return 'Enter a valid Vehicle Number (e.g. MH 12 AB 1234)';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Sell Price
                            const Text(
                              'Selling Price',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191C1E)),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _sellPriceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'Enter Final Sale Price',
                                prefixText: '₹ ',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Sell price is required';
                                }
                                final parsed = double.tryParse(value.trim());
                                if (parsed == null || parsed <= 0) {
                                  return 'Sell price must be greater than 0';
                                }
                                if (!_waiveMinPrice &&
                                    _minPrice != null &&
                                    parsed < _minPrice!) {
                                  return 'Price cannot be below minimum ₹$_minPrice';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Below min — blocked for NORMAL only
                            if (!_waiveMinPrice &&
                                _minPrice != null &&
                                _userSellPrice != null &&
                                _userSellPrice! < _minPrice!) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEBEE),
                                  border: Border.all(color: const Color(0xFFDC2626)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.block, color: Color(0xFFDC2626)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Price is below minimum ₹$_minPrice. Raise the price to continue.',
                                        style: const TextStyle(
                                          color: Color(0xFFDC2626),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            // Summary Card
                            if (_productId != null && _customerNameController.text.isNotEmpty && _userSellPrice != null) ...[
                              Container(
                                margin: const EdgeInsets.only(top: 16),
                                padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD5E0F8).withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFD5E0F8)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedProductModel ?? 'Product',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF191C1E)),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Customer: ${_customerNameController.text}',
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF191C1E)),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Price:', style: TextStyle(fontSize: 13, color: Color(0xFF545F73))),
                                        Text(
                                          '₹${_userSellPrice!.toStringAsFixed(0)}',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF006B2C)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],

                            // Generate Bill Button
                            ElevatedButton(
                              onPressed: _isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                                backgroundColor: const Color(0xFF006B2C),
                                foregroundColor: Colors.white,
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Generate Bill',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
