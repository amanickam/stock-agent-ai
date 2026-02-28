# Stock Price Checker - Design Document

## Overview
A web application that allows users to check real-time stock prices by entering a ticker symbol. The app uses Flask backend with yfinance API integration and a modern responsive frontend.

---

## Functional Requirements

### Core Features
1. **Stock Price Lookup**
   - Users can enter a stock ticker symbol (e.g., AAPL, GOOGL, TSLA)
   - System fetches and displays current stock price in real-time
   - Shows ticker symbol and price in a clear, formatted display

2. **User Interface**
   - Clean, modern dark-themed UI
   - Single input field for ticker entry
   - Submit button to trigger price lookup
   - Enter key support for quick submission
   - Loading state during API calls
   - Clear error messages for invalid tickers or network issues

3. **Error Handling**
   - Display user-friendly error messages for:
     - Empty ticker input
     - Invalid ticker symbols
     - Network connectivity issues
     - API failures

### Non-Functional Requirements
- **Performance**: Response time < 3 seconds for stock price lookup
- **Availability**: Run as containerized application for easy deployment
- **Scalability**: Designed to work behind reverse proxies and in various environments
- **User Experience**: Responsive design for desktop and mobile devices

---

## Solution Design

### Architecture

```
┌─────────────────────────────────────────────────────────────┐
│              Reverse Proxy / Load Balancer                  │
│                  (Optional - nginx, etc.)                    │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│                    Docker Container                          │
│  ┌───────────────────────────────────────────────────────┐  │
│  │              Flask Application                        │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │         Frontend (index.html)                   │  │  │
│  │  │  - User input form                              │  │  │
│  │  │  - JavaScript fetch API                         │  │  │
│  │  │  - Tailwind CSS styling                         │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  │                        │                               │  │
│  │                        ▼                               │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │         Backend API (Flask Routes)              │  │  │
│  │  │  - /api/price/<ticker> endpoint                 │  │  │
│  │  │  - CORS middleware                              │  │  │
│  │  │  - ProxyFix middleware                          │  │  │
│  │  └──────────────────┬──────────────────────────────┘  │  │
│  │                     │                                  │  │
│  │                     ▼                                  │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │         Service Layer                           │  │  │
│  │  │  - Stock price fetching logic                   │  │  │
│  │  │  - Data validation                              │  │  │
│  │  └──────────────────┬──────────────────────────────┘  │  │
│  └───────────────────┬─┴──────────────────────────────────┘  │
└────────────────────┬─┴─────────────────────────────────────┘
                     │
                     ▼
        ┌────────────────────────────┐
        │   yfinance API             │
        │   (Yahoo Finance)          │
        └────────────────────────────┘
```

### Component Design

#### 1. Frontend Layer (`templates/index.html`)
**Responsibility**: User interface and client-side interactions

**Components**:
- **Input Form**: Ticker symbol entry
- **Submit Button**: Trigger price lookup
- **Result Display**: Show price or error messages
- **Event Handlers**:
  - Button click handler
  - Enter key handler for input field

**Key Technologies**:
- HTML5
- JavaScript (ES6+)
- Tailwind CSS (via CDN)
- Fetch API for HTTP requests

**API Integration**:
```javascript
// Relative path to work with reverse proxies
const res = await fetch(`api/price/${ticker}`);
```

#### 2. Application Layer (`app.py`)
**Responsibility**: Flask application initialization and configuration

**Components**:
- Flask app instance
- Blueprint registration
- Middleware configuration (CORS, ProxyFix)
- Route definitions

**Key Configuration**:
```python
# ProxyFix for reverse proxy support
app.wsgi_app = ProxyFix(
    app.wsgi_app,
    x_for=1,      # Trust X-Forwarded-For
    x_proto=1,    # Trust X-Forwarded-Proto
    x_host=1,     # Trust X-Forwarded-Host
    x_prefix=1    # Trust X-Forwarded-Prefix
)

# CORS for cross-origin requests
CORS(app)
```

#### 3. Route Layer (`routes/stock_routes.py`)
**Responsibility**: HTTP endpoint definitions and request handling

**Endpoints**:
- `GET /api/price/<ticker>` - Fetch stock price for given ticker

**Response Format**:
```json
// Success
{
  "ticker": "AAPL",
  "price": 264.18
}

// Error
{
  "error": "Ticker not found"
}
```

**HTTP Status Codes**:
- 200: Success
- 404: Ticker not found or invalid

#### 4. Service Layer (`services/stock_service.py`)
**Responsibility**: Business logic for stock price retrieval

**Functions**:
- `get_stock_price(ticker)` - Fetches current price from yfinance API

**Error Handling**:
- Invalid ticker symbols
- API failures
- Network issues

---

## API Design

### Endpoint: Get Stock Price

**URL**: `/api/price/<ticker>`

**Method**: GET

**URL Parameters**:
- `ticker` (required): Stock ticker symbol (e.g., AAPL, GOOGL)

**Success Response**:
```json
{
  "ticker": "AAPL",
  "price": 264.18
}
```
**Status Code**: 200 OK

**Error Response**:
```json
{
  "error": "Ticker not found or invalid"
}
```
**Status Code**: 404 Not Found

**Example Request**:
```bash
curl http://localhost:5000/api/price/AAPL
```

---

## Deployment Configuration

### Docker Setup

**Base Image**: `python:3.11-slim`

**Port Exposure**: 5000

**Dependencies** (requirements.txt):
- `fastapi` - Web framework
- `uvicorn[standard]` - ASGI server
- `yfinance` - Stock price data API
- `anthropic` - AI integration for agentic workflow

**Build Process**:
```bash
docker build -t stock-app .
docker run -d -p 8000:8000 \
  -e ANTHROPIC_API_KEY=your_key_here \
  --name stock-app stock-app
```

### Environment Configuration

**API Key Setup**:
```bash
# For personal use
export ANTHROPIC_API_KEY=your_api_key_here

# For corporate environments (optional)
export ANTHROPIC_AUTH_TOKEN=your_token_here
export ANTHROPIC_BASE_URL=https://your-endpoint.com
```

---

## Technologies Used

### Backend
- **FastAPI** - Modern Python web framework
- **yfinance** - Yahoo Finance API wrapper
- **Anthropic Claude** - AI agent for intelligent ticker extraction

### Frontend
- **HTML5** - Markup
- **Tailwind CSS** - Utility-first CSS framework
- **Vanilla JavaScript** - Client-side logic (no frameworks)

### Infrastructure
- **Docker** - Containerization
- **Uvicorn** - ASGI server

---

## Project Structure

```
stock-agent-ai/
├── app.py                      # FastAPI application
├── Dockerfile                  # Docker build configuration
├── requirements.txt            # Python dependencies
├── .env.example               # Environment variables template
├── routes/
│   ├── __init__.py
│   └── stock_routes.py        # API route definitions
├── services/
│   ├── __init__.py
│   ├── llm_agent_service.py   # AI agent for ticker extraction
│   └── stock_service.py       # Stock price fetching logic
├── templates/
│   ├── index.html             # Frontend UI
│   └── api_docs.html          # API documentation page
└── tests/
    └── test_llm_connectivity.py
```

---

## Troubleshooting

### Issue: "Network error. Please try again"

**Symptoms**: Frontend shows network error when submitting ticker

**Root Causes**:
1. Flask not configured for proxy (missing ProxyFix)
2. CORS not enabled
3. Absolute API path instead of relative path
4. Docker container not running or not accessible

**Solutions**:
1. Add ProxyFix middleware to app.py
2. Install and enable flask-cors
3. Change fetch URL from `/api/price/` to `api/price/`
4. Rebuild Docker image and restart container

### Issue: Invalid ticker returns 404

**Expected Behavior**: This is correct - invalid tickers should return 404 with error message

**Frontend Handling**: Error message displayed in red text

### Issue: Slow response time

**Potential Causes**:
1. yfinance API latency
2. Network connectivity
3. First request after container start (cold start)

**Mitigation**: Consider adding caching layer for frequently requested tickers

---

## Future Enhancements

### Potential Features
1. **Historical Data**: Show price charts over time
2. **Multiple Tickers**: Compare multiple stocks side-by-side
3. **Auto-refresh**: Periodic price updates
4. **Favorites**: Save frequently checked tickers
5. **Price Alerts**: Notify when price reaches target
6. **Additional Metrics**: Show market cap, P/E ratio, volume, etc.

### Technical Improvements
1. **Caching**: Redis cache for stock prices
2. **Rate Limiting**: Prevent API abuse
3. **Logging**: Structured logging with request tracking
4. **Monitoring**: Health checks and metrics
5. **Production Server**: Replace Flask dev server with Gunicorn
6. **Database**: Store historical lookups and user preferences

---

## Appendix

### Testing the Application

**Local Testing** (without Docker):
```bash
python app.py
curl http://localhost:5000/api/price/AAPL
```

**Docker Testing**:
```bash
docker logs stock-app-new
curl http://localhost:5000/api/price/AAPL
```

**Browser Testing**:
1. Open http://localhost:8000
2. Enter company name (e.g., Apple, Tesla)
3. Click "Check Price" or press Enter
4. Verify price and company info display correctly

### Key Configuration Files

**requirements.txt**:
```
fastapi
uvicorn[standard]
yfinance
anthropic
```

**.env.example**:
```
ANTHROPIC_API_KEY=your_api_key_here
```

**app.py** (key sections):
```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Stock Price Checker API")
app.add_middleware(CORSMiddleware, allow_origins=["*"])
```

**index.html** (API call):
```javascript
const res = await fetch(`api/company/${encodeURIComponent(companyName)}`);
```

---

**Document Version**: 1.0
**Last Updated**: 2026-02-28
**Author**: Generated by Claude Code
