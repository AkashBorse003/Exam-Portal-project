class AppUser {
  final int? id;
  final String username;
  final String firstname;
  final String lastname;
  final String email;
  final String phone;
  final bool enabled;
  final List<String> authorities;

  AppUser({
    this.id,
    required this.username,
    this.firstname = '',
    this.lastname = '',
    this.email = '',
    this.phone = '',
    this.enabled = true,
    this.authorities = const [],
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: (j['id'] as num?)?.toInt(),
        username: (j['username'] ?? '').toString(),
        firstname: (j['firstname'] ?? '').toString(),
        lastname: (j['lastname'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        phone: (j['phone'] ?? '').toString(),
        enabled: j['enabled'] == null ? true : j['enabled'] == true,
        authorities: ((j['authorities'] as List?) ?? [])
            .map((a) => (a is Map ? a['authority'] : a).toString())
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'firstname': firstname,
        'lastname': lastname,
        'email': email,
        'phone': phone,
        'enabled': enabled,
        'authorities': authorities.map((a) => {'authority': a}).toList(),
      };

  /// Same rule as Angular's LoginService.getUserRole():
  /// exactly one authority -> 'ADMIN' | 'Normal', anything else -> UNKNOWN_ROLE.
  String get role {
    if (authorities.length == 1) {
      final r = authorities.first;
      if (r == 'ADMIN') return 'ADMIN';
      if (r == 'Normal') return 'Normal';
    }
    return 'UNKNOWN_ROLE';
  }

  String get fullName => '$firstname $lastname'.trim();
}
