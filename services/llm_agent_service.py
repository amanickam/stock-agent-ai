import os
import json
from anthropic import Anthropic


def extract_company_info(company_name: str) -> dict:
    """
    Use Claude LLM to extract ticker symbol and company information.

    Args:
        company_name: The name of the company

    Returns:
        dict: {
            "ticker": "AAPL",
            "company_info": "Founded in 1976, current valuation: $3.5T",
            "error": None (or error message if failed)
        }
    """
    try:
        # Initialize Anthropic client - works in both corporate and personal environments
        # Corporate env: uses ANTHROPIC_AUTH_TOKEN + ANTHROPIC_BASE_URL
        # Personal env: uses ANTHROPIC_API_KEY with default endpoint
        api_key = os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN")
        base_url = os.environ.get("ANTHROPIC_BASE_URL")

        if not api_key:
            return {
                "error": "API key not found. Set ANTHROPIC_API_KEY (personal) or ANTHROPIC_AUTH_TOKEN (corporate) environment variable."
            }

        # Create client with custom base URL if provided (corporate env)
        # Otherwise uses default Anthropic endpoint (personal env)
        if base_url:
            client = Anthropic(api_key=api_key, base_url=base_url)
        else:
            client = Anthropic(api_key=api_key)

        # Create the prompt for Claude
        prompt = f"""Given the company name "{company_name}", please provide:
1. The stock ticker symbol (just the symbol, nothing else)
2. A one-liner about the company including when it was founded and its current market valuation

Return your response in the following JSON format only, with no additional text:
{{
    "ticker": "SYMBOL",
    "company_info": "Founded in YEAR, current valuation: $XXX"
}}

If the company is not publicly traded or you cannot find the information, set ticker to null and provide what information you have."""

        # Send request to Claude
        message = client.messages.create(
            model="claude-sonnet-4-5",
            max_tokens=500,
            messages=[
                {"role": "user", "content": prompt}
            ]
        )

        # Extract and parse the response
        response_text = message.content[0].text.strip()

        # Remove markdown code blocks if present
        if response_text.startswith("```json"):
            response_text = response_text[7:]  # Remove ```json
        if response_text.startswith("```"):
            response_text = response_text[3:]  # Remove ```
        if response_text.endswith("```"):
            response_text = response_text[:-3]  # Remove trailing ```
        response_text = response_text.strip()

        # Try to parse as JSON
        try:
            result = json.loads(response_text)

            # Validate the response has required fields
            if "ticker" not in result:
                return {"error": "Invalid response from LLM: missing ticker field"}

            if "company_info" not in result:
                return {"error": "Invalid response from LLM: missing company_info field"}

            # Check if ticker is null or empty
            if not result["ticker"]:
                return {
                    "error": f"Could not find ticker for '{company_name}'. Company may not be publicly traded.",
                    "company_info": result.get("company_info", "")
                }

            return {
                "ticker": result["ticker"].upper(),
                "company_info": result["company_info"],
                "error": None
            }

        except json.JSONDecodeError:
            # If JSON parsing fails, try to extract information manually
            return {
                "error": f"Failed to parse LLM response for '{company_name}'. Response: {response_text[:100]}"
            }

    except Exception as e:
        return {
            "error": f"LLM agent error: {str(e)}"
        }
