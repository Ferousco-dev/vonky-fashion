import 'account.dart';

/// Someone in the team, or asking to join it.
class Person {
  const Person({
    required this.id,
    required this.name,
    required this.email,
    required this.admin,
    required this.pending,
    required this.perms,
  });

  factory Person.fromJson(Map<String, Object?> json) => Person(
    id: json['id']! as String,
    name: json['name']! as String,
    email: json['email']! as String,
    admin: json['role'] == 'admin',
    pending: json['status'] == 'pending',
    perms: (json['perms']! as List).cast<String>().toSet(),
  );

  final String id;
  final String name;
  final String email;
  final bool admin;
  final bool pending;
  final Set<String> perms;
}

/// The problem to show (or null) and the team as it is now.
typedef TeamReply = (String?, List<Person>);

/// Moving between teams, and what only the admin does: letting people in,
/// taking them out, and setting what each may do.
extension TeamApi on Account {
  /// Goes into another of your teams.
  Future<String?> switchShop(String id) async =>
      (await ask('POST', '/shops/switch', {'shop_id': id})).$1;

  Future<TeamReply> people() => _team('GET', '/team', null);

  Future<TeamReply> letIn(String userId) =>
      _team('POST', '/team/approve', {'user_id': userId});

  Future<TeamReply> takeOut(String userId) =>
      _team('POST', '/team/remove', {'user_id': userId});

  Future<TeamReply> setPerms(String userId, Set<String> perms) => _team(
    'PATCH',
    '/team/member',
    {'user_id': userId, 'perms': perms.toList()},
  );

  Future<TeamReply> _team(String method, String path, Object? body) async {
    final (problem, reply) = await ask(method, path, body);
    return (
      problem,
      [
        for (final p in (reply?['people'] as List?) ?? const [])
          Person.fromJson(p as Map<String, Object?>),
      ],
    );
  }
}
