import yfinance as yf


def get_stock_price(ticker):
    """Return the current market price for the given ticker symbol."""
    try:
        stock = yf.Ticker(ticker)
        price = stock.info.get("currentPrice")
        if price is None:
            return {"error": f"Could not retrieve price for '{ticker}'. Invalid or delisted ticker."}
        return {"ticker": ticker.upper(), "price": price}
    except Exception as e:
        return {"error": f"Failed to fetch data for '{ticker}': {str(e)}"}
