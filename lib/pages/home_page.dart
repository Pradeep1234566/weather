import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weather_app/services/location_service.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:weather_app/widgets/drawertile.dart';
import 'package:weather_app/widgets/fade_animation.dart';
import 'package:weather_app/widgets/hourly_tile.dart';
import 'package:weather_app/widgets/weather_tile.dart';
import 'package:weather_app/widgets/weekly.dart';
import 'package:geocoding/geocoding.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? currentWeather;
  Map<String, dynamic>? forecastWeather;
  bool isLoading = true;
  String? cityName;

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  Future<void> loadWeather() async {
    try {
      print("\n========== WEATHER START ==========\n");

      final position = await LocationService().getCurrentLocation();
      print("✔ Location: ${position.latitude}, ${position.longitude}");

      final placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      final place = placemarks.first;
      cityName = "${place.locality}, ${place.country}";

      final cw = await WeatherService()
          .getCurrentWeather(position.latitude, position.longitude);
      final fw = await WeatherService()
          .getForecast(position.latitude, position.longitude);

      setState(() {
        currentWeather = cw;
        forecastWeather = fw;
        isLoading = false;
      });

      print("✔ Weather Loaded Successfully");
      print("\n========== WEATHER END ==========\n");
    } catch (e) {
      print("❌ ERROR: $e");
    }
  }

  String getDayName(DateTime date) {
    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return days[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 16, 53, 98),
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.cardDark,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
              child: const Text("Weather App",
                  style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            drawerTile(Icons.location_on, "Current Location"),
            drawerTile(Icons.search, "Search City"),
            drawerTile(Icons.star, "Saved Locations"),
            drawerTile(Icons.calendar_month, "7-Day Forecast"),
            drawerTile(Icons.access_time, "Hourly Forecast"),
            drawerTile(Icons.color_lens, "Theme Mode"),
            drawerTile(Icons.settings, "Settings"),
            drawerTile(Icons.info, "About"),
          ],
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 16, 53, 98),
              Color(0xFF071524),
            ],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : FadeSlide(
                  duration: 800,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Text(
                          cityName ?? "Loading...",
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 20,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 20),

                        /// Weather Animation
                        Lottie.asset(
                          'lib/assets/sunny.json',
                          width: 200,
                        ),
                        const SizedBox(height: 20),

                        /// Temperature
                        Text(
                          "${currentWeather!['main']['temp'].round()}°C",
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 64,
                              fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 10),

                        /// Condition
                        Text(
                          currentWeather!['weather'][0]['main'],
                          style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 20,
                              fontWeight: FontWeight.w400),
                        ),

                        const SizedBox(height: 40),

                        /// DETAILS CARD
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  WeatherDetailItem(
                                      icon: "💧",
                                      title: "Humidity",
                                      value:
                                          "${currentWeather!['main']['humidity']}%"),
                                  WeatherDetailItem(
                                      icon: "💨",
                                      title: "Wind",
                                      value:
                                          "${currentWeather!['wind']['speed']} m/s"),
                                  WeatherDetailItem(
                                      icon: "🔍",
                                      title: "Pressure",
                                      value:
                                          "${currentWeather!['main']['pressure']} mb"),
                                ],
                              ),

                              const SizedBox(height: 20),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  WeatherDetailItem(
                                      icon: "💫",
                                      title: "Feels Like",
                                      value:
                                          "${currentWeather!['main']['feels_like'].round()}°C"),
                                  WeatherDetailItem(
                                      icon: "👁️",
                                      title: "Visibility",
                                      value:
                                          "${(currentWeather!['visibility'] / 1000).toStringAsFixed(1)} km"),
                                  WeatherDetailItem(
                                      icon: "🌡️",
                                      title: "Temp",
                                      value:
                                          "${currentWeather!['main']['temp'].round()}°C"),
                                ],
                              ),

                              const SizedBox(height: 30),

                              /// HOURLY FORECAST
                              const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text("Hourly Forecast",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600))),
                              const SizedBox(height: 15),

                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(8, (index) {
                                    final hourData =
                                        forecastWeather!['list'][index];
                                    final time =
                                        DateTime.fromMillisecondsSinceEpoch(
                                                hourData['dt'] * 1000)
                                            .hour;
                                    final temp =
                                        hourData['main']['temp'].round();
                                    final condition =
                                        hourData['weather'][0]['main'];

                                    String icon = "☀️";
                                    if (condition == "Clouds") icon = "☁️";
                                    if (condition == "Rain") icon = "🌧️";
                                    if (condition == "Thunderstorm")
                                      icon = "⛈️";

                                    return HourlyTile(
                                        time: "$time:00",
                                        icon: icon,
                                        temp: "$temp°");
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        /// WEEKLY FORECAST
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text("Weekly Forecast",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),

                        const SizedBox(height: 15),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: List.generate(7, (index) {
                              final idx = index * 8;
                              if (idx >= forecastWeather!['list'].length)
                                return const SizedBox();

                              final dayData = forecastWeather!['list'][idx];
                              final date = DateTime.fromMillisecondsSinceEpoch(
                                  dayData['dt'] * 1000);

                              final temp = dayData['main']['temp'].round();
                              final condition = dayData['weather'][0]['main'];

                              String icon = "☀️";
                              if (condition == "Clouds") icon = "☁️";
                              if (condition == "Rain") icon = "🌧️";
                              if (condition == "Thunderstorm") icon = "⛈️";

                              return WeeklyTile(
                                  day: getDayName(date),
                                  icon: icon,
                                  temp: "$temp°C");
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class AppColors {
  static const Color primary = Color(0xFF156BEB);
  static const Color cardDark = Color(0xFF0F1A29);
}
