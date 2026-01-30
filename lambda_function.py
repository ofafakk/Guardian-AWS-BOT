import boto3
import json
import os
import urllib3
from datetime import datetime

# Configurações via Variáveis de Ambiente
TELEGRAM_TOKEN = os.environ.get('TELEGRAM_TOKEN')
TELEGRAM_CHAT_ID = os.environ.get('TELEGRAM_CHAT_ID')
LIMIT_AMOUNT = float(os.environ.get('LIMIT_AMOUNT', 5.0))

def get_aws_cost():
    """Consulta o AWS Cost Explorer (boto3 já vem na Lambda)"""
    client = boto3.client('ce', region_name='us-east-1')
    
    today = datetime.today().date()
    first_day = today.replace(day=1)
    
    start_date = str(first_day)
    end_date = str(today)

    if start_date == end_date:
        return 0.0

    try:
        response = client.get_cost_and_usage(
            TimePeriod={'Start': start_date, 'End': end_date},
            Granularity='MONTHLY',
            Metrics=['UnblendedCost']
        )
        amount = response['ResultsByTime'][0]['Total']['UnblendedCost']['Amount']
        return float(amount)
    except Exception as e:
        print(f"Erro AWS: {e}")
        return 0.0

def send_telegram_message(message):
    """Envia msg usando urllib3 (nativo da AWS)"""
    http = urllib3.PoolManager()
    url = f"https://api.telegram.org/bot{TELEGRAM_TOKEN}/sendMessage"
    
    payload = {
        "chat_id": TELEGRAM_CHAT_ID,
        "text": message,
        "parse_mode": "Markdown"
    }
    
    encoded_data = json.dumps(payload).encode('utf-8')
    resp = http.request(
        'POST',
        url,
        body=encoded_data,
        headers={'Content-Type': 'application/json'}
    )

def lambda_handler(event, context):
    print("Iniciando verificação de custos...")
    current_cost = get_aws_cost()
    
    emoji = "🟢" if current_cost < LIMIT_AMOUNT else "🚨"
    
    msg = (
        f"{emoji} **Resumo de Custos AWS**\n"
        f"📅 Mês: {datetime.now().strftime('%B/%Y')}\n"
        f"💰 Gasto Atual: **US$ {current_cost:.2f}**\n"
        f"🎯 Meta Limite: US$ {LIMIT_AMOUNT:.2f}"
    )

    if current_cost > LIMIT_AMOUNT:
        msg += "\n\n⚠️ **ALERTA: Orçamento estourado!**"

    send_telegram_message(msg)
    
    return {'statusCode': 200, 'body': 'Verificação concluída'}