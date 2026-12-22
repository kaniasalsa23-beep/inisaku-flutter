import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency_rate_model.dart';
import 'storage_service.dart';

class CurrencyService {
  static const String _endpoint = 'https://open.er-api.com/v6/latest/IDR';
  final StorageService _storage;

  CurrencyService(this._storage);

  Future<CurrencyRatesModel> fetchRates() async {
    try {
      final response = await http
          .get(Uri.parse(_endpoint))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final rates = data['rates'] as Map<String, dynamic>?;
        if (rates != null) {
          final usdRate = (rates['USD'] as num?)?.toDouble();
          final sgdRate = (rates['SGD'] as num?)?.toDouble();
          final eurRate = (rates['EUR'] as num?)?.toDouble();

          if (usdRate != null &&
              usdRate > 0 &&
              sgdRate != null &&
              sgdRate > 0 &&
              eurRate != null &&
              eurRate > 0) {
            final result = CurrencyRatesModel(
              usdInIdr: 1 / usdRate,
              sgdInIdr: 1 / sgdRate,
              eurInIdr: 1 / eurRate,
              isLive: true,
              updatedAt: DateTime.now(),
            );
            await _storage.saveCurrencyRates(result);
            return result;
          }
        }
      }
    } catch (_) {
      // Fall through to cached or offline fallback
    }

    final cached = await _storage.getCachedCurrencyRates();
    return cached ?? CurrencyRatesModel.fallback();
  }
}
