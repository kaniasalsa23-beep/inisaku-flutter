import 'package:flutter/foundation.dart';
import '../models/currency_rate_model.dart';
import '../services/currency_service.dart';

class CurrencyProvider extends ChangeNotifier {
  final CurrencyService _service;

  CurrencyRatesModel _rates = CurrencyRatesModel.fallback();
  bool _isLoading = false;
  bool _hasLoadedOnce = false;

  CurrencyProvider(this._service);

  CurrencyRatesModel get rates => _rates;
  bool get isLoading => _isLoading;
  bool get hasLoadedOnce => _hasLoadedOnce;

  Future<void> loadRates() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    _rates = await _service.fetchRates();
    _hasLoadedOnce = true;
    _isLoading = false;
    notifyListeners();
  }
}
