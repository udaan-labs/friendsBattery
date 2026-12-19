# friends_battery_api.model.CreateServiceBillRequest

## Load the model package
```dart
import 'package:friends_battery_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**serviceType** | **String** |  | 
**amount** | **num** |  | 
**customerName** | **String** |  | 
**customerNumber** | **String** |  | 
**vehicleNumber** | **String** |  | [optional] 
**place** | **String** | Required when service_type is JUMPSTART | [optional] 
**paymentMode** | **String** |  | [optional] [default to 'CASH']
**locationId** | **int** | SA/Admin only: attribute service bill to this in-scope shop/warehouse. Ignored for Seller/Employee. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


