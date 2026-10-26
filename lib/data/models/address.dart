import 'order.dart';

enum AddressLabel {
  home('Home'),
  work('Work'),
  other('Other');

  const AddressLabel(this.title);
  final String title;
}

/// An address saved to the member's address book.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.area,
    required this.city,
    this.postalCode = '',
    this.isDefault = false,
  });

  final String id;
  final AddressLabel label;
  final String fullName;
  final String phone;
  final String address;
  final String area;
  final String city;
  final String postalCode;
  final bool isDefault;

  String get singleLine => [
        address,
        area,
        if (postalCode.isEmpty) city else '$city $postalCode',
      ].join(', ');

  ShippingAddress toShipping() => ShippingAddress(
        fullName: fullName,
        phone: phone,
        address: address,
        area: area,
        city: city,
      );

  SavedAddress copyWith({bool? isDefault}) => SavedAddress(
        id: id,
        label: label,
        fullName: fullName,
        phone: phone,
        address: address,
        area: area,
        city: city,
        postalCode: postalCode,
        isDefault: isDefault ?? this.isDefault,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label.name,
        'fullName': fullName,
        'phone': phone,
        'address': address,
        'area': area,
        'city': city,
        'postalCode': postalCode,
        'isDefault': isDefault,
      };

  factory SavedAddress.fromJson(Map<String, dynamic> m) => SavedAddress(
        id: m['id'] as String,
        label: AddressLabel.values.asNameMap()[m['label']] ?? AddressLabel.other,
        fullName: m['fullName'] as String,
        phone: m['phone'] as String,
        address: m['address'] as String,
        area: m['area'] as String,
        city: m['city'] as String,
        postalCode: (m['postalCode'] as String?) ?? '',
        isDefault: (m['isDefault'] as bool?) ?? false,
      );
}
