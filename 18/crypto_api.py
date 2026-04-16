from flask import Flask, jsonify
import requests
from datetime import datetime

app = Flask(__name__)

@app.route('/crypto', methods=['GET'])
def get_crypto_prices():
    try:
        api_url = "https://api.coindesk.com/v1/bpi/currentprice.json"
        response = requests.get(api_url, timeout=10)
        
        if response.status_code != 200:
            return jsonify({
                'error': f'Failed to fetch data from CoinDesk API. Status code: {response.status_code}',
                'timestamp': datetime.now().isoformat()
            }), 500
        
        data = response.json()
        bpi = data.get('bpi', {})
        
        prices = {}
        for currency in ['USD', 'EUR', 'GBP']:
            if currency in bpi:
                price_info = bpi[currency]
                prices[currency] = {
                    'code': price_info.get('code'),
                    'symbol': price_info.get('symbol'),
                    'rate': price_info.get('rate'),
                    'description': price_info.get('description'),
                    'rate_float': price_info.get('rate_float')
                }
        
        result = {
            'disclaimer': data.get('disclaimer'),
            'time': data.get('time'),
            'chart_name': data.get('chart_name'),
            'prices': prices,
            'timestamp': datetime.now().isoformat()
        }
        
        return jsonify(result)
        
    except requests.exceptions.RequestException as e:
        return jsonify({
            'error': f'Network error: {str(e)}',
            'timestamp': datetime.now().isoformat()
        }), 500
    
    except Exception as e:
        return jsonify({
            'error': f'Internal server error: {str(e)}',
            'timestamp': datetime.now().isoformat()
        }), 500

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({
        'status': 'healthy',
        'service': 'Crypto API',
        'timestamp': datetime.now().isoformat()
    })

@app.route('/', methods=['GET'])
def index():
    return jsonify({
        'service': 'Cryptocurrency API',
        'version': '1.0.0',
        'endpoints': {
            '/crypto': 'GET - Fetch Bitcoin prices in USD, EUR, GBP',
            '/health': 'GET - Health check',
            '/': 'GET - API information'
        },
        'timestamp': datetime.now().isoformat()
    })

if __name__ == '__main__':
    print("Starting Cryptocurrency API Server...")
    print("Available endpoints:")
    print("  GET /crypto - Bitcoin prices in USD, EUR, GBP")
    print("  GET /health - Health check")
    print("  GET / - API information")
    print("\nServer running on http://localhost:5000")
    
    app.run(debug=True, host='0.0.0.0', port=5000)
