import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather/weather.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc() : super(WeatherInitial()) {
    on<FetchWeather>((event, emit) async {
      emit(WeatherLoading());
      try {
        // --- ADDED LOGS FOR DEBUGGING ---
        String apiKey = dotenv.env['API_KEY'] ?? 'Key not found';
        print('=== WEATHER BLOC DEBUG ===');
        print('1. API Key Loaded: ${apiKey == 'Key not found' ? 'FAIL' : 'SUCCESS'}');
        
        // Only print the first 4 characters of the key to verify it's the right one
        if (apiKey.length > 4 && apiKey != 'Key not found') {
          print('2. Key starts with: ${apiKey.substring(0, 4)}...');
        }
        
        print('3. Fetching for Location -> Lat: ${event.position.latitude}, Lon: ${event.position.longitude}');
        // --------------------------------

        WeatherFactory wf = WeatherFactory(apiKey, language: Language.ENGLISH);
        Weather weather = await wf.currentWeatherByLocation(
          event.position.latitude, 
          event.position.longitude
        );
        
        print('4. API Success! Location found: ${weather.areaName}');
        emit(WeatherSuccess(weather));
        
      } catch (e, stackTrace) {
        // --- ADDED ERROR LOGS ---
        print('!!! WEATHER API ERROR !!!');
        print('Exact Error: $e');
        print('StackTrace: $stackTrace');
        // ------------------------
        
        emit(WeatherFailure());
      }
    });
  }
}