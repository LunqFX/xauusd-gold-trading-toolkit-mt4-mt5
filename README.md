# XAUUSD Gold Position Size, Pip Value & Volatility Toolkit (MT4 / MT5)

**Open-source MIT toolkit for XAUUSD (Gold) traders:** an interactive browser calculator for Gold lot sizing, 2-digit vs 3-digit broker pip values, margin checks, and a live 24-hour GMT Gold session clock — paired with read-only MT4/MT5 ATR Risk HUD indicators (`.mq4` / `.mq5`) and a zero-dependency Node.js CLI.

[![Live Gold Calculator](https://img.shields.io/badge/Live_XAUUSD_Calculator-Open_Web_App-10B981?style=for-the-badge)](https://lunqfx.github.io/xauusd-gold-trading-toolkit-mt4-mt5/)
[![License: MIT](https://img.shields.io/badge/License-MIT-0D0F12?style=for-the-badge)](LICENSE)
[![MetaTrader 4 & 5](https://img.shields.io/badge/MT4_%26_MT5-MQL4_%2F_MQL5-2563EB?style=for-the-badge)](mql5/LunqFX_XAUUSD_Risk_HUD.mq5)

---

## Why XAUUSD Position Sizing Trips Up Traders

Unlike major Forex pairs (`EURUSD`, `GBPUSD`), brokers quote Spot Gold (`XAUUSD` / `GOLD`) with either **2 decimals** (`2650.45`) or **3 decimals** (`2650.450`), and contract sizes vary (`100 oz` standard vs `10 oz` mini). Entering a Forex lot size or confusing points with pips on Gold regularly leads to **10x over-risking** or breaching a prop-firm 5% daily loss limit in a single stop.

This repository gives you three zero-dependency MIT tools to size every XAUUSD trade accurately:

1. **Interactive Web Calculator (GitHub Pages):** [lunqfx.github.io/xauusd-gold-trading-toolkit-mt4-mt5](https://lunqfx.github.io/xauusd-gold-trading-toolkit-mt4-mt5/) — runs 100% locally in your browser with instant XAUUSD lot size, `$0.10` pip value, spread-to-SL ratio, required margin, FTMO 5% daily loss buffer, and a live GMT Gold session volatility clock.
2. **MT5 & MT4 Chart Risk HUD (`mql5/` & `mql4/`):** Read-only indicator that queries your broker's real `SYMBOL_TRADE_CONTRACT_SIZE`, `SYMBOL_TRADE_TICK_VALUE`, closed-bar `ATR(14)`, live spread, and GMT session to display exact fixed-risk lot sizing directly on your XAUUSD chart.
3. **Node.js CLI Calculator (`scripts/xauusd_risk_cli.mjs`):** Fast command-line XAUUSD sizing and R-multiple planner.

---

## XAUUSD Pip Value Quick Reference (100 oz Standard Contract)

| Gold Price Move | Gold Pips (`$0.10`) | 2-Digit Broker Points (`0.01`) | 3-Digit Broker Points (`0.001`) | `0.01` Lot | `0.10` Lot | `1.00` Lot |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`$0.10`** | `1.0 pip` | `10 pts` | `100 pts` | `$0.10` | `$1.00` | `$10.00` |
| **`$1.00`** | `10.0 pips` | `100 pts` | `1,000 pts` | `$1.00` | `$10.00` | `$100.00` |
| **`$5.00`** | `50.0 pips` | `500 pts` | `5,000 pts` | `$5.00` | `$50.00` | `$500.00` |
| **`$10.00`** | `100.0 pips` | `1,000 pts` | `10,000 pts` | `$10.00` | `$100.00` | `$1,000.00` |

---

## Best Time to Trade XAUUSD (24-Hour GMT Session Volatility)

| GMT Window | Gold Session | Typical H1 Range | Execution Characteristics |
| :--- | :--- | :---: | :--- |
| **`01:00 – 07:00 GMT`** | Asian Consolidation | `$4 – $8` | Tight compression; useful for marking pre-London highs and lows |
| **`07:00 – 12:00 GMT`** | London Session | `$8 – $15` | Volatility expansion and directional breakouts |
| **`12:00 – 16:00 GMT`** | London–NY Overlap | `$12 – $24` | Peak Gold liquidity, tightest spreads, major US economic releases |
| **`16:00 – 21:00 GMT`** | New York Afternoon | `$5 – $10` | Cooling momentum and late-day mean reversion |
| **`21:00 – 01:00 GMT`** | Rollover Window | Wide spreads | Spreads often widen `3x–10x`; avoid tight stops or market orders |

---

## Installation (MT4 & MT5 Risk HUD)

### MetaTrader 5
1. Download `mql5/LunqFX_XAUUSD_Risk_HUD.mq5` (or grab it from [Releases](https://github.com/LunqFX/xauusd-gold-trading-toolkit-mt4-mt5/releases)).
2. Copy into `MQL5/Indicators/` and compile in MetaEditor (`F7` — compiles with `0 errors, 0 warnings`).
3. Attach to any `XAUUSD` chart (`M15`, `H1`, or `H4`). Set `InpRiskPercent` (default `1.0%`), `InpSlAtrMultiplier` (default `1.5`), and `InpBrokerGmtOffset`.

### MetaTrader 4
1. Download `mql4/LunqFX_XAUUSD_Risk_HUD.mq4`.
2. Copy into `MQL4/Indicators/`, compile (`F7`), and attach to your `XAUUSD` chart.

### Node.js CLI
```bash
node scripts/xauusd_risk_cli.mjs 10000 1.0 6.50
# Arguments: <balanceUSD> <riskPercent> <stopLossUSD> [contractOz=100] [leverage=100] [goldPrice=2650]
```

---

## Companion Open-Source Tools & Gold Indicators

- **Need free key session levels for Gold?** Download the free **Gold Levels** MT4/MT5 indicator on [lunqfx.com/free-indicators/gold-levels](https://lunqfx.com/free-indicators/gold-levels?utm_source=github&utm_medium=readme&utm_campaign=xauusd-toolkit).
- **Want to log real XAUUSD rollover spread spikes on your broker?** Use [mt4-mt5-broker-spread-slippage-logger](https://github.com/LunqFX/mt4-mt5-broker-spread-slippage-logger).
- **Want to verify any Gold indicator for repainting?** Use [mt4-mt5-non-repainting-tester](https://github.com/LunqFX/mt4-mt5-non-repainting-tester).
- **Looking for non-repainting Gold & multi-market execution systems?** Explore **KINETIC Indicator & EA** (Multi-market test results across Gold, Indices, and Forex — Portfolio PF `2.36`, `59.5%` WR across 6 markets) and **AURUM** at [lunqfx.com](https://lunqfx.com?utm_source=github&utm_medium=readme&utm_campaign=xauusd-toolkit) — backed by a 14-day Demo & Strategy Tester Guarantee.

---

## License

MIT License — see [LICENSE](LICENSE).
