from fastapi import FastAPI, Request
from fastapi.responses import FileResponse
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware

from routes.stock_routes import router as stock_router

app = FastAPI(
    title="Stock Price Checker API",
    docs_url="/docs",
    openapi_url="/openapi.json",
    redoc_url="/redoc"
)

# CORS middleware for proxy support
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include stock routes
app.include_router(stock_router)


@app.get("/")
def index():
    return FileResponse("templates/index.html")


@app.get("/api-docs")
def api_docs():
    return FileResponse("templates/api_docs.html")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)

