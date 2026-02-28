from fastapi import APIRouter, HTTPException

from services.stock_service import get_stock_price
from services.llm_agent_service import extract_company_info

router = APIRouter()


@router.get("/api/price/{ticker}")
def price(ticker: str):
    result = get_stock_price(ticker)
    if "error" in result:
        raise HTTPException(status_code=404, detail=result["error"])
    return result


@router.get("/api/company/{company_name}")
def company_lookup(company_name: str):
    """
    Agentic workflow endpoint:
    1. Extract ticker and company info using LLM agent
    2. Get stock price using the ticker
    3. Return combined response
    """
    # Step 1 & 2: Use LLM agent to extract ticker and company info
    agent_result = extract_company_info(company_name)

    if agent_result.get("error"):
        raise HTTPException(status_code=404, detail=agent_result["error"])

    ticker = agent_result["ticker"]
    company_info = agent_result["company_info"]

    # Step 3: Get stock price using the ticker
    price_result = get_stock_price(ticker)

    if "error" in price_result:
        # If we can't get the price, still return the company info
        return {
            "ticker": ticker,
            "company_info": company_info,
            "price": None,
            "error": price_result["error"]
        }

    # Step 4: Combine and return the results
    return {
        "ticker": ticker,
        "company_info": company_info,
        "price": price_result["price"]
    }

