import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class Forecast extends StatefulWidget {
  const Forecast({super.key});

  @override
  State<StatefulWidget> createState() => _ForecastState();
  }

class _ForecastState extends State<Forecast> {
  bool _loading = false;
  Position? _location;

  @override
  void initState() {
    super.initState();
    _loading =true;
    _getLocation().then((position) {
      setState(() {
        _location = position;

      });
      debugPrint("Location: $position");
      getTimeseries(
      position.latitude.toString(),
      position.longitude.toString(),
      );
      _loading = false;
    });
  }

  Future<Position> _getLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception ("Locaton is not available");
    }
    return await GeolocatorPlatform.instance.getCurrentPosition();
  }

  Future<List<dynamic>> getTimeseries(String latitude, String longitude) async {
    final response = await http.get(
    Uri.https("api.met.no", "weatherapi/locationforecast/2.0/compact",{
     "lat" :latitude,
     "lon" :longitude,
     }),
     headers: {'User-Agent': 'MyApp/1.0 (carmenleekuurmaa@gmail.com)'}
     );
     if(response.statusCode !=200) {
      throw Exception('HTTP error ${response.statusCode}');
     }
     final data = jsonDecode(response.body);
     debugPrint('Data: $data');
     setState(() {
      _loading = false;
     });
     return data ['properties']['timeseries'];
   }

  @override
  Widget build(BuildContext context) {
    return _loading 
       ? Center(child: CircularProgressIndicator())
       : Scaffold(appBar: AppBar(title: Text('Wheater Forecast')),
       body: FutureBuilder(future:getTimeseries (latitude,longitude), builder: builder),);
       
    
  }
}

class Locationapermission {
}