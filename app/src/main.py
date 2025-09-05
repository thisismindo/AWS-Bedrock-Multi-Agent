import json
import boto3

def lambda_handler(event, context):
    client = boto3.client('bedrock-agent-runtime')

    try:
        body = event.get('body', '{}')
        if isinstance(body, str):
            body = json.loads(body)

        agent_id = body.get('agent_id')
        alias_id = body.get('alias_id')

        if not agent_id or not alias_id:
            return {
                'statusCode': 400,
                'body': json.dumps({
                    'error': 'Missing required parameters: agent_id and alias_id must be provided'
                })
            }

        session_id = body.get('session_id', 'default')
        prompt = body.get('prompt', 'Hello')

        response = client.invoke_agent(
            agentId=agent_id,
            agentAliasId=alias_id,
            sessionId=session_id,
            inputText=prompt,
            enableTrace=True
        )

        result = ''
        for event in response.get('completion', []):
            chunk = event.get('chunk')
            if chunk:
                result += chunk['bytes'].decode('utf-8')

        return {
            'statusCode': 200,
            'body': result
        }
    except json.JSONDecodeError:
        return {
            'statusCode': 400,
            'body': json.dumps({
                'error': 'Invalid JSON payload'
            })
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': f'Failed to invoke agent: {str(e)}'
            })
        }
