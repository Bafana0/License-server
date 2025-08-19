//+------------------------------------------------------------------+ //| Expert Advisor for XAUUSD - Scalping & Intraday Strategy        | //| Auto trades and sends alerts (Demo use)                         | //+------------------------------------------------------------------+ #property copyright "OpenAI" #property version   "1.00" #property strict

input double LotSize         = 0.1; input double RiskPercent     = 1.0; input int    MaxTradesPerDay = 3; input int    StopLossPoints  = 300; input int    TakeProfitPoints= 600; input string TradeStartTime  = "13:00"; input string TradeEndTime    = "15:00"; input bool   EnableScalping  = true; input bool   EnableIntraday  = true;

int tradesToday = 0; datetime lastTradeDay = 0;

//+------------------------------------------------------------------+ //| Expert initialization function                                   | //+------------------------------------------------------------------+ int OnInit() { Print("XAUUSD EA Initialized."); return(INIT_SUCCEEDED); }

//+------------------------------------------------------------------+ //| Main function                                                    | //+------------------------------------------------------------------+ void OnTick() { datetime now = TimeCurrent(); string currentTime = TimeToString(now, TIME_MINUTES); if(currentTime < TradeStartTime || currentTime > TradeEndTime) return;

// Reset daily trade counter if(TimeDay(now) != TimeDay(lastTradeDay)) { tradesToday = 0; lastTradeDay = now; }

if(tradesToday >= MaxTradesPerDay) return;

// Scalping logic (1M/5M) if(EnableScalping && (Period() == PERIOD_M1 || Period() == PERIOD_M5)) { if(CheckLiquidityGrab() && CheckBreakOfStructure()) { ExecuteTrade(); } }

// Intraday logic (15M/1H) if(EnableIntraday && (Period() == PERIOD_M15 || Period() == PERIOD_H1)) { if(CheckLiquidityGrab() && CheckBreakOfStructure()) { ExecuteTrade(); } } }

//+------------------------------------------------------------------+ //| Simulate liquidity grab detection                                | //+------------------------------------------------------------------+ bool CheckLiquidityGrab() { // Simulated basic logic double highPrev = iHigh(Symbol(), Period(), 1); double highCurr = iHigh(Symbol(), Period(), 0); return (highCurr > highPrev && Close[0] < Open[0]); }

//+------------------------------------------------------------------+ //| Simulate break of structure detection                            | //+------------------------------------------------------------------+ bool CheckBreakOfStructure() { return (Close[0] < iLow(Symbol(), Period(), 1)); }

//+------------------------------------------------------------------+ //| Execute trade logic                                              | //+------------------------------------------------------------------+ void ExecuteTrade() { double sl = Bid + StopLossPoints * _Point; double tp = Bid - TakeProfitPoints * _Point; if(OrderSend(Symbol(), OP_SELL, LotSize, Bid, 3, sl, tp, "Sell on BOS", 0, clrRed) > 0) { tradesToday++; Alert("Trade Placed: Sell XAUUSD

