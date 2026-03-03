# Stock Price Checker App - Agentic AI Edition

An AI-powered stock price checker that uses Claude to extract stock information from company names.

## Features
- 🤖 **Agentic AI workflow** - Uses Claude Sonnet to intelligently extract ticker symbols from company names
- 📊 **Real-time stock prices** - Fetches live stock data via yfinance
- 💡 **Company insights** - Displays founding year and market valuation
- ⚡ **FastAPI backend** - High-performance async API with automatic documentation
- 🎨 **Modern UI** - Dark-themed responsive interface built with Tailwind CSS
- 🐳 **Docker ready** - Containerized for easy deployment
- 🌍 **Environment-aware** - Works with both standard Anthropic API and corporate environments

## Quick Start

### Prerequisites
Get your Anthropic API key from [https://console.anthropic.com/](https://console.anthropic.com/)

### One-Command Initialization (Fastest)
```bash
# Complete setup: cleanup, build, run, and devpod serve - all in one command!
./app_init.sh
```

This automated script will:
- Stop and remove any existing containers
- Kill processes on conflicting ports
- Build the Docker image
- Run the container with environment credentials
- Start devpod serve for public URL sharing
- Display all access URLs and helpful commands

### Using Docker (Recommended)
```bash
# Build the image
docker build -t stock-app .

# Run with your API key
docker run -d -p 8000:8000 \
  -e ANTHROPIC_API_KEY=your_api_key_here \
  --name stock-app stock-app
```

### Using Python Virtual Environment
```bash
# Create and activate virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Set your API key
export ANTHROPIC_API_KEY=your_api_key_here

# Run the app
python app.py
```

### Using .env File (Optional)
```bash
# Copy the example and edit with your key
cp .env.example .env
# Edit .env with your actual API key

# Then run normally
python app.py
```

## Access

- **Web UI**: http://localhost:8000
- **API Documentation**: http://localhost:8000/api-docs
- **Interactive Swagger Docs**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## API Endpoints

### Get Stock Info by Company Name (Agentic AI)
```bash
GET /api/company/{company_name}
```
Example:
```bash
curl http://localhost:8000/api/company/Apple
```
Response:
```json
{
  "ticker": "AAPL",
  "company_info": "Founded in 1976, current valuation: $3.4 trillion",
  "price": 264.18
}
```

### Get Stock Price by Ticker
```bash
GET /api/price/{ticker}
```
Example:
```bash
curl http://localhost:8000/api/price/AAPL
```
Response:
```json
{
  "ticker": "AAPL",
  "price": 264.18
}
```

## Environment Variables

**Required (choose one):**
- `ANTHROPIC_API_KEY` - Your personal Anthropic API key from https://console.anthropic.com/

**Optional (for corporate environments):**
- `ANTHROPIC_AUTH_TOKEN` - Corporate authentication token (if using custom endpoint)
- `ANTHROPIC_BASE_URL` - Custom API endpoint URL
- `ANTHROPIC_MODEL` - Model to use (default: claude-sonnet-4-5)

## How It Works

1. **User Input** - Enter a company name (e.g., "Tesla", "Microsoft")
2. **AI Agent** - Claude Sonnet analyzes the input and extracts:
   - Stock ticker symbol
   - Company founding year
   - Current market valuation
3. **Stock Lookup** - Fetches real-time price from Yahoo Finance API
4. **Display** - Shows ticker, price, and company insights in a beautiful UI

## Technologies

- **Backend**: FastAPI, Python 3.11
- **AI Agent**: Anthropic Claude Sonnet 4.5
- **Stock Data**: yfinance (Yahoo Finance API)
- **Frontend**: HTML, Tailwind CSS, Vanilla JavaScript
- **Deployment**: Docker, Uvicorn

## Project Structure

```
stock-agent-ai/
├── app.py                      # FastAPI application
├── Dockerfile                  # Docker configuration
├── requirements.txt            # Python dependencies
├── .env.example               # Environment variables template
├── routes/
│   └── stock_routes.py        # API route definitions
├── services/
│   ├── llm_agent_service.py   # AI agent for ticker extraction
│   └── stock_service.py       # Stock price fetching
└── templates/
    ├── index.html             # Main UI
    └── api_docs.html          # API documentation page
```

## Example Usage

Try entering these company names in the UI:
- "Apple" → AAPL
- "Tesla" → TSLA
- "Microsoft" → MSFT
- "Nvidia" → NVDA
- "Amazon" → AMZN

The AI agent intelligently understands company names without requiring you to know the ticker symbols!

## Troubleshooting

**API Key Issues:**
- Make sure your `ANTHROPIC_API_KEY` is set correctly
- Check that you have API credits in your Anthropic account
- Verify the key starts with `sk-ant-`

**Stock Price Issues:**
- Some companies may not be publicly traded
- Market hours affect real-time data availability
- Check the ticker symbol is valid on Yahoo Finance

## License

MIT License - feel free to use this for your own projects!

## Contributing

This is a demonstration project showcasing agentic AI workflows. Feel free to fork and enhance!

## Notes

This project demonstrates how to build an agentic AI system using Claude. The AI agent autonomously:
- Understands natural language input (company names)
- Extracts structured information (ticker symbols)
- Combines multiple data sources (AI + market data)
- Provides intelligent responses to users

Perfect for learning about AI agents, FastAPI, and building intelligent applications!

## Automated Deployment Script

The `app_init.sh` script provides one-command deployment with the following features:

### What it does:
1. **Cleanup** - Stops and removes existing containers
2. **Port Management** - Kills processes using conflicting ports (8000, 11001-11005)
3. **Build** - Creates fresh Docker image
4. **Deploy** - Runs container with auto-detected credentials (corporate or personal)
5. **Share** - Starts devpod serve for public URL access
6. **Summary** - Displays all URLs and useful commands

### Usage:
```bash
# Make it executable (first time only)
chmod +x app_init.sh

# Run it
./app_init.sh
```

### Output includes:
- Local URL: `http://localhost:8000`
- Public devpod URL: `https://devpod-virginia.uberinternal.com/proxy/.../`
- Container status and logs location
- Helpful commands for managing the app

### Environment Detection:
The script automatically detects your environment:
- **Corporate**: Uses `ANTHROPIC_AUTH_TOKEN` + `ANTHROPIC_BASE_URL`
- **Personal**: Uses `ANTHROPIC_API_KEY`


