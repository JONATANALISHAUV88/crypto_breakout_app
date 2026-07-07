import yfinance as yf
import pandas as pd
import time
import requests

# 🔗 קישור ה-Realtime Database שלך מתוך Firebase
FIREBASE_URL = "https://crypto-breakout-alerts-default-rtdb.firebaseio.com/alerts.json"

# רשימת המניות לסריקה
TICKERS = ["NVDA", "AAPL", "AMD", "TSLA", "MSFT", "AMZN"]

def send_to_firebase(ticker, price, volume_ratio):
    # יצירת מבנה הנתונים שנשלח לענן
    alert_data = {
        "ticker": ticker,
        "price": f"{price:.2f}",
        "volume": f"{volume_ratio:.1f}",
        "time": "Just now"
    }
    try:
        # שליחת הנתונים לענן (החלפה/עדכון של הרשימה)
        response = requests.post(FIREBASE_URL, json=alert_data)
        if response.status_code == 200:
            print(f"🚀 Alert for {ticker} successfully sent to Firebase Cloud!")
    except Exception as e:
        print(f"❌ Failed to send alert to cloud: {e}")

def scan_market():
    print("\n🤖 Scanning market for resistance breakouts...")
    
    for ticker in TICKERS:
        try:
            data = yf.download(ticker, period="30d", interval="1h", group_by='ticker', progress=False)
            
            if data.empty or len(data) < 20:
                continue
                
            if isinstance(data.columns, pd.MultiIndex):
                data.columns = data.columns.droplevel(0)
            
            resistance_level = float(data['High'].iloc[:-1].tail(20).max().item() if hasattr(data['High'].iloc[:-1].tail(20).max(), 'item') else data['High'].iloc[:-1].tail(20).max())
            avg_volume = float(data['Volume'].iloc[:-1].tail(20).mean().item() if hasattr(data['Volume'].iloc[:-1].tail(20).mean(), 'item') else data['Volume'].iloc[:-1].tail(20).mean())
            
            current_price = float(data['Close'].iloc[-1].item() if hasattr(data['Close'].iloc[-1], 'item') else data['Close'].iloc[-1])
            current_volume = float(data['Volume'].iloc[-1].item() if hasattr(data['Volume'].iloc[-1], 'item') else data['Volume'].iloc[-1])
            
            # תנאי פריצה חכמה
            if current_price > resistance_level and current_volume > (avg_volume * 1.5):
                volume_ratio = current_volume / avg_volume if avg_volume > 0 else 0
                print(f"🚨 BREAKOUT DETECTED! Ticker: {ticker} | Price: ${current_price:.2f} | Volume: {volume_ratio:.1f}x")
                
                # שליחה מיידית לענן
                send_to_firebase(ticker, current_price, volume_ratio)
                
        except Exception as e:
            print(f"Error scanning {ticker}: {e}")

while True:
    scan_market()
    print("💤 Scan round finished. Waiting 5 minutes for the next round...")
    time.sleep(300)