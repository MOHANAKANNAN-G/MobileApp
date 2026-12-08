class MagazineProfile {
  final String profileId;
  final String magazineId;
  final String title;
  final String content;
  final String author;
  final String url;
  final String date;
  final String image;
  final String position;
  final String type;

  MagazineProfile({
    required this.profileId,
    required this.magazineId,
    required this.title,
    required this.content,
    required this.author,
    required this.url,
    required this.date,
    required this.image,
    required this.position,
    required this.type,
  });

  factory MagazineProfile.fromJson(Map<String, dynamic> json) {
    return MagazineProfile(
      profileId: '${json['profile_id'] ?? ''}',
      magazineId: '${json['magazine_id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      content: '${json['content'] ?? ''}',
      author: '${json['author'] ?? 'Unknown'}',
      url: '${json['url'] ?? ''}',
      date: '${json['date'] ?? ''}',
      image: '${json['image'] ?? ''}',
      position: '${json['position'] ?? ''}',
      type: '${json['type'] ?? 'profile'}',
    );
  }
}
