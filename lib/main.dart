import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Импорт наших экранов из папки screens
import 'screens/home_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/my_tracks_screen.dart';
import 'screens/seting_screen.dart';

/*
━━━━━━━━━━━━━━━━━━━━
🚀 ТОЧКА ВХОДА (MAIN)
━━━━━━━━━━━━━━━━━━━━
*/
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(HolyMusicApp(prefs: prefs));
}

/*
━━━━━━━━━━━━━━━━━━━━
🎵 МОДЕЛИ ДАННЫХ
━━━━━━━━━━━━━━━━━━━━
*/
class Track {
  final String id;
  final String title;
  final String artist;
  final String url;
  final String coverUrl;
  final String vibe;

  Track(this.id, this.title, this.artist, this.url, this.coverUrl, this.vibe);
}

class User {
  final String name;
  final String email;

  User(this.name, this.email);
}

/*
━━━━━━━━━━━━━━━━━━━━
📦 БАЗА ДАННЫХ (MOCK)
━━━━━━━━━━━━━━━━━━━━
*/
final tracks = [
  Track("1", "Свет Истины", "Worship Team", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3", "https://picsum.photos/seed/10/400", "Прославление"),
  Track("2", "Утренний Псалом", "Hillsong Style", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3", "https://picsum.photos/seed/11/400", "Спокойствие"),
  Track("3", "Энергия Духа", "Youth Crew", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3", "https://picsum.photos/seed/12/400", "Раскачать танцпол"),
  Track("4", "Путь к Нему", "Grace", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3", "https://picsum.photos/seed/13/400", "Прославление"),
  Track("5", "Небесный Вайб", "Acoustic", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3", "https://picsum.photos/seed/14/400", "Чилл"),
  Track("6", "Только Вперед", "Движение", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3", "https://picsum.photos/seed/15/400", "Раскачать танцпол"),
  Track("7", "Holy Spirit Flow", "Worship Team", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3", "https://picsum.photos/seed/16/400", "Прославление"),
  Track("8", "Faith Anthem", "Praise Crew", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3", "https://picsum.photos/seed/17/400", "Спокойствие"),
  Track("9", "Благодать", "Choir", "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3", "https://picsum.photos/seed/18/400", "Чилл"),
];

/*
━━━━━━━━━━━━━━━━━━━━
🎨 УПРАВЛЕНИЕ ТЕМАМИ (THEMES)
━━━━━━━━━━━━━━━━━━━━
*/
class AppThemes {
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    primaryColor: const Color(0xFFD6A848),
    cardColor: Colors.white,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black87),
      bodyMedium: TextStyle(color: Colors.black54),
      titleLarge: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFFD6A848),
      unselectedItemColor: Colors.grey,
    ),
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212),
    primaryColor: const Color(0xFFC5A371),
    cardColor: const Color(0xFF1E1E1E),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF1A1A1A),
      selectedItemColor: Color(0xFFC5A371),
      unselectedItemColor: Colors.grey,
    ),
  );
}

/*
━━━━━━━━━━━━━━━━━━━━
🚀 КОРНЕВОЙ ВИДЖЕТ
━━━━━━━━━━━━━━━━━━━━
*/
class HolyMusicApp extends StatefulWidget {
  final SharedPreferences prefs;
  const HolyMusicApp({super.key, required this.prefs});

  @override
  State<HolyMusicApp> createState() => _HolyMusicAppState();

  static _HolyMusicAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_HolyMusicAppState>()!;
}

class _HolyMusicAppState extends State<HolyMusicApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final isLight = widget.prefs.getBool('isLightMode') ?? false;
    _themeMode = isLight ? ThemeMode.light : ThemeMode.dark;

    final savedName = widget.prefs.getString('userName');
    final savedEmail = widget.prefs.getString('userEmail');
    if (savedName != null && savedEmail != null) {
      currentUser = User(savedName, savedEmail);
    }
  }

  void changeTheme(ThemeMode mode) {
    setState(() => _themeMode = mode);
    widget.prefs.setBool('isLightMode', mode == ThemeMode.light);
  }

  void loginUser(User user) {
    setState(() => currentUser = user);
    widget.prefs.setString('userName', user.name);
    widget.prefs.setString('userEmail', user.email);
  }

  void logout() {
    setState(() => currentUser = null);
    widget.prefs.remove('userName');
    widget.prefs.remove('userEmail');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Holy Music',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: _themeMode,
      home: currentUser == null 
          ? RegisterScreen(onDone: loginUser) 
          : MainAppScreen(user: currentUser!, prefs: widget.prefs),
    );
  }
}

