import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const MovieApp());

// استبدل هذه الروابط لاحقًا بروابط Google Cloud Storage
const movies = [
  Movie(
    title: 'Big Buck Bunny',
    description: 'فيلم أنيميشن مفتوح المصدر من مؤسسة Blender.',
    url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
  ),
  Movie(
    title: 'Sintel',
    description: 'فيلم قصير مفتوح المصدر من مؤسسة Blender.',
    url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
  ),
  Movie(
    title: 'Tears of Steel',
    description: 'فيلم خيال علمي قصير مفتوح المصدر.',
    url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4',
  ),
];

class Movie {
  final String title, description, url;
  const Movie({
    required this.title,
    required this.description,
    required this.url,
  });
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أفلامي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF141414),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'أفلامي',
            style: TextStyle(
                color: Color(0xFFE50914), fontWeight: FontWeight.bold),
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: movies.length,
          itemBuilder: (context, i) {
            final m = movies[i];
            return Card(
              color: const Color(0xFF222222),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const Icon(Icons.play_circle_fill,
                    size: 48, color: Color(0xFFE50914)),
                title: Text(m.title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(m.description),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PlayerScreen(movie: m)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class PlayerScreen extends StatefulWidget {
  final Movie movie;
  const PlayerScreen({super.key, required this.movie});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late VideoPlayerController _video;
  ChewieController? _chewie;

  @override
  void initState() {
    super.initState();
    _video = VideoPlayerController.networkUrl(Uri.parse(widget.movie.url));
    _video.initialize().then((_) {
      setState(() {
        _chewie = ChewieController(
          videoPlayerController: _video,
          autoPlay: true,
          aspectRatio: 16 / 9,
        );
      });
    });
  }

  @override
  void dispose() {
    _chewie?.dispose();
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _chewie == null
                ? const Center(child: CircularProgressIndicator())
                : Chewie(controller: _chewie!),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(widget.movie.description,
                style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
