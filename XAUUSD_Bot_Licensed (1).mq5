
//+------------------------------------------------------------------+
//|                                      XAUUSD_Bot_Licensed.mq5     |
//|     Auto-Trading Bot with Mentor ID + License Web Validation     |
//+------------------------------------------------------------------+
#property strict

input string MentorID = "MENTOR-XAU-01";
input string LicenseKey = "";
input string WebValidationURL = "https://yourdomain.infinityfreeapp.com/validate.php";

input double LotSize = 0.1;
input double SL_Points = 300;
input double TP_Points = 600;
input int MaxTradesPerDay = 2;
input bool UseTimeFilter = true;
input int StartHour = 9;
input int EndHour = 16;

int tradesToday = 0;
datetime lastTradeDay;

int OnInit() {
    if (!CheckLicense()) {
        Alert("Invalid license key or mentor ID. Trading disabled.");
        return(INIT_FAILED);
    }
    return(INIT_SUCCEEDED);
}

bool CheckLicense() {
    string url = WebValidationURL + "?mentor=" + MentorID + "&key=" + LicenseKey;
    char result[];
    int timeout = 5000;
    ResetLastError();
    int res = WebRequest("GET", url, "", NULL, 0, result, timeout);
    if (res < 0) {
        Print("WebRequest failed: ", GetLastError());
        return false;
    }
    string s = CharArrayToString(result);
    return (StringFind(s, ""valid":true") >= 0);
}

void OnTick() {
    if (TimeDay(TimeCurrent()) != TimeDay(lastTradeDay)) {
        tradesToday = 0;
        lastTradeDay = TimeCurrent();
    }

    if (tradesToday >= MaxTradesPerDay) return;
    if (UseTimeFilter && (TimeHour(TimeCurrent()) < StartHour || TimeHour(TimeCurrent()) > EndHour)) return;
    if (PositionsTotal() > 0) return;

    double fastMA = iMA(Symbol(), PERIOD_M5, 10, 0, MODE_SMA, PRICE_CLOSE, 0);
    double slowMA = iMA(Symbol(), PERIOD_M15, 50, 0, MODE_SMA, PRICE_CLOSE, 0);

    if (fastMA > slowMA) OpenTrade(ORDER_TYPE_BUY);
    else if (fastMA < slowMA) OpenTrade(ORDER_TYPE_SELL);
}

void OpenTrade(int type) {
    double price = (type == ORDER_TYPE_BUY) ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double point = _Point;
    double sl = (type == ORDER_TYPE_BUY) ? price - SL_Points * point : price + SL_Points * point;
    double tp = (type == ORDER_TYPE_BUY) ? price + TP_Points * point : price - TP_Points * point;

    MqlTradeRequest request = {};
    MqlTradeResult result = {};
    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = LotSize;
    request.type = type;
    request.price = price;
    request.sl = NormalizeDouble(sl, _Digits);
    request.tp = NormalizeDouble(tp, _Digits);
    request.deviation = 10;
    request.magic = 123456;
    request.comment = "MentorID: " + MentorID;
    request.type_filling = ORDER_FILLING_IOC;

    if (OrderSend(request, result)) {
        Print("Trade placed: ", (type == ORDER_TYPE_BUY ? "BUY" : "SELL"));
        tradesToday++;
    } else {
        Print("Trade failed: ", result.retcode);
    }
}
