import os
from anthropic import Anthropic


def get_ticker_from_llm(company_name):
    """
    Test LLM connectivity by asking for a stock ticker symbol.

    Args:
        company_name (str): The company name to get the ticker for

    Returns:
        str: The ticker symbol or error message
    """
    try:
        # Initialize Anthropic client
        client = Anthropic(api_key=os.environ.get("ANTHROPIC_API_KEY"))

        # Create the prompt
        prompt = f"What is the ticker symbol of {company_name}? Please respond with ONLY the ticker symbol, nothing else."

        # Send request to Claude
        message = client.messages.create(
            model="claude-sonnet-4-5",
            max_tokens=100,
            messages=[
                {"role": "user", "content": prompt}
            ]
        )

        # Extract the ticker from response
        ticker = message.content[0].text.strip()

        return ticker

    except Exception as e:
        return f"Error: {str(e)}"


def test_connectivity():
    """Test the LLM connectivity with a sample query."""
    print("Testing LLM connectivity...")
    print("-" * 50)

    # Test with Apple
    company = "apple"
    print(f"\nQuery: What is the ticker of {company}?")
    ticker = get_ticker_from_llm(company)
    print(f"Response: {ticker}")

    # Test with Microsoft
    company = "Microsoft"
    print(f"\nQuery: What is the ticker of {company}?")
    ticker = get_ticker_from_llm(company)
    print(f"Response: {ticker}")

    # Test with Tesla
    company = "Tesla"
    print(f"\nQuery: What is the ticker of {company}?")
    ticker = get_ticker_from_llm(company)
    print(f"Response: {ticker}")

    print("\n" + "-" * 50)
    print("LLM connectivity test complete!")


if __name__ == "__main__":
    test_connectivity()
