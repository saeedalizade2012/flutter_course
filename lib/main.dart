import 'dart:async';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_course/model/CurrentCityDataModel.dart';
import 'package:flutter_course/model/ForecastDaysModel.dart';
import 'package:progress_indicators/progress_indicators.dart';
import 'package:intl/intl.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  late Future<CurrentCityDataModel> currentWeatherFuture;
  late StreamController<List<ForecastDaysModel>> streamForecastDays;


  TextEditingController textEditingController = TextEditingController();


  var city_name = "Tehran";
  var lat;
  var lon;
  @override
  void initState() {

    super.initState();
    currentWeatherFuture = SendRequestCurrentWeather(city_name);
    streamForecastDays = StreamController<List<ForecastDaysModel>>();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          'Weather App',
          style: TextStyle(color: Colors.white),
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            itemBuilder: (BuildContext context) {
              return {'Login', 'SignUp','profile'}.map((String choice) {
                return PopupMenuItem<String>(
                  value: choice,
                  child: Text(choice),
                );
              }).toList();
            },
          ),
        ],
      ),

      body: FutureBuilder<CurrentCityDataModel>(

        future: currentWeatherFuture,
        builder: (context, snapshot){
            if(snapshot.data != null){

              CurrentCityDataModel? cityDataModel = snapshot.data;
              sendRequest7DaysForecast(lat, lon);

              final formatter = DateFormat.jm();
              var sunrise = formatter.format(
                  DateTime.fromMillisecondsSinceEpoch(
                    cityDataModel?.sunrise * 1000,
                    isUtc: false,
                  ).toLocal()
              );

              var sunset = formatter.format(
                  DateTime.fromMicrosecondsSinceEpoch(
                      cityDataModel?.sunset * 1000,
                      isUtc: false
                  ).toLocal()
              );

              return Container(
                decoration: BoxDecoration(
                    image: DecorationImage(
                        fit: BoxFit.cover,
                        image: AssetImage('images/bg.jpg')
                    )
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 7,sigmaY: 7),
                  child: Center(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 15),
                                child: ElevatedButton(onPressed: (){
                                  print(textEditingController.text);
                                   setState(() {
                                     currentWeatherFuture = SendRequestCurrentWeather(textEditingController.text);
                                   });
                                }, child: Text('Find')),
                              ),
                              Expanded(
                                  child:TextField(
                                    style: TextStyle(color: Colors.white),
                                    controller:textEditingController,
                                    decoration: InputDecoration(
                                        hintText: 'Enter the city name',
                                        hintStyle: TextStyle(color: Colors.white),
                                        border: UnderlineInputBorder()
                                    ),
                                  )
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top:50),
                          child: Text(
                            cityDataModel!.cityname,
                            style: const TextStyle(color: Colors.white, fontSize: 35),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 15),
                          child: Text(cityDataModel.description, style: TextStyle(color: Colors.grey, fontSize: 20),),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 30),
                          child: setIconForMain(cityDataModel),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Text('${cityDataModel.temp}\u00B0', style: TextStyle(color: Colors.white, fontSize: 60)),
                        ),
                        Row(
                          mainAxisAlignment: .center,
                          children: [
                            Column(
                              children: [
                                Text('max',style: TextStyle(color: Colors.grey[700],fontSize: 20)),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text('${cityDataModel.temp_max}\u00B0',style: TextStyle(color: Colors.white,fontSize: 20)),
                                )
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10,right: 10),
                              child: Container(
                                width: 1,
                                height: 60,
                                color: Colors.grey,
                              ),
                            ),
                            Column(
                              children: [
                                Text('min',style: TextStyle(color: Colors.grey[700],fontSize: 20)),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text('${cityDataModel.temp_min}\u00B0',style: TextStyle(color: Colors.white,fontSize: 20)),
                                )
                              ],
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            color: Colors.grey,
                            height: 1,
                            width: double.infinity,
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          height: 100,
                          child: Center(
                            child: StreamBuilder<List<ForecastDaysModel>>(
                              stream: streamForecastDays.stream,
                              builder: (context, snapshot){
                                if(snapshot.data != null) {
                                  List<ForecastDaysModel>? forecastDays = snapshot.data ;
                                  return  ListView.builder(
                                      shrinkWrap: true,
                                      scrollDirection: Axis.horizontal,
                                      itemCount: 40,
                                      itemBuilder: (BuildContext context, int pos){
                                        return listViewItems(forecastDays![pos]);
                                      });
                                }else{
                                  return Center(
                                    child: JumpingDotsProgressIndicator(
                                      color: Colors.blue,
                                      fontSize: 100,
                                      dotSpacing: 2,
                                    ),
                                  );
                                }
                              },

                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            color: Colors.grey,
                            height: 1,
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10,bottom: 10),
                          child: Row(
                            mainAxisAlignment: .center,
                            children: [
                              Column(
                                children: [
                                  Text('wind Speed', style: TextStyle(color: Colors.grey, fontSize: 15),),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text('${cityDataModel.wind_speed} m/s', style: TextStyle(color: Colors.white),),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10,right: 10),
                                child: Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.grey,
                                ),
                              ),
                              Column(
                                children: [
                                  Text('sunrise', style: TextStyle(color: Colors.grey, fontSize: 15),),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text(sunrise, style: TextStyle(color: Colors.white),),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10,right: 10),
                                child: Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.grey,
                                ),
                              ),
                              Column(
                                children: [
                                  Text('sunset', style: TextStyle(color: Colors.grey, fontSize: 15),),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text(sunset, style: TextStyle(color: Colors.white),),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10,right: 10),
                                child: Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.grey,
                                ),
                              ),
                              Column(
                                children: [
                                  Text('humidity', style: TextStyle(color: Colors.grey, fontSize: 15),),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text('${cityDataModel.humidity}%', style: TextStyle(color: Colors.white),),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
              );
            }else{
              return Center(
                child: JumpingDotsProgressIndicator(
                  color: Colors.blue,
                  fontSize: 100,
                  dotSpacing: 2,

                ),
              );
            }
        }

      ),
    );
  }

  Image setIconForMain(model) {
    String description = model.description;
    if (description == "clear sky") {
      return Image(
        image: AssetImage(  'images/icons8-sun-96.png',  ));
    } else if (description == "few clouds") {
      return Image(image: AssetImage('images/icons8-partly-cloudy-day-80.png'));
    } else if (description.contains("clouds")) {
      return Image(image: AssetImage('images/icons8-clouds-80.png'));
    } else if (description.contains("thunderstorm")) {
      return Image(image: AssetImage('images/icons8-storm-80.png'));
    } else if (description.contains("drizzle")) {
      return Image(image: AssetImage('images/icons8-rain-cloud-80.png'));
    } else if (description.contains("rain")) {
      return Image(image: AssetImage('images/icons8-heavy-rain-80.png'));
    } else if (description.contains("snow")) {
      return Image(image: AssetImage('images/icons8-snow-80.png'));
    } else {
      return Image(image: AssetImage('images/icons8-windy-weather-80.png'));
    }
  }

  SizedBox listViewItems(ForecastDaysModel forecastDays){
    return SizedBox(
      height: 50,
      width: 120,
      child: Card(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: [
              Center(child: Text(forecastDays.dateTime,style: TextStyle(color: Colors.grey,fontSize: 15))),
              Expanded(child: setIconForMain(forecastDays)),
              Text('${forecastDays.temp.round().toString()}\u00B0',style: TextStyle(color: Colors.white,fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Future<CurrentCityDataModel> SendRequestCurrentWeather(String city_name) async {
    var api_key = 'ee2f0336f1db6557aa22e18ea2cefbfd';


    var response = await Dio().get(
      "https://api.openweathermap.org/data/2.5/weather",
      queryParameters: {
        'q': city_name,
        'appid': api_key,
        'units': 'metric'
      },
    );

    var json = response.data;



    lon =   json['coord']['lon'];
    lat =   json['coord']['lat'];
    var data_model = CurrentCityDataModel(
      json['name'],
      json['coord']['lon'],
      json['coord']['lat'],
      json['weather'][0]['main'],
      json['weather'][0]['description'],
      json['main']['temp'],
      json['main']['temp_min'],
      json['main']['temp_max'],
      json['main']['pressure'],
      json['main']['humidity'],
      json['wind']['speed'],
      json['dt'],
      json['sys']['country'],
      json['sys']['sunrise'],
      json['sys']['sunset'],
    );

    return data_model;
  }

  void sendRequest7DaysForecast(lat, lon) async {
    List<ForecastDaysModel> list = []; // تعریف list
  
    try {
      var api_key = 'ee2f0336f1db6557aa22e18ea2cefbfd';


      var response = await Dio().get(
        "https://api.openweathermap.org/data/2.5/forecast", // اضافه کردن https://
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': api_key,
          'units': 'metric'
        },
      );

      var json = response.data;


      final formatter = DateFormat('MMMd HH:mm');

      for (int i = 0; i < 40; i++) {
        var model = json['list'][i];
        var dt = formatter.format(
          DateTime.fromMillisecondsSinceEpoch(
            model['dt'] * 1000,
            isUtc: false,
          ).toLocal()
        );
        
        ForecastDaysModel forecastDaysModel = ForecastDaysModel(
          dt,
          model['main']['temp'],
          model['weather'][0]['main'],
          model['weather'][0]['description']
        );

        list.add(forecastDaysModel);
      }
      
      // اضافه کردن لیست به stream بعد از اتمام حلقه
      streamForecastDays.add(list);
      
    } on DioException catch (exception) {
      print(exception.response?.statusCode);
      print(exception.response?.statusMessage);
      
      // تعریف snackBar
      final snackBar = SnackBar(
        content: Text('خطا در دریافت اطلاعات: ${exception.message}'),
        backgroundColor: Colors.red,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

}
