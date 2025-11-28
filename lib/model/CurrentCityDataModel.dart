class CurrentCityDataModel {
  String _cityname;
  var _lon;
  var _lat;
  String _main;
  String _description;
  var _temp;
  var _temp_min;
  var _temp_max;
  var _pressure;
  var _humidity;
  var _wind_speed;
  var _date_time;
  String _country;
  var _sunrise;
  var _sunset;

   CurrentCityDataModel(this._cityname, this._lon, this._lat, this._main,
      this._description, this._temp, this._temp_min, this._temp_max,
      this._pressure, this._humidity, this._wind_speed, this._date_time,
      this._country, this._sunrise, this._sunset);

  get sunset => _sunset;

  get sunrise => _sunrise;

  String get country => _country;

  get date_time => _date_time;

  get wind_speed => _wind_speed;

  get humidity => _humidity;

  get pressure => _pressure;

  get temp_max => _temp_max;

  get temp_min => _temp_min;

  get temp => _temp;

  String get description => _description;

  String get main => _main;

  get lat => _lat;

  get lon => _lon;

  String get cityname => _cityname;


}