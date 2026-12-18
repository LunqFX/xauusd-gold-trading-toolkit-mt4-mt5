//+------------------------------------------------------------------+
//|                                   LunqFX_XAUUSD_Risk_HUD.mq4     |
//|                                     Copyright 2026, LunqFX (MIT) |
//|   https://github.com/LunqFX/xauusd-gold-trading-toolkit-mt4-mt5  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, LunqFX (MIT License)"
#property link      "https://github.com/LunqFX/xauusd-gold-trading-toolkit-mt4-mt5"
#property version   "1.00"
#property strict
#property indicator_chart_window

input double InpRiskPercent      = 1.0;   // Risk per trade (% of account balance)
input int    InpAtrPeriod        = 14;    // ATR volatility period (closed candles)
input double InpSlAtrMultiplier  = 1.5;   // Suggested Stop Loss distance (x ATR)
input int    InpBrokerGmtOffset  = 2;     // Broker server offset from GMT (hours)
input bool   InpUseEquity        = false; // Calculate risk from Equity instead of Balance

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
   double minLot  = MarketInfo(Symbol(), MODE_MINLOT);
   double maxLot  = MarketInfo(Symbol(), MODE_MAXLOT);
   double stepLot = MarketInfo(Symbol(), MODE_LOTSTEP);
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
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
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

   double atrPrice = iATR(Symbol(), Period(), InpAtrPeriod, 1); // Closed candle [1]
   double spreadPrice = MathMax(0.0, Ask - Bid);

   double tickSize  = MarketInfo(Symbol(), MODE_TICKSIZE);
   double tickValue = MarketInfo(Symbol(), MODE_TICKVALUE);
   double contract  = MarketInfo(Symbol(), MODE_LOTSIZE);

   double slDistancePrice = atrPrice * InpSlAtrMultiplier;
   double baseCapital = InpUseEquity ? AccountEquity() : AccountBalance();
   double riskMoney = baseCapital * (InpRiskPercent / 100.0);

   double lossPerLot = 0.0;
   if(tickSize > 0.0 && tickValue > 0.0)
      lossPerLot = (slDistancePrice / tickSize) * tickValue;

   double suggestedLots = (lossPerLot > 0.0) ? NormalizeVolume(riskMoney / lossPerLot) : 0.0;
   double pipSize = (Digits == 2 || Digits == 3) ? 0.10 : Point * 10.0;
   double atrPips = (pipSize > 0.0) ? atrPrice / pipSize : 0.0;
   double spreadPips = (pipSize > 0.0) ? spreadPrice / pipSize : 0.0;
   double spreadPctAtr = (atrPrice > 0.0) ? (spreadPrice / atrPrice) * 100.0 : 0.0;
   double pipValuePerStdLot = (tickSize > 0.0 && tickValue > 0.0) ? (pipSize / tickSize) * tickValue : 0.0;

   int srvHour = TimeHour(TimeCurrent());
   int srvMin  = TimeMinute(TimeCurrent());
   int gmtHour = (srvHour - InpBrokerGmtOffset) % 24;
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
      Symbol(), contract, Digits,
      gmtHour, srvMin, GetGoldSessionGMT(gmtHour),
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
