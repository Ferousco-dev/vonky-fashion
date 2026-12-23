/// A team you belong to, or have asked to join.
class Team {
  const Team({
    required this.id,
    required this.name,
    required this.role,
    required this.pending,
  });

  factory Team.fromJson(Map<String, Object?> json) => Team(
    id: json['id']! as String,
    name: json['name']! as String,
    role: json['role']! as String,
    pending: json['status'] == 'pending',
  );

  final String id;
  final String name;
  final String role;

  /// True until the team's admin lets you in.
  final bool pending;
}

/// What an admin can switch on or off for a worker, with the words shown.
const permNames = {
  'see_sizes': 'See sizes',
  'edit_sizes': 'Change sizes',
  'add_cloths': 'Add cloths',
  'edit_customers': 'Change customer details',
  'see_phones': 'See phone numbers',
  'amounts': 'See prices',
  'edit_amounts': 'Set prices',
  'see_receipts': 'See receipts',
  'receipts': 'Make receipts',
};

/// The switches in groups, as the admin reads them.
const permGroups = {
  'Sizes': ['see_sizes', 'edit_sizes'],
  'Cloths': ['add_cloths'],
  'Customers': ['edit_customers', 'see_phones'],
  'Prices': ['amounts', 'edit_amounts'],
  'Receipts': ['see_receipts', 'receipts'],
};

// Changing a thing needs seeing it. The server holds the same rule.
const _needs = {
  'edit_sizes': 'see_sizes',
  'edit_amounts': 'amounts',
  'receipts': 'see_receipts',
};

/// [perms] with one switch flicked. Switching "change" on brings "see"
/// with it, and switching "see" off takes "change" away.
Set<String> flipPerm(Set<String> perms, String perm, bool on) => on
    ? {...perms, perm, ?_needs[perm]}
    : ({...perms}
        ..remove(perm)
        ..removeWhere((p) => _needs[p] == perm));

/// Who is signed in, the team they are in now, and all their teams.
class Me {
  const Me({
    required this.name,
    required this.email,
    this.photoId,
    this.shopId,
    this.shopName,
    this.shopCode,
    this.role,
    this.perms,
    this.teams = const [],
  });

  factory Me.fromJson(Map<String, Object?> json) {
    final user = json['user']! as Map<String, Object?>;
    final shop = json['shop'] as Map<String, Object?>?;
    return Me(
      name: user['name']! as String,
      email: user['email']! as String,
      photoId: user['photo_id'] as String?,
      shopId: shop?['id'] as String?,
      shopName: shop?['name'] as String?,
      shopCode: shop?['code'] as String?,
      role: shop?['role'] as String?,
      perms: (shop?['perms'] as List?)?.cast<String>().toSet(),
      teams: [
        for (final t in (json['teams'] as List?) ?? const [])
          Team.fromJson(t as Map<String, Object?>),
      ],
    );
  }

  final String name;

  /// Your picture as the account has it. Null when none was sent yet.
  final String? photoId;
  final String email;
  final String? shopId;
  final String? shopName;
  final String? shopCode;
  final String? role;

  /// Null when saved by an older version of the app.
  final Set<String>? perms;
  final List<Team> teams;

  bool get admin => role == 'admin';

  /// May you do this in the team you are in? The server decides for real;
  /// this only hides what would be refused.
  bool can(String perm) => admin || (perms?.contains(perm) ?? true);

  /// Your permissions as one word, to notice when they change.
  String get permKey =>
      admin ? 'admin' : (perms?.toList()?..sort())?.join(',') ?? '';
}
