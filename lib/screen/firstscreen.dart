import 'package:flutter/material.dart';
import 'package:weatherapp/api/apifile.dart';

class Firstscreen extends StatefulWidget {
  const Firstscreen({super.key});

  @override
  State<Firstscreen> createState() => _FirstscreenState();
}

class _FirstscreenState extends State<Firstscreen> {
  final TextEditingController latController = TextEditingController();
  final TextEditingController lonController = TextEditingController();
  Apifile api = Apifile();

  Map<String, dynamic>? weatherData;
  String? errorMessage;
  bool isLoading = false;

  void fetchWeather() async {
    final lat = double.tryParse(latController.text.trim());
    final lon = double.tryParse(lonController.text.trim());

    if (lat == null || lon == null) {
      setState(() => errorMessage = 'Please enter valid numbers');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      weatherData = null;
    });

    try {
      final data = await api.callApi(lat, lon);
      setState(() {
        weatherData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue.shade100,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔹 Input Section
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: latController,
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: lonController,
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: fetchWeather,
                    child: const Text('Go'),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🔹 State Handling
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (errorMessage != null)
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                )
              else if (weatherData != null)
                Expanded(child: buildWeatherUI())
              else
                const Text('Enter coordinates and press Go'),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Weather Display Section
  Widget buildWeatherUI() {
    final current = weatherData!['current'];
    final daily = weatherData!['daily'];
    final hourly = weatherData!['hourly'];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '${current['temperature_2m']}°C',
            style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'Mostly Sunny',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),

          const SizedBox(height: 20),

          // 🔹 Hourly Forecast
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hourly Forecast',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 8,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wb_sunny, color: Colors.orange),
                            const SizedBox(height: 5),
                            Text('${hourly['temperature_2m'][index]}°'),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 🔹 10-Day Forecast
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '10-Day Forecast',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: daily['time'].length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.wb_sunny),
                      title: Text('${daily['time'][index]}'),
                      trailing: Text(
                        '${daily['temperature_2m_min'][index]}° / ${daily['temperature_2m_max'][index]}°',
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
