# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Stock Price Checker with Agentic AI - A FastAPI application that uses Claude AI to intelligently extract stock ticker symbols from natural language company names, then fetches real-time stock prices via Yahoo Finance.

**Key Architecture**: Two-step agentic workflow
1. LLM Agent (`services/llm_agent_service.py`) - Claude extracts ticker symbol and company info from natural language
2. Stock Service (`services/stock_service.py`) - Fetches real-time price data from Yahoo Finance

## Environment Configuration

This app is designed to work in **both personal and corporate environments**:

**Personal Use** (standard Anthropic API):
```bash
export ANTHROPIC_API_KEY=sk-ant-...
```

**Corporate Use** (custom endpoint):
```bash
export ANTHROPIC_AUTH_TOKEN=your_corporate_token
export ANTHROPIC_BASE_URL=https://your-corporate-endpoint.com
export ANTHROPIC_MODEL=claude-sonnet-4-5  # optional
```

The LLM agent service automatically detects the environment and uses the appropriate configuration (see `services/llm_agent_service.py:21-37`).

## Running the Application

### Quick Start (Automated Script - Recommended)
```bash
# One command to do everything: cleanup, build, run, and devpod serve
./app_init.sh
```

This script automatically:
1. Stops and removes existing containers
2. Kills processes using port 8000 and devpod ports (11001-11005)
3. Builds the Docker image
4. Runs the container with corporate/personal credentials (auto-detected)
5. Starts devpod serve for public URL access
6. Displays all URLs and useful commands

The script is environment-aware and will use `ANTHROPIC_AUTH_TOKEN` (corporate) or `ANTHROPIC_API_KEY` (personal) automatically.

### Local Development (Python)
```bash
# Setup
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Configure environment
cp .env.example .env
# Edit .env with your API key

# Run
python app.py
# Or: uvicorn app:app --host 0.0.0.0 --port 8000 --reload
```

### Docker
```bash
# Build
docker build -t stock-app .

# Run with environment variables
docker run -d -p 8000:8000 \
  -e ANTHROPIC_API_KEY=your_key_here \
  --name stock-app stock-app

# View logs
docker logs -f stock-app

# Stop and remove
docker stop stock-app && docker rm stock-app
```

### Access URLs
- **Main UI**: http://localhost:8000
- **API Docs (custom)**: http://localhost:8000/api-docs
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## API Endpoints

### `/api/company/{company_name}` - Agentic AI Workflow (Primary)
The main endpoint that demonstrates the agentic workflow:
1. Accepts natural language company names (e.g., "Apple", "Tesla")
2. Claude AI extracts ticker symbol + company info (founding year, valuation)
3. Fetches current stock price
4. Returns combined response

**Response**:
```json
{
  "ticker": "AAPL",
  "company_info": "Founded in 1976, current valuation: $3.4 trillion",
  "price": 264.18
}
```

### `/api/price/{ticker}` - Direct Ticker Lookup
Direct stock price lookup without AI (for when ticker is already known).

## Project Structure

```
stock-agent-ai/
├── app.py                      # FastAPI app initialization, middleware setup
├── routes/
│   └── stock_routes.py        # API endpoints: /api/company, /api/price
├── services/
│   ├── llm_agent_service.py   # Claude AI agent for ticker extraction
│   └── stock_service.py       # yfinance integration for stock prices
├── templates/
│   ├── index.html             # Main UI (uses /api/company endpoint)
│   └── api_docs.html          # Custom API documentation page
└── tests/
    └── test_llm_connectivity.py  # Manual LLM connectivity tester
```

## Key Architectural Decisions

### CORS and Proxy Support
The app is configured to work behind reverse proxies (devpod serve, nginx, corporate proxies):

- **CORS middleware**: Allows cross-origin requests (`app.py:15-22`)
- **Relative API paths**: Frontend uses `api/company/` instead of `/api/company/` to work with proxy prefixes
- **Environment-aware client**: Detects proxy headers and adapts URLs accordingly

### Agentic AI Design Pattern
The LLM agent (`extract_company_info`) uses structured prompting:
1. Requests JSON output with specific schema
2. Strips markdown code blocks from response
3. Validates required fields (ticker, company_info)
4. Handles cases where company is not publicly traded
5. Returns structured error messages

**Important**: The agent is designed to be forgiving - if it can't get a price but has company info, it still returns useful data (see `stock_routes.py:37-44`).

### Error Handling Strategy
- LLM errors return HTTP 404 with descriptive error messages
- Stock price failures still return company info if available
- All errors are user-friendly (not technical stack traces)

## Testing

### Manual LLM Connectivity Test
```bash
# Ensure ANTHROPIC_API_KEY is set
python tests/test_llm_connectivity.py
```

This tests basic LLM connectivity with sample queries. **Note**: This is a simple manual test, not a pytest suite.

### Manual API Testing
```bash
# Test agentic workflow
curl http://localhost:8000/api/company/Apple
curl http://localhost:8000/api/company/Tesla

# Test direct ticker lookup
curl http://localhost:8000/api/price/AAPL
curl http://localhost:8000/api/price/GOOGL
```

## Common Issues

### "API key not found" error
- Ensure `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` is set
- For Docker: pass via `-e` flag or env file
- Check the key starts with `sk-ant-` (personal) or matches your corporate format

### "Could not retrieve price" error
- Company may not be publicly traded (LLM will extract ticker but price fetch fails)
- Ticker may be delisted or invalid
- yfinance API may be temporarily unavailable

### Port 8000 already in use
```bash
# Find and stop the conflicting container
docker ps --filter "publish=8000"
docker stop <container_name>
```

## Development Notes

### Frontend-Backend Integration
The frontend (`templates/index.html`) uses the Fetch API to call the agentic endpoint:
```javascript
const res = await fetch(`api/company/${encodeURIComponent(companyName)}`);
```

Note the relative path (`api/` not `/api/`) - this is intentional for proxy compatibility.

### Model Selection
Currently hardcoded to `claude-sonnet-4-5` in `llm_agent_service.py:54`. This provides the best balance of speed and accuracy for structured extraction tasks. Can be made configurable via environment variable if needed.

### LLM Response Parsing
The agent handles multiple response formats:
- Clean JSON
- JSON wrapped in markdown code blocks (```json...```)
- Malformed responses (returns error)

See `llm_agent_service.py:64-100` for parsing logic.

## Dependencies

- **fastapi** - Web framework
- **uvicorn[standard]** - ASGI server with performance extras
- **yfinance** - Yahoo Finance API wrapper for stock data
- **anthropic** - Official Anthropic SDK for Claude AI

No database, no caching layer (future enhancement opportunity).
