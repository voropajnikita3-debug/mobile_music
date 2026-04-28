import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async'; // Для работы таймера баннеров
import 'dart:math' as math; // Для математики вращения (пи) и искажения радиуса

// Переделали в StatefulWidget для поддержки анимаций, таймеров и состояния кнопки настроения
class HomeScreen extends StatefulWidget {
  final Color accent;
  final bool isDark;
  final AudioPlayer player;
  final VoidCallback onTogglePlay;
  final VoidCallback onShowMoodPicker; // Оставляем, если нужно вызывать внешнее окно, но пока меняем локальное состояние
  final Function(int) onChangeTab;
  final Function(String) onNavigateToExplore;

  const HomeScreen({
    super.key,
    required this.accent,
    required this.isDark,
    required this.player,
    required this.onTogglePlay,
    required this.onShowMoodPicker,
    required this.onChangeTab,
    required this.onNavigateToExplore,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  // Контроллеры для анимации плеера и баннеров
  late AnimationController _animController;
  late PageController _pageController;
  Timer? _bannerTimer;
  int _currentBannerPage = 0;

  // НОВОЕ: Состояние для кнопки "Настроить настроение" (включено/выключено)
  bool _isMoodActive = false;

  // Временные данные для баннеров (можешь заменить на картинки с админки)
  final List<Color> _dummyBanners = [Colors.blueAccent, Colors.purpleAccent, Colors.orangeAccent];

  @override
  void initState() {
    super.initState();
    
    // Инициализация анимации плеера (полный цикл за 2 секунды)
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Слушаем плеер. Если играет — крутим и пульсируем, если пауза — стоп
    widget.player.playerStateStream.listen((state) {
      if (state.playing) {
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });

    // Инициализация карусели баннеров и таймера на 5 секунд
    _pageController = PageController();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients) {
        _currentBannerPage++;
        if (_currentBannerPage >= _dummyBanners.length) {
          _currentBannerPage = 0; // Возвращаем в начало
        }
        _pageController.animateToPage(
          _currentBannerPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    // Обязательно очищаем ресурсы при закрытии экрана
    _animController.dispose();
    _pageController.dispose();
    _bannerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 30),
          Text("МИКС ДНЯ", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28, letterSpacing: 1.5)),
          const SizedBox(height: 20),
          
          // НОВОЕ: Анимированный плеер (вращается сам круг + неровности "от бассов")
          GestureDetector(
            onTap: widget.onTogglePlay,
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                // Вычисляем искажение радиуса для эффекта пульсации/басов
                double distortion = _animController.value * 2 * math.pi;
                double radius1 = 70 + math.sin(distortion) * 10; // Радиус меняется от 60 до 80
                double radius2 = 70 + math.cos(distortion) * 10;

                return Transform.rotate(
                  // Вращаем весь контейнер
                  angle: _animController.value * 2 * math.pi,
                  child: Container(
                    height: 140,
                    width: 140,
                    decoration: BoxDecoration(
                      // Используем кастомный радиус для создания неровностей
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(radius1),
                        topRight: Radius.circular(radius2),
                        bottomLeft: Radius.circular(radius2),
                        bottomRight: Radius.circular(radius1),
                      ),
                      gradient: LinearGradient(
                        colors: [widget.accent, widget.accent.withOpacity(0.6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        // Пульсирующая тень (волны)
                        BoxShadow(
                          color: widget.accent.withOpacity(0.4), 
                          blurRadius: 25 + (_animController.value * 15),
                          spreadRadius: 5 + (_animController.value * 10)
                        )
                      ],
                    ),
                    child: Center(
                      child: StreamBuilder<PlayerState>(
                        stream: widget.player.playerStateStream,
                        builder: (context, snapshot) {
                          final playing = snapshot.data?.playing ?? false;
                          
                          // Крутим иконку в обратную сторону, чтобы она оставалась визуально прямой 
                          // (так как весь контейнер вращается)
                          return Transform.rotate(
                            angle: -_animController.value * 2 * math.pi,
                            child: Icon(
                              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 70,
                              color: Colors.white,
                            ),
                          );
                        }
                      ),
                    ),
                  ),
                );
              }
            ),
          ),
          const SizedBox(height: 15),
          Text("Подобранно для вас", style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          
          // НОВОЕ: Кнопка настроения (светится при нажатии)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              // Если активно - берем цвет accent, иначе стандартный цвет
              backgroundColor: _isMoodActive ? widget.accent : (widget.isDark ? Colors.white10 : Colors.black12),
              foregroundColor: _isMoodActive ? Colors.white : (widget.isDark ? Colors.white : Colors.black),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            onPressed: () {
              // Меняем состояние при нажатии
              setState(() {
                _isMoodActive = !_isMoodActive;
              });
              // Если нужно вызвать еще и внешнее окно:
              // widget.onShowMoodPicker();
            },
            icon: const Icon(Icons.tune),
            label: Text(_isMoodActive ? "Настроение: Включено" : "Настроить настроение"),
          ),
          const SizedBox(height: 40),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(children: [
                  _navBox(context, "Мои треки", Icons.favorite, () => widget.onChangeTab(2)),
                  _navBox(context, "Новинки", Icons.new_releases, () => widget.onNavigateToExplore("Новинки")),
                ]),
                Row(children: [
                  _navBox(context, "Плейлисты", Icons.queue_music, () => widget.onNavigateToExplore("Плейлисты")),
                  _navBox(context, "Подкасты", Icons.mic, () => widget.onNavigateToExplore("Подкасты")),
                ]),
                
                const SizedBox(height: 30),

                // Блок с баннерами (меняются каждые 5 сек)
                SizedBox(
                  height: 120, // Высота баннера
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _dummyBanners.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: _dummyBanners[index],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text("Место под твой баннер", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // Заголовок "Рекомендованные треки"
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Рекомендованные треки", 
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 20)
                    ),
                    IconButton(
                      icon: Icon(Icons.arrow_forward, color: widget.accent),
                      onPressed: () => widget.onNavigateToExplore("Рекомендованные"), // Переход во вкладку Обзор
                    ),
                  ],
                ),
                
                const SizedBox(height: 10),

                // НОВОЕ: Рекомендованные треки (колонками по 3 вниз, с горизонтальной прокруткой)
                SizedBox(
                  height: 220, // Фиксированная высота для 3 строк треков
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal, // Прокрутка вправо
                    itemCount: 5, // 5 колонок для примера (итого 15 треков)
                    itemBuilder: (context, colIndex) {
                      return Container(
                        width: MediaQuery.of(context).size.width * 0.75, // Ширина одной колонки (75% экрана)
                        margin: const EdgeInsets.only(right: 15),
                        child: Column(
                          children: List.generate(3, (rowIndex) {
                            // Вычисляем сквозной номер трека
                            int trackNumber = (colIndex * 3) + rowIndex + 1;
                            
                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: widget.isDark ? Colors.white10 : Colors.black12,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.music_note, color: widget.accent),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Text(
                                        "Классный трек $trackNumber",
                                        style: Theme.of(context).textTheme.bodyMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 30), // Отступ в самом низу
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navBox(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(6),
          height: 70,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.isDark ? Colors.white10 : Colors.black12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: widget.accent, size: 20),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}