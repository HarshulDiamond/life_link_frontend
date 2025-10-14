class RegisterUserRequest {
  final String? name;
  final String? email;
  final String? number;
  final String? bloodGroup;
  final String? pincode;
  final bool? available;
  final double? longitude;
  final double? latitude;
  final DateTime? dob;
  final String? sex;

  RegisterUserRequest({
    this.name,
    this.email,
    this.number,
    this.bloodGroup,
    this.pincode,
    this.available,
    this.longitude,
    this.latitude,
    this.dob,
    this.sex,
  });

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (number != null) 'number': number,
      if (bloodGroup != null) 'bloodGroup': bloodGroup,
      if (pincode != null) 'pincode': pincode,
      if (available != null) 'available': available,
      if (sex != null) 'sex': sex,
      if (dob != null) 'dob': dob!.toIso8601String(),
      if (latitude != null && longitude != null)
        'location': {
          'type': 'Point',
          'coordinates': [longitude, latitude],
        },
    };
  }
  factory RegisterUserRequest.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    return RegisterUserRequest(
      name: json['name'],
      email: json['email'],
      number: json['number'],
      bloodGroup: json['bloodGroup'],
      pincode: json['pincode'],
      available: json['available'],
      sex: json['sex'],
      dob: json['dob'] != null ? DateTime.parse(json['dob']) : null,
      longitude: location != null && location['coordinates'] != null
          ? (location['coordinates'][0] as num).toDouble()
          : null,
      latitude: location != null && location['coordinates'] != null
          ? (location['coordinates'][1] as num).toDouble()
          : null,
    );
  }
}


class RegisterUserResponse {
  final bool? success;
  final String? message;
  final String? token;
  final UserData? user;

  RegisterUserResponse({this.success, this.message, this.user,this.token});

  factory RegisterUserResponse.fromJson(Map<String, dynamic> json) {
    return RegisterUserResponse(
      success: json['success'],
      token: json['token'],
      message: json['message'],
      user: json['user'] != null ? UserData.fromJson(json['user']) : null,
    );
  }
}

class UserData {
  final String? id;
  final String? name;
  final String? email;
  final String? number;
  final String? bloodGroup;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final bool? available;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserData({
    this.id,
    this.name,
    this.email,
    this.number,
    this.bloodGroup,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.available,
    this.createdAt,
    this.updatedAt,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      number: json['number'],
      bloodGroup: json['bloodGroup'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      available: json['available'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }
}
