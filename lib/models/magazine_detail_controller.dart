class MagazineDetailsResponse {
  final bool status;
  final MagazineDetails? data;

  MagazineDetailsResponse({required this.status, this.data});

  factory MagazineDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MagazineDetailsResponse(
      status: json['status'] == true,
      data: json['data'] is Map<String, dynamic>
          ? MagazineDetails.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MagazineDetails {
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

  MagazineDetails({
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

  factory MagazineDetails.fromJson(Map<String, dynamic> json) {
    return MagazineDetails(
      profileId: json['profile_id']?.toString() ?? '',
      magazineId: json['magazine_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      position: json['position']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }
}
