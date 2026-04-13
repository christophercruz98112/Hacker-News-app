class UserModel {
  final String id;
  final int created;
  final int karma;
  final String about;
  final List<dynamic> submitted;

  UserModel.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? '',
        created = json['created'] ?? 0,
        karma = json['karma'] ?? 0,
        about = json['about'] ?? '',
        submitted = json['submitted'] as List<dynamic>? ?? [];

  String get createdDate {
    final date = DateTime.fromMillisecondsSinceEpoch(created * 1000);
    return '${date.day}/${date.month}/${date.year}';
  }

  int get submittedCount => submitted.length;
}