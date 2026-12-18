#!/usr/bin/env node
/**
 * LunqFX XAUUSD (Gold) Pip Value & Lot Size CLI Calculator (MIT License)
 * Zero-dependency command-line calculator for Gold (100 oz standard contract).
 *
 * Usage:
 *   node scripts/xauusd_risk_cli.mjs <balanceUSD> <riskPercent> <stopLossDollars> [contractOz=100] [leverage=100] [goldPrice=2650]
 *
 * Example:
 *   node scripts/xauusd_risk_cli.mjs 10000 1.0 6.50
 */

const args = process.argv.slice(2);
if (args.length < 3) {
  console.log('Usage: node scripts/xauusd_risk_cli.mjs <balanceUSD> <riskPercent> <stopLossUSD> [contractOz=100] [leverage=100] [goldPrice=2650]');
  console.log('Example: node scripts/xauusd_risk_cli.mjs 10000 1.0 6.50');
  process.exit(1);
}

const balance = parseFloat(args[0]);
const riskPct = parseFloat(args[1]);
const slDollars = parseFloat(args[2]);
const contractOz = args[3] ? parseFloat(args[3]) : 100;
const leverage = args[4] ? parseFloat(args[4]) : 100;
const goldPrice = args[5] ? parseFloat(args[5]) : 2650;

if (![balance, riskPct, slDollars, contractOz, leverage, goldPrice].every((n) => Number.isFinite(n) && n > 0)) {
  console.error('All parameters must be positive numbers.');
  process.exit(1);
}

const riskUsd = balance * (riskPct / 100);
const slPips = slDollars * 10; // 1 Gold pip = $0.10 price move
const pipValueStdLot = contractOz * 0.10; // $10.00 per pip on a 100 oz lot
const lossPerStdLot = slDollars * contractOz;
const rawLots = riskUsd / lossPerStdLot;
const lots = Math.max(0.01, Math.floor(rawLots * 100) / 100);
const actualRiskUsd = lots * lossPerStdLot;
const actualRiskPct = (actualRiskUsd / balance) * 100;
const marginRequired = (lots * contractOz * goldPrice) / leverage;
const ftmoDailyCap = balance * 0.05;
const maxConsecLossesBeforeDailyLimit = Math.floor(ftmoDailyCap / actualRiskUsd);

console.log('\nLunqFX XAUUSD (Gold) Position Size & Pip Value Report');
console.log('================================================================');
console.log(`Account Balance:       $${balance.toFixed(2)} | Risk Target: ${riskPct.toFixed(2)}% ($${riskUsd.toFixed(2)})`);
console.log(`Contract Spec:         ${contractOz} oz / lot | 1 Pip ($0.10) = $${pipValueStdLot.toFixed(2)} / std lot`);
console.log(`Stop Loss Distance:    $${slDollars.toFixed(2)} (${slPips.toFixed(1)} pips)`);
console.log('----------------------------------------------------------------');
console.log(`Recommended Size:      ${lots.toFixed(2)} lots (${(lots * contractOz).toFixed(1)} oz)`);
console.log(`Actual Risk:           $${actualRiskUsd.toFixed(2)} (${actualRiskPct.toFixed(2)}% of balance)`);
console.log(`Pip Value (Your Lot):  $${(lots * pipValueStdLot).toFixed(2)} per $0.10 move`);
console.log(`Required Margin:       $${marginRequired.toFixed(2)} (at 1:${leverage} leverage, XAUUSD $${goldPrice.toFixed(0)})`);
console.log(`1R / 2R / 3R Profit:   +$${actualRiskUsd.toFixed(2)} / +$${(actualRiskUsd * 2).toFixed(2)} / +$${(actualRiskUsd * 3).toFixed(2)}`);
console.log(`Prop 5% Daily Buffer:  ${maxConsecLossesBeforeDailyLimit} consecutive full stops ($${ftmoDailyCap.toFixed(0)} daily cap)`);
console.log('================================================================');
console.log('Interactive Web Calculator: https://lunqfx.github.io/xauusd-gold-trading-toolkit-mt4-mt5/\n');