/*
━━━━━━━━━━━━━━━━━━━━
🔐 ЭКРАН АВТОРИЗАЦИИ
━━━━━━━━━━━━━━━━━━━━
*/
class RegisterScreen extends StatefulWidget {
  final Function(User) onDone;
  const RegisterScreen({super.key, required this.onDone});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = Theme.of(context).primaryColor;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark 
                ? [const Color(0xFF1E1E1E), const Color(0xFF121212)]
                : [const Color(0xFFFFFFFF), const Color(0xFFE0E0E0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.music_note_rounded, size: 80, color: accentColor),
                const SizedBox(height: 20),
                Text("Добро пожаловать", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28)),
                const SizedBox(height: 10),
                Text("Слушай музыку с душой", style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16)),
                const SizedBox(height: 40),
                _buildTextField(nameCtrl, "Ваше имя", Icons.person, isDark),
                const SizedBox(height: 15),
                _buildTextField(emailCtrl, "Email почта", Icons.email, isDark, type: TextInputType.emailAddress),
                const SizedBox(height: 15),
                _buildTextField(passCtrl, "Пароль", Icons.lock, isDark, isPass: true),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accentColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 5),
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      final email = emailCtrl.text.trim();
                      if(name.isNotEmpty && email.isNotEmpty) {
                        widget.onDone(User(name, email));
                      }
                    },
                    child: const Text("ВОЙТИ / СОЗДАТЬ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2)),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, bool isDark, {bool isPass = false, TextInputType? type}) {
    return TextField(
      controller: ctrl,
      obscureText: isPass,
      keyboardType: type,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[600]),
        prefixIcon: Icon(icon, color: isDark ? Colors.grey[400] : Colors.grey[600]),
        filled: true,
        fillColor: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}

/*
━━━━━━━━━━━━━━━━━━━━
🎧 ОСНОВНОЙ ЭКРАН ПРИЛОЖЕНИЯ (ОБОЛОЧКА С НАВИГАЦИЕЙ)
━━━━━━━━━━━━━━━━━━━━
*/
class MainAppScreen extends StatefulWidget {
  final User user;
  final SharedPreferences prefs;
  const MainAppScreen({super.key, required this.user, required this.prefs});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _currentTab = 0;
  String _exploreFilter = "Все";
  List<Track> _currentPlaylist = tracks;
  final player = AudioPlayer();
  int _currentIndex = 0;
  Set<String> _likedIds = {};

