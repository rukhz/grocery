class UserModel {
  final int id;
  final String? userId;
  final String? staffId;
  final String? customerId;
  final String name;
  final String? companyName;
  final String primaryNumber;
  final String? secondaryNumber;
  final String? email;
  final String? emailVerifiedAt;
  final String? address;
  final String? information;

  const UserModel({
    required this.id,
    this.userId,
    this.staffId,
    this.customerId,
    required this.name,
    this.companyName,
    required this.primaryNumber,
    this.secondaryNumber,
    this.email,
    this.emailVerifiedAt,
    this.address,
    this.information,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      userId: json['user_id'] as String?,
      staffId: json['staff_id'] as String?,
      customerId: json['customer_id'] as String?,
      name: json['name'] as String? ?? 'User',
      companyName: json['company_name'] as String?,
      primaryNumber: json['primary_number'] as String? ?? '',
      secondaryNumber: json['secondary_number'] as String?,
      email: json['email'] as String?,
      emailVerifiedAt: json['email_verified_at'] as String?,
      address: json['address'] as String?,
      information: json['information'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'staff_id': staffId,
      'customer_id': customerId,
      'name': name,
      'company_name': companyName,
      'primary_number': primaryNumber,
      'secondary_number': secondaryNumber,
      'email': email,
      'email_verified_at': emailVerifiedAt,
      'address': address,
      'information': information,
    };
  }
}
