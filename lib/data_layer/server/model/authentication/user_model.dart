
class UserModel {
  final String username;
  final String email;
  final String phoneNumber;
  final String country;
  final String userPassword;
  final String designation;
  final String role;
  final String photo;

  UserModel({
    this.username = "",
    required this.email,
    this.phoneNumber = "",
    this.country = "",
    required this.userPassword,
    this.designation = "",
    this.role = "",
    this.photo = "",
  });

  Map<String, dynamic> toJson() {
    return {
      "userName": username,
      "userEmail": email,
      "phone": phoneNumber,
      "country": country,
      "userPassword": userPassword,
      "designation": designation,
      "role": role,
      "photo": photo,
    };
  }
}
