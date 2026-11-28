class UserModel {
  UserModel({required this.userName, required this.email, required this.uid});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userName: json['userName'] as String,
      email: json['email'] as String,
      uid: json['uid'] as String,
    );
  }

  final String userName;
  final String email;
  final String uid;

  Map<String, dynamic> toJson() => {
    'userName': userName,
    'email': email,
    'uid': uid,
  };
}
