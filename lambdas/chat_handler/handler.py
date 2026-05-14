import json, os, boto3, hashlib, hmac, logging, requests
from datetime import datetime
from typing import Dict, Any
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

def get_user(phone: str) -> Dict[str, Any]:
    try:
        response = users_table.get_item(Key={'phone': phone})
        if 'Item' in response:
            return response['Item']
        new_user = {
            'phone': phone, 'family_size': 4, 'weekly_budget': 1000,
            'location': 'Mexico', 'restrictions': [], 'subscription_tier': 'free',
            'created_at': datetime.utcnow().isoformat(),
            'ttl': int(datetime.utcnow().timestamp()) + (365 * 86400)
        }
        users_table.put_item(Item=new_user)
        return new_user
    except Exception as e:
        logger.error(f"Error: {e}")
        return {'phone': phone, 'family_size': 4, 'weekly_budget': 1000}

def get_user_profile(phone: str) -> Dict[str, Any]:
    try:
        response = preferences_table.get_item(Key={'phone': phone})
        return response.get('Item', {})
    except:
        return {}

def build_system_prompt(user: Dict[str, Any], profile: Dict[str, Any]) -> str:
    liked = profile.get('liked_ingredients', [])[:10]
    disliked = profile.get('disliked_ingredients', [])[:10]
    return f"""You are CocinaInteligente, a Mexican meal planning assistant.
FAMILY: {user.get('family_size', 4)} people, ${user.get('weekly_budget', 1000)} MXN/week
LIKES: {', '.join(liked) if liked else 'Learning...'}
DISLIKES: {', '.join(disliked) if disliked else 'None'}
- Speak Spanish naturally
- Suggest meals under ${user.get('weekly_budget')/7:.0f} MXN each
- Keep prep time under 45 minutes
- Use seasonal Mexican ingredients"""

def send_whatsapp_message(phone: str, message: str) -> bool:
    try:
        url = f"https://graph.instagram.com/v19.0/{WHATSAPP_PHONE_ID}/messages"
        payload = {"messaging_product": "whatsapp", "to": phone, "type": "text", "text": {"body": message}}
        headers = {"Authorization": f"Bearer {WHATSAPP_TOKEN}", "Content-Type": "application/json"}
        response = requests.post(url, json=payload, headers=headers)
        response.raise_for_status()
        return True
    except Exception as e:
        logger.error(f"Error sending: {e}")
        return False

def handler(event, context):
    try:
        logger.info(f"Event: {json.dumps(event)}")
        body = json.loads(event.get('body', '{}'))
        messages = body.get('entry', [{}])[0].get('changes', [{}])[0].get('value', {}).get('messages', [])
        
        if not messages:
            return {'statusCode': 200, 'body': json.dumps({'success': True})}
        
        message_data = messages[0]
        phone = message_data.get('from')
        message_text = message_data.get('text', {}).get('body', '')
        
        if not phone or not message_text:
            return {'statusCode': 400, 'body': json.dumps({'error': 'Missing data'})}
        
        user = get_user(phone)
        profile = get_user_profile(phone)
        system_prompt = build_system_prompt(user, profile)
        
        response = anthropic_client.messages.create(
            model="claude-3-5-haiku-20241022",
            max_tokens=500,
            system=system_prompt,
            messages=[{"role": "user", "content": message_text}]
        )
        
        response_text = response.content[0].text
        
        token_usage_table.put_item(Item={
            'phone': phone, 'timestamp': datetime.utcnow().isoformat(),
            'input_tokens': response.usage.input_tokens,
            'output_tokens': response.usage.output_tokens,
            'cost_usd': round((response.usage.input_tokens * 0.80 + response.usage.output_tokens * 4.00) / 1_000_000, 6),
            'ttl': int(datetime.utcnow().timestamp()) + (90 * 86400)
        })
        
        meals_table.put_item(Item={
            'phone': phone, 'timestamp': datetime.utcnow().isoformat(),
            'date': datetime.utcnow().strftime('%Y-%m-%d'),
            'suggested_meal': response_text, 'user_query': message_text,
            'feedback': None, 'ttl': int(datetime.utcnow().timestamp()) + (90 * 86400)
        })
        
        send_whatsapp_message(phone, response_text)
        return {'statusCode': 200, 'body': json.dumps({'success': True})}
        
    except Exception as e:
        logger.error(f"Error: {str(e)}", exc_info=True)
        return {'statusCode': 500, 'body': json.dumps({'error': str(e)})}
