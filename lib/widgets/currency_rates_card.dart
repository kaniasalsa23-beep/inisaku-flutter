import 'package:flutter/material.dart';
import '../models/currency_rate_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class CurrencyRatesCard extends StatelessWidget {
  final CurrencyRatesModel rates;
  final bool isLoading;
  final VoidCallback onRefresh;
  final bool isDesktop;

  const CurrencyRatesCard({
    super.key,
    required this.rates,
    required this.isLoading,
    required this.onRefresh,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 16 : 12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Kurs Mata Uang (API)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isDesktop ? 14 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: isLoading ? null : onRefresh,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoading)
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.gold,
                        ),
                      )
                    else
                      Icon(
                        rates.isLive ? Icons.wifi : Icons.cloud_off_outlined,
                        size: 13,
                        color: rates.isLive ? c.gold : c.sub,
                      ),
                    const SizedBox(width: 4),
                    Text(
                      isLoading
                          ? 'Memuat...'
                          : (rates.isLive ? 'Live IDR' : 'Offline Cache'),
                      style: TextStyle(
                        fontSize: isDesktop ? 12 : 11,
                        fontWeight: FontWeight.w600,
                        color: rates.isLive ? c.gold : c.sub,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.refresh_rounded,
                      size: 14,
                      color: c.sub,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isDesktop ? 12 : 8),
          Row(
            children: [
              Expanded(
                child: _RateBox(
                  code: 'USD',
                  value: isLoading
                      ? '...'
                      : AppFormatters.formatRupiah(rates.usdInIdr),
                  isDesktop: isDesktop,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RateBox(
                  code: 'SGD',
                  value: isLoading
                      ? '...'
                      : AppFormatters.formatRupiah(rates.sgdInIdr),
                  isDesktop: isDesktop,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RateBox(
                  code: 'EUR',
                  value: isLoading
                      ? '...'
                      : AppFormatters.formatRupiah(rates.eurInIdr),
                  isDesktop: isDesktop,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RateBox extends StatelessWidget {
  final String code;
  final String value;
  final bool isDesktop;

  const _RateBox({
    required this.code,
    required this.value,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 12 : 9,
        vertical: isDesktop ? 10 : 7,
      ),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            code,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: c.gold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.tabular(
              TextStyle(
                fontSize: isDesktop ? 13 : 11.5,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
