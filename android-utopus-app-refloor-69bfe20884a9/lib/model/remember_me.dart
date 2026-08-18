class RememberMe {
  final String email;
  final String password;
  final bool isRemember;

  RememberMe({
    required this.email,
    required this.password,
    required this.isRemember,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'isRemember': isRemember ? 1 : 0,
    };
  }

  factory RememberMe.fromJson(Map<String, dynamic> json) {
    return RememberMe(
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      isRemember: (json['isRemember'] ?? 0) == 1,
    );
  }
}
