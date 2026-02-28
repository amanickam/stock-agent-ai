# Stock Price Checker App - v1 (FastAPI Version)

This is the FastAPI implementation of the Stock Price Checker application.

## Version Info
- **Framework**: FastAPI
- **Created**: 2026-02-28
- **Status**: Production-ready

## What's Included
- ✅ FastAPI backend with CORS middleware
- ✅ yfinance API integration for stock prices
- ✅ Modern dark-themed UI with Tailwind CSS
- ✅ Docker configuration
- ✅ Complete design documentation

## Running the App

### Using Docker (Recommended)
```bash
docker build -t stock-app .
docker run -d -p 8000:8000 --name stock-app stock-app
```

### Using Python Virtual Environment
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

## Access
- Local: http://localhost:8000
- API Docs: http://localhost:8000/docs (FastAPI automatic documentation)
- DevPod: Update port accordingly

## Documentation
See `DESIGN_DOC.md` for complete functional requirements and solution design.

## Notes
This version uses FastAPI instead of Flask for improved performance and automatic API documentation.

