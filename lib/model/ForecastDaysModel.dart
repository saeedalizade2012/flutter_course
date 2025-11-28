class ForecastDaysModel {
  var _dateTime;
  var _temp;
  String _main;
  String _description;

ForecastDaysModel(this._dateTime, this._temp, this._main, this._description);
  get dateTime => _dateTime;
  get temp => _temp;
  String get main => _main;
  String get description => _description;
}
