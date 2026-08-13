class PatientModel {
  final String id;
  final String firstName;
  final String lastName;
  final int age;
  final String gender;
  final String phone;
  final String admissionDate;
  final String admissionType;
  final String? address;
  final String? condition;
  final String status;

  PatientModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.gender,
    required this.phone,
    required this.admissionDate,
    required this.admissionType,
    this.address,
    this.condition,
    this.status = 'Active',
  });

  String get fullName => '$firstName $lastName';

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: (json['id'] ?? '').toString(),
      firstName: json['first_name'] ?? json['firstName'] ?? '',
      lastName: json['last_name'] ?? json['lastName'] ?? '',
      age: json['age'] is int
          ? json['age']
          : int.tryParse(json['age']?.toString() ?? '') ?? 0,
      gender: json['gender'] ?? 'Other',
      phone: json['phone']?.toString() ?? '',
      admissionDate: json['admission_date'] ?? json['admissionDate'] ?? '',
      admissionType:
          json['admission_type'] ?? json['admissionType'] ?? 'Routine',
      address: json['address'],
      condition: json['condition'],
      status: json['status'] ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'age': age,
      'gender': gender,
      'phone': phone,
      'admission_date': admissionDate,
      'admission_type': admissionType,
      'address': address,
      'condition': condition,
      'status': status,
    };
  }

  Map<String, dynamic> toApiJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'age': age,
      'gender': gender,
      'phone': phone,
      'admission_date': admissionDate,
      'admission_type': admissionType,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (condition != null && condition!.isNotEmpty) 'condition': condition,
      'status': status,
    };
  }
}
