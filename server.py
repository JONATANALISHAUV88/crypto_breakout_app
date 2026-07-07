import yfinance as yf
import firebase_admin
from firebase_admin import credentials, db
import time
from datetime import datetime
import pandas as pd
import numpy as np

# הגדרת החיבור ל-Firebase
options = {
    'databaseURL': 'https://crypto-breakout-alerts-default-rtdb.firebaseio.com'
}

if not firebase_admin._apps:
    cred = credentials.Certificate("firebase-key.json")
    firebase_admin.initialize_app(cred, options)

print("🔥 Python Quantum Algorithm Server Started!")

# רשימת מניות איכותיות בלבד (כולל AVGO ו-TSM מתוקן) עם שווי שוק במיליארדים
STOCKS_DB = [
    {"symbol": "NVDA", "name": "NVIDIA Corp", "sector": "שבבים", "market_cap_b": 3000},
    {"symbol": "AAPL", "name": "Apple Inc.", "sector": "טכנולוגיה", "market_cap_b": 2900},
    {"symbol": "MSFT", "name": "Microsoft Corp.", "sector": "טכנולוגיה", "market_cap_b": 3100},
    {"symbol": "TSLA", "name": "Tesla Inc.", "sector": "רכבים", "market_cap_b": 600},
    {"symbol": "META", "name": "Meta Platforms", "sector": "טכנולוגיה", "market_cap_b": 1200},
    {"symbol": "AVGO", "name": "Broadcom Inc.", "sector": "שבבים", "market_cap_b": 800},
    {"symbol": "TSM", "name": "Taiwan Semi", "sector": "שבבים", "market_cap_b": 850},
    {"symbol": "AMD", "name": "Advanced Micro Devices", "sector": "שבבים", "market_cap_b": 260},
]

def calculate_vwap(df):
    """פונקציה לחישוב מדד ה-VWAP המדויק"""
    df['Typical_Price'] = (df['High'] + df['Low'] + df['Close']) / 3
    df['VWAP'] = (df['Typical_Price'] * df['Volume']).cumsum() / df['Volume'].cumsum()
    return df

while True:
    now_str = datetime.now().strftime("%H:%M:%S")
    print(f"\n🔄 [{now_str}] מריץ סריקת אלגוריתם מתקדמת (Timeframe: 15m)...")
    
    tickers_list = [s["symbol"] for s in STOCKS_DB]
    tickers_str = " ".join(tickers_list)
    
    try:
        # הורדת היסטוריה של 5 ימים בנרות של 15 דקות לזיהוי מהלכים רציניים
        data = yf.download(tickers_str, period="5d", interval="15m", group_by='ticker', progress=False)
        
        for stock_info in STOCKS_DB:
            ticker = stock_info["symbol"]
            df = data[ticker] if ticker in data else pd.DataFrame()
            
            # וידוא שיש מספיק נרות לחישובים
            if df.empty or len(df) < 20: 
                continue
            
            df = df.dropna()
            df = calculate_vwap(df)
            
            latest_candle = df.iloc[-1]
            prev_candles = df.iloc[-21:-1] # 20 הנרות האחרונים
            
            current_price = float(latest_candle['Close'])
            current_volume = float(latest_candle['Volume'])
            vwap_val = float(latest_candle['VWAP'])
            
            # מציאת רמת התנגדות (השיא של הנרות האחרונים) וממוצע ווליום
            resistance = float(prev_candles['High'].max())
            avg_volume = float(prev_candles['Volume'].mean())
            
            # --- הלוגיקה של האלגוריתם (Confluence) ---
            is_breakout = current_price > resistance
            is_above_vwap = current_price > vwap_val
            is_high_volume = current_volume > (avg_volume * 1.5)
            
            # סימולציה של פריצה חזקה לצורך תצוגה: מניה שעלתה מעל 1.5%
            open_price = float(df.iloc[0]['Open'])
            daily_change = ((current_price - open_price) / open_price) * 100
            
            if is_breakout and is_above_vwap and is_high_volume:
                
                # מנגנון ניהול סיכונים וחישוב רווחים
                stop_loss = vwap_val if vwap_val < current_price else (current_price * 0.98)
                risk_per_share = current_price - stop_loss
                take_profit_1 = current_price + (risk_per_share * 2) # יחס 1:2
                take_profit_2 = current_price + (risk_per_share * 3) # יחס 1:3
                
                alert_data = {
                    "symbol": ticker,
                    "name": stock_info["name"],
                    "price": f"${current_price:.2f}",
                    "change": f"+{daily_change:.2f}%",
                    "market_cap": f"{stock_info['market_cap_b']}B",
                    "setup": {
                        "entry": f"${current_price:.2f}",
                        "stop_loss": f"${stop_loss:.2f}",
                        "tp1": f"${take_profit_1:.2f}",
                        "tp2": f"${take_profit_2:.2f}"
                    },
                    "time": now_str,
                    "vol": f"{int(current_volume // 1000)}K"
                }
                
                # דחיפה לענן בתיקייה ייעודית למסגרת הזמן
                db.reference(f'alerts/timeframes/15m/{ticker}').set(alert_data)
                print(f"🚀 פריצה חמה: {ticker} | כניסה: ${current_price:.2f} | יעד רווח עליון: ${take_profit_2:.2f}")

    except Exception as e:
        print(f"⚠️ שגיאת סריקה זמנית: {e}")
        
    print(f"📊 סנכרון הושלם. ממתין 30 שניות למחזור הבא...")
    time.sleep(30)