//+------------------------------------------------------------------+
//|                                   LunqFX_XAUUSD_Risk_HUD.mq5     |
//|                                     Copyright 2026, LunqFX (MIT) |
//|   https://github.com/LunqFX/xauusd-gold-trading-toolkit-mt4-mt5  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, LunqFX (MIT License)"
#property link      "https://github.com/LunqFX/xauusd-gold-trading-toolkit-mt4-mt5"
#property version   "1.00"
#property description "Read-only XAUUSD (Gold) ATR volatility, live spread cost, session clock, and fixed-risk lot size HUD."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input double InpRiskPercent      = 1.0;   // Risk per trade (% of account balance)
input int    InpAtrPeriod        = 14;    // ATR volatility period (closed candles)
input double InpSlAtrMultiplier  = 1.5;   // Suggested Stop Loss distance (x ATR)
input int    InpBrokerGmtOffset  = 2;     // Broker server offset from GMT (hours)
input bool   InpUseEquity        = false; // Calculate risk from Equity instead of Balance

int g_atrHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Determine active Gold trading session in GMT                     |
//+------------------------------------------------------------------+
string GetGoldSessionGMT(const int gmtHour)
{
   if(gmtHour >= 21 || gmtHour < 1)
      return "ROLLOVER / WIDE SPREAD";
   if(gmtHour >= 1 && gmtHour < 7)
      return "ASIAN CONSOLIDATION";
   if(gmtHour >= 7 && gmtHour < 12)
      return "LONDON SESSION";
   if(gmtHour >= 12 && gmtHour < 16)
      return "LONDON-NY OVERLAP (PEAK)";
   return "NEW YORK AFTERNOON";
}

//+------------------------------------------------------------------+
//| Clamp and normalize lot size to broker contract rules            |
//+------------------------------------------------------------------+
double NormalizeVolume(const double rawLots)
{
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(stepLot <= 0.0) stepLot = 0.01;

   double clamped = MathMax(minLot, MathMin(maxLot, rawLots));
   double stepped = MathFloor(clamped / stepLot) * stepLot;
   return NormalizeDouble(MathMax(minLot, stepped), 2);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   g_atrHandle = iATR(_Symbol, _Period, InpAtrPeriod);
   if(g_atrHandle == INVALID_HANDLE)
   {
      Print("LunqFX_XAUUSD_Risk_HUD: failed to create ATR handle.");
      return INIT_FAILED;
   }
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   Comment("");
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < InpAtrPeriod + 2)
      return rates_total;

   double atrBuf[];
   ArraySetAsSeries(atrBuf, true);
   if(CopyBuffer(g_atrHandle, 0, 1, 1, atrBuf) <= 0)
      return rates_total;

   double atrPrice = atrBuf[0]; // Closed candle [1] ATR in price units (USD/oz for XAUUSD)
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double spreadPrice = MathMax(0.0, ask - bid);

   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double contract  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE);

   double slDistancePrice = atrPrice * InpSlAtrMultiplier;
   double baseCapital = InpUseEquity ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = baseCapital * (InpRiskPercent / 100.0);

   double lossPerLot = 0.0;
   if(tickSize > 0.0 && tickValue > 0.0)
      lossPerLot = (slDistancePrice / tickSize) * tickValue;

   double suggestedLots = (lossPerLot > 0.0) ? NormalizeVolume(riskMoney / lossPerLot) : 0.0;
   double pipSize = (_Digits == 2 || _Digits == 3) ? 0.10 : _Point * 10.0;
   double atrPips = (pipSize > 0.0) ? atrPrice / pipSize : 0.0;
   double spreadPips = (pipSize > 0.0) ? spreadPrice / pipSize : 0.0;
   double spreadPctAtr = (atrPrice > 0.0) ? (spreadPrice / atrPrice) * 100.0 : 0.0;
   double pipValuePerStdLot = (tickSize > 0.0 && tickValue > 0.0) ? (pipSize / tickSize) * tickValue : 0.0;

   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int gmtHour = (dt.hour - InpBrokerGmtOffset) % 24;
   if(gmtHour < 0) gmtHour += 24;

   string hud = StringFormat(
      "LunqFX XAUUSD Risk & Volatility HUD (MIT)\n"
      "--------------------------------------------\n"
      "Symbol: %s | Contract: %.0f | Digits: %d\n"
      "Session (GMT %02d:%02d): %s\n"
      "ATR(%d) [Closed Bar]: $%.2f (%.1f pips)\n"
      "Live Spread: $%.2f (%.1f pips | %.1f%% of ATR)\n"
      "Pip Value (1.00 lot): $%.2f / pip ($0.10 move)\n"
      "--------------------------------------------\n"
      "Risk Budget (%.2f%%): $%.2f\n"
      "Suggested SL (%.1fx ATR): $%.2f (%.1f pips)\n"
      "Position Size: %.2f lots\n"
      "1R / 2R / 3R Targets: $%.2f / $%.2f / $%.2f",
      _Symbol, contract, _Digits,
      gmtHour, dt.min, GetGoldSessionGMT(gmtHour),
      InpAtrPeriod, atrPrice, atrPips,
      spreadPrice, spreadPips, spreadPctAtr,
      pipValuePerStdLot,
      InpRiskPercent, riskMoney,
      InpSlAtrMultiplier, slDistancePrice, (pipSize > 0.0 ? slDistancePrice / pipSize : 0.0),
      suggestedLots,
      slDistancePrice, slDistancePrice * 2.0, slDistancePrice * 3.0
   );

   Comment(hud);
   return rates_total;
}
//+------------------------------------------------------------------+
