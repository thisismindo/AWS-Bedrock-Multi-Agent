import json
import logging
import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    client = boto3.client('bedrock-agent-runtime')

    try:
        # Sanitize event for logging (remove sensitive headers)
        safe_event = event.copy() if isinstance(event, dict) else {}
        if 'headers' in safe_event:
            safe_headers = {k: v for k, v in safe_event.get('headers', {}).items()
                          if k.lower() not in ['x-api-key', 'authorization']}
            safe_event['headers'] = safe_headers
        if 'multiValueHeaders' in safe_event:
            safe_mv_headers = {k: v for k, v in safe_event.get('multiValueHeaders', {}).items()
                             if k.lower() not in ['x-api-key', 'authorization']}
            safe_event['multiValueHeaders'] = safe_mv_headers
        logger.info(f"Received event: {json.dumps(safe_event)}")

        body = event.get('body', '{}')
        if isinstance(body, str):
            body = json.loads(body)

        agent_id = body.get('agent_id')
        alias_id = body.get('alias_id')

        if not agent_id or not alias_id:
            logger.warning("Missing required parameters: agent_id or alias_id")
            return {
                'statusCode': 400,
                'body': json.dumps({
                    'error': 'Missing required parameters: agent_id and alias_id must be provided'
                })
            }

        session_id = body.get('session_id', 'default')
        prompt = body.get('prompt', 'Hello')

        logger.info(f"Invoking agent: agent_id={agent_id}, alias_id={alias_id}, session_id={session_id}")

        response = client.invoke_agent(
            agentId=agent_id,
            agentAliasId=alias_id,
            sessionId=session_id,
            inputText=prompt,
            enableTrace=True
        )

        result = ''
        for stream_event in response.get('completion', []):
            chunk = stream_event.get('chunk')
            if chunk:
                result += chunk['bytes'].decode('utf-8')

        logger.info(f"Agent response received: {len(result)} characters")

        return {
            'statusCode': 200,
            'body': result
        }
    except json.JSONDecodeError as e:
        logger.error(f"JSON decode error: {str(e)}")
        return {
            'statusCode': 400,
            'body': json.dumps({
                'error': 'Invalid JSON payload'
            })
        }
    except Exception as e:
        logger.error(f"Failed to invoke agent: {str(e)}", exc_info=True)
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': f'Failed to invoke agent: {str(e)}'
            })
        }
