import json, os, boto3, logging, requests
from datetime import datetime, timedelta
from typing import Dict, Any, List
import anthropic

dynamodb = boto3.resource('dynamodb')
bedrock_runtime = boto3.client('bedrock-runtime', region_name='us-east-1')
logger = logging.getLogger()
logger.setLevel(logging.INFO)

BEDROCK_KB_ID = os.environ['BEDROCK_KB_ID']
ANTHROPIC_API_KEY = os.environ['ANTHROPIC_API_KEY']
WHATSAPP_TOKEN = os.environ['WHATSAPP_TOKEN']
WHATSAPP_PHONE_ID = os.environ['WHATSAPP_PHONE_ID']
USERS_TABLE = os.environ['USERS_TABLE']
MEALS_TABLE = os.environ['MEALS_TABLE']
PREFERENCES_TABLE = os.environ['PREFERENCES_TABLE']
TOKEN_USAGE_TABLE = os.environ['TOKEN_USAGE_TABLE']

users_table = dynamodb.Table(USERS_TABLE)
meals_table = dynamodb.Table(MEALS_TABLE)
preferences_table = dynamodb.Table(PREFERENCES_TABLE)
token_usage_table = dynamodb.Table(TOKEN_USAGE_TABLE)

anthropic_client = anthropic.Anthropic(api_key=ANTHROPIC_API_KEY)

def get_all_active_users() -> List[Dict[str, Any]]:
    try:
        response = users_table.scan()
        return response.get('Items', [])
    except Exception as e:
        logger.error(f"Error: {e}")
        return []

def get_user_profile(phone: str) -> Dict[str, Any]:
    try:
        response = preferences_table.get_item(Key={'phone': phone})
        return response.get('Item', {})
    except:
        return {}

def send_whatsapp_message(phone: str, message: str) -> bool:
    try:
        url = f"https://graph.instagram.com/v19.0/{WHATSAPP_PHONE_ID}/messages"
        payload = {"messaging_product": "whatsapp", "to": phone, "type": "text", "text": {"body": message}}
        headers = {"Authorization": f"Bearer {WHATSAPP_TOKEN}", "Content-Type": "application/json"}
        requests.post(url, json=payload, headers=headers).raise_for_status()
        return True
    except Exception as e:
        logger.error(f"Error: {e}")
        return False

def handler(event, context):
    try:
        action = event.get('action', 'generate_morning_menu')
        
        if action == 'generate_morning_menu':
            users = get_all_active_users()
            logger.info(f"Generating menus for {len(users)} users")
            
            for user in users:
                try:
                    profile = get_user_profile(user['phone'])
                    menu_prompt = f"""Generate today's meal plan for a {user.get('family_size', 4)}-person family in {user.get('location', 'Mexico')} with ${user.get('weekly_budget', 1000)/7:.0f} budget per meal.
Preferences: Loves {', '.join(profile.get('liked_ingredients', [])[:5])}, Avoids {', '.join(profile.get('disliked_ingredients', [])[:5])}
Format: Breakfast | Lunch | Dinner | Snack (with cost for each)"""
                    
                    response = anthropic_client.messages.create(
                        model="claude-3-5-haiku-20241022",
                        max_tokens=800,
                        messages=[{"role": "user", "content": menu_prompt}]
                    )
                    
                    menu_text = response.content[0].text
                    
                    meals_table.put_item(Item={
                        'phone': user['phone'], 'timestamp': datetime.utcnow().isoformat(),
                        'date': datetime.utcnow().strftime('%Y-%m-%d'),
                        'suggested_meal': menu_text, 'feedback': None,
                        'ttl': int(datetime.utcnow().timestamp()) + (90 * 86400)
                    })
                    
                    token_usage_table.put_item(Item={
                        'phone': user['phone'], 'timestamp': datetime.utcnow().isoformat(),
                        'input_tokens': response.usage.input_tokens,
                        'output_tokens': response.usage.output_tokens,
                        'cost_usd': round((response.usage.input_tokens * 0.80 + response.usage.output_tokens * 4.00) / 1_000_000, 6),
                        'ttl': int(datetime.utcnow().timestamp()) + (90 * 86400)
                    })
                    
                    send_whatsapp_message(user['phone'], f"🌅 Buenos días! Aquí tu menú:\n\n{menu_text}")
                except Exception as e:
                    logger.error(f"Error for {user['phone']}: {e}")
            
            return {'statusCode': 200, 'body': json.dumps({'success': True})}
        
        return {'statusCode': 400, 'body': json.dumps({'error': 'Unknown action'})}
        
    except Exception as e:
        logger.error(f"Error: {str(e)}", exc_info=True)
        return {'statusCode': 500, 'body': json.dumps({'error': str(e)})}