  @override
  void initState() {
    super.initState();
    _loadLikedTracks();
    _loadTrack(_currentIndex);
    player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        nextTrack();
      }
    });
  }

  void _loadLikedTracks() {
    final saved = widget.prefs.getStringList('likedTracks');
    if (saved != null) {
      setState(() => _likedIds = saved.toSet());
    }
  }

  void _toggleLike(String id) {
    setState(() {
      if (_likedIds.contains(id)) {
        _likedIds.remove(id);
      } else {
        _likedIds.add(id);
      }
    });
    widget.prefs.setStringList('likedTracks', _likedIds.toList());
  }

  Future<void> _loadTrack(int index, {List<Track>? newPlaylist}) async {
    if (newPlaylist != null) _currentPlaylist = newPlaylist;
    setState(() => _currentIndex = index);
    try {
      await player.setUrl(_currentPlaylist[_currentIndex].url);
    } catch (e) {
      debugPrint("Ошибка загрузки трека: $e");
    }
  }

  void togglePlay() {
    player.playing ? player.pause() : player.play();
    setState(() {});
  }

  void nextTrack() {
    if (_currentPlaylist.isEmpty) return;
    int next = (_currentIndex + 1) % _currentPlaylist.length;
    _loadTrack(next);
    player.play();
  }

  void prevTrack() {
    if (_currentPlaylist.isEmpty) return;
    int prev = (_currentIndex - 1 + _currentPlaylist.length) % _currentPlaylist.length;
    _loadTrack(prev);
    player.play();
  }

  void navigateToExplore(String filter) {
    setState(() {
      _exploreFilter = filter;
      _currentTab = 1; 
    });
  }

 void _showMoodPicker() {
    final moods = ["Прославление", "Спокойствие", "Чилл", "Раскачать танцпол"];
    String? selectedMood; // Локальная переменная для отслеживания выбора

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // Используем StatefulBuilder, чтобы кнопки обновлялись внутри меню
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final accent = Theme.of(context).primaryColor;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    "Какой сейчас вайб?",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 25),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: moods.map((m) {
                      final isSelected = selectedMood == m;

                      return GestureDetector(
                        onTap: () {
                          // 1. Обновляем состояние внутри модалки (чтобы кнопка "загорелась")
                          setModalState(() => selectedMood = m);

                          // 2. Логика переключения треков
                          final filtered = tracks.where((t) => t.vibe == m).toList();
                          if (filtered.isNotEmpty) {
                            _loadTrack(0, newPlaylist: filtered);
                            player.play();
                          }

                          // 3. Закрываем через небольшую задержку, чтобы юзер увидел "свечение"
                          Future.delayed(const Duration(milliseconds: 300), () {
                            if (mounted) Navigator.pop(context);
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            // Сама кнопка остается прозрачной или темной
                            color: isSelected ? accent.withOpacity(0.1) : Colors.transparent,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isSelected ? accent : Colors.grey.withOpacity(0.3),
                              width: 1.5,
                            ),
                            // Эффект свечения (Shadow)
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: accent.withOpacity(0.4),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : [],
                          ),
                          child: Text(
                            m,
                            style: TextStyle(
                              // Текст "загорается" цветом акцента
                              color: isSelected ? accent : Colors.grey,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).primaryColor;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(isDark),
            Expanded(
              child: IndexedStack(
                index: _currentTab,
                children: [
                  HomeScreen(
                    accent: accent,
                    isDark: isDark,
                    player: player,
                    onTogglePlay: togglePlay,
                    onShowMoodPicker: _showMoodPicker,
                    onChangeTab: (idx) => setState(() => _currentTab = idx),
                    onNavigateToExplore: navigateToExplore,
                  ),
                  ExploreTab(
                    filter: _exploreFilter,
                    likedIds: _likedIds,
                    onTrackSelect: (track) {
                      _loadTrack(tracks.indexOf(track), newPlaylist: tracks);
                      player.play();
                    },
                    onLikeToggle: _toggleLike,
                  ),
                  MyTracksScreen(
                    likedIds: _likedIds,
                    onLikeToggle: _toggleLike,
                    onTrackSelect: (index, list) {
                      _loadTrack(index, newPlaylist: list);
                      player.play();
                    },
                  ),
                  SettingsTab(
                    user: widget.user, 
                    onLogout: () {
                      HolyMusicApp.of(context).logout();
                    }
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) {
          setState(() {
            _currentTab = i;
            if (i == 1) _exploreFilter = "Все"; // Сброс при тапе
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Главная"),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Обзор"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Мои"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Настройки"),
        ],
      ),
      bottomSheet: _buildMiniPlayer(isDark, accent),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).primaryColor,
            child: Text(widget.user.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Text("Привет, ${widget.user.name}", style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          Icon(Icons.search, color: Theme.of(context).textTheme.bodyLarge?.color, size: 28),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer(bool isDark, Color accent) {
    if (_currentPlaylist.isEmpty) return const SizedBox.shrink();
    final currentTrack = _currentPlaylist[_currentIndex];

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity! < 0) _openFullScreenPlayer();
      },
      onTap: _openFullScreenPlayer,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
        ),
        child: Column(
          children: [
            StreamBuilder<Duration>(
              stream: player.positionStream,
              builder: (context, snapshot) {
                final pos = snapshot.data ?? Duration.zero;
                final dur = player.duration ?? const Duration(seconds: 1);
                return SizedBox(
                  height: 2,
                  child: LinearProgressIndicator(
                    value: pos.inMilliseconds / dur.inMilliseconds,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                );
              }
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(currentTrack.coverUrl, width: 45, height: 45, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(currentTrack.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                          Text(currentTrack.artist, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(_likedIds.contains(currentTrack.id) ? Icons.favorite : Icons.favorite_border, 
                        color: _likedIds.contains(currentTrack.id) ? accent : Theme.of(context).iconTheme.color),
                      onPressed: () => _toggleLike(currentTrack.id),
                    ),
                    StreamBuilder<PlayerState>(
                      stream: player.playerStateStream,
                      builder: (context, snapshot) {
                        final playing = snapshot.data?.playing ?? false;
                        return IconButton(
                          onPressed: togglePlay,
                          icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: accent, size: 36),
                        );
                      }
                    ),
                    IconButton(onPressed: nextTrack, icon: Icon(Icons.skip_next, color: Theme.of(context).iconTheme.color)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openFullScreenPlayer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => FullScreenPlayer(
        player: player,
        playlist: _currentPlaylist,
        currentIndex: _currentIndex,
        likedIds: _likedIds,
        onLikeToggle: _toggleLike,
        onNext: nextTrack,
        onPrev: prevTrack,
      )
    );
  }
}

/*
━━━━━━━━━━━━━━━━━━━━━
🎛 ПОЛНОЭКРАННЫЙ ПЛЕЕР (КАК В VK / SPOTIFY)
━━━━━━━━━━━━━━━━━━━━━
*/
class FullScreenPlayer extends StatefulWidget {
  final AudioPlayer player;
  final List<Track> playlist;
  final int currentIndex;
  final Set<String> likedIds;
  final Function(String) onLikeToggle;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  const FullScreenPlayer({
    super.key, required this.player, required this.playlist, required this.currentIndex,
    required this.likedIds, required this.onLikeToggle, required this.onNext, required this.onPrev
  });

  @override
  State<FullScreenPlayer> createState() => _FullScreenPlayerState();
}

class _FullScreenPlayerState extends State<FullScreenPlayer> {
  late Track track;
  bool isDragging = false;

  @override
  void initState() {
    super.initState();
    track = widget.playlist[widget.currentIndex];
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes;
    final sec = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$min:$sec";
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).primaryColor;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.keyboard_arrow_down, size: 32), onPressed: () => Navigator.pop(context)),
        title: Text("Сейчас играет", style: Theme.of(context).textTheme.bodyMedium),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'cover_${track.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(track.coverUrl, width: MediaQuery.of(context).size.width, height: MediaQuery.of(context).size.width - 60, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(track.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24), overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 5),
                      Text(track.artist, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 18)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(widget.likedIds.contains(track.id) ? Icons.favorite : Icons.favorite_border, 
                    color: widget.likedIds.contains(track.id) ? accent : Theme.of(context).iconTheme.color, size: 30),
                  onPressed: () {
                    widget.onLikeToggle(track.id);
                    setState(() {});
                  },
                )
              ],
            ),
            const SizedBox(height: 20),
            StreamBuilder<Duration>(
              stream: widget.player.positionStream,
              builder: (context, snapshot) {
                final pos = snapshot.data ?? Duration.zero;
                final dur = widget.player.duration ?? const Duration(seconds: 1);
                return Column(
                  children: [
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        activeTrackColor: accent,
                        inactiveTrackColor: Colors.grey.withOpacity(0.3),
                        thumbColor: accent,
                      ),
                      child: Slider(
                        min: 0,
                        max: dur.inMilliseconds.toDouble(),
                        value: (pos.inMilliseconds.toDouble()).clamp(0, dur.inMilliseconds.toDouble()),
                        onChangeStart: (_) => isDragging = true,
                        onChanged: (val) {},
                        onChangeEnd: (val) {
                          widget.player.seek(Duration(milliseconds: val.toInt()));
                          isDragging = false;
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(pos), style: Theme.of(context).textTheme.bodyMedium),
                        Text(_formatDuration(dur), style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    )
                  ],
                );
              }
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(icon: Icon(Icons.shuffle, color: Theme.of(context).iconTheme.color), onPressed: (){}),
                IconButton(icon: const Icon(Icons.skip_previous, size: 40), onPressed: () {
                  widget.onPrev();
                  Navigator.pop(context);
                }),
                StreamBuilder<PlayerState>(
                  stream: widget.player.playerStateStream,
                  builder: (context, snapshot) {
                    final playing = snapshot.data?.playing ?? false;
                    return GestureDetector(
                      onTap: () {
                        playing ? widget.player.pause() : widget.player.play();
                      },
                      child: Container(
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                        child: Icon(playing ? Icons.pause : Icons.play_arrow, size: 50, color: Colors.white),
                      ),
                    );
                  }
                ),
                IconButton(icon: const Icon(Icons.skip_next, size: 40), onPressed: () {
                  widget.onNext();
                  Navigator.pop(context);
                }),
                IconButton(icon: Icon(Icons.repeat, color: Theme.of(context).iconTheme.color), onPressed: (){}),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}