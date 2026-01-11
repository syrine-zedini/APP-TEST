import 'dart:math';

class Video {
  final String id;
  final String title;
  final String description;
  final String url;
  final int likes;
  final int dislikes;
  final int views;
  final int popularity; // Champ séparé
  final String thumbnail;
  final DateTime createdAt;

  Video({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.likes,
    required this.dislikes,
    required this.views,
    required this.popularity, // Reçu de l'API
    required this.thumbnail,
    required this.createdAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Sans titre',
      description: json['description']?.toString() ?? 'Pas de description',
      url: json['url']?.toString() ?? '',
      likes: (json['likes'] is int) ? json['likes'] : 0,
      dislikes: (json['dislikes'] is int) ? json['dislikes'] : 0,
      views: (json['views'] is int) ? json['views'] : 0,
      popularity: (json['popularity'] is int)
          ? json['popularity']
          : ((json['likes'] is int ? json['likes'] : 0) -
              (json['dislikes'] is int
                  ? json['dislikes']
                  : 0)), // Calculé si manquant
      thumbnail: _generateThumbnail(json['title']?.toString() ?? 'Video'),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  static String _generateThumbnail(String title) {
    final colors = ['FF6B6B', '4ECDC4', 'FFD166', '06D6A0', '118AB2'];
    final random = Random(title.hashCode);
    final color = colors[random.nextInt(colors.length)];
    final shortTitle =
        title.length > 20 ? '${title.substring(0, 20)}...' : title;
    return 'https://via.placeholder.com/300x200/$color/FFFFFF?text=${Uri.encodeComponent(shortTitle)}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'url': url,
      'likes': likes,
      'dislikes': dislikes,
      'views': views,
      'popularity': popularity,
      'thumbnail': thumbnail,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
