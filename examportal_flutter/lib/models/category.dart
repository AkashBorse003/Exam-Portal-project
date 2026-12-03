class Category {
  final int? cid;
  final String title;
  final String description;

  Category({this.cid, required this.title, this.description = ''});

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        cid: (j['cid'] as num?)?.toInt(),
        title: (j['title'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        if (cid != null) 'cid': cid,
        'title': title,
        'description': description,
      };
}
