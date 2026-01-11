import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/video_model.dart';
import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000';

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  ApiService._internal();

  Future<List<Video>> getVideos() async {
    try {
      print('🌐 Fetching videos from $baseUrl/api/videos');

      final response = await http.get(
        Uri.parse('$baseUrl/api/videos'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final videos = data.map((json) => Video.fromJson(json)).toList();
        print('✅ Loaded ${videos.length} videos');

        // Afficher les détails de chaque vidéo
        for (var video in videos) {
          print(
              '📹 Video: ${video.title} - Likes: ${video.likes} - Views: ${video.views}');
        }

        return videos;
      } else {
        print('❌ API Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load videos: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Network Error fetching videos: $e');
      throw Exception(
          'Impossible de se connecter au serveur. Vérifiez que le serveur Node.js est démarré sur $baseUrl');
    }
  }

  Future<User> registerUser(String username, String email) async {
    try {
      print('🌐 Registering user: $username, $email');
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/users/register'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode({
              'username': username,
              'email': email,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('📡 Register response: ${response.statusCode}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final user = User.fromJson(data['user']);
        print('✅ User registered: ${user.username}');
        return user;
      } else {
        print('❌ Register failed: ${response.body}');
        throw Exception('Failed to register: ${response.body}');
      }
    } catch (e) {
      print('❌ Error registering user: $e');
      throw Exception('Impossible de se connecter au serveur d\'inscription');
    }
  }

  Future<Video> likeVideo(String videoId, String userId) async {
    try {
      print('👍 Liking video $videoId by user $userId');
      final response = await http
          .patch(
            Uri.parse('$baseUrl/api/videos/$videoId/stats'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode({
              'action': 'like',
              'userId': userId,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Video.fromJson(data);
      } else {
        print('⚠️ Like failed: ${response.statusCode} - ${response.body}');
        throw Exception('Like failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error liking video: $e');
      throw e;
    }
  }

  Future<Video> dislikeVideo(String videoId, String userId) async {
    try {
      print('👎 Disliking video $videoId by user $userId');
      final response = await http
          .patch(
            Uri.parse('$baseUrl/api/videos/$videoId/stats'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode({
              'action': 'dislike',
              'userId': userId,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Video.fromJson(data);
      } else {
        print('⚠️ Dislike failed: ${response.statusCode} - ${response.body}');
        throw Exception('Dislike failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error disliking video: $e');
      throw e;
    }
  }

  Future<List<Video>> getTopVideos() async {
    try {
      print('🏆 Fetching top videos from $baseUrl/api/videos/top');
      final response = await http.get(
        Uri.parse('$baseUrl/api/videos/top'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final videos = data.map((json) => Video.fromJson(json)).toList();
        print('✅ Loaded ${videos.length} top videos');
        return videos;
      } else {
        print('⚠️ Top videos failed: ${response.statusCode}');
        // Fallback sur toutes les vidéos
        return await getVideos();
      }
    } catch (e) {
      print('❌ Error fetching top videos: $e');
      throw Exception('Impossible de récupérer les vidéos populaires');
    }
  }
}
