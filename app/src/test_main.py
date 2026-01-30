import json
import pytest
from unittest.mock import MagicMock, patch

class TestLambdaHandler:
    """Unit tests for the Bedrock Agent Lambda handler."""

    @pytest.fixture
    def mock_bedrock_client(self):
        """Create a mock Bedrock Agent Runtime client."""
        with patch('boto3.client') as mock_client:
            mock_instance = MagicMock()
            mock_client.return_value = mock_instance
            yield mock_instance

    @pytest.fixture
    def valid_event(self):
        """Create a valid API Gateway event."""
        return {
            'body': json.dumps({
                'agent_id': 'test-agent-id',
                'alias_id': 'test-alias-id',
                'session_id': 'test-session',
                'prompt': 'Hello, agent!'
            })
        }

    def test_successful_invocation(self, mock_bedrock_client, valid_event):
        """Test successful agent invocation returns 200 with response."""
        from main import lambda_handler

        mock_bedrock_client.invoke_agent.return_value = {
            'completion': [
                {'chunk': {'bytes': b'Hello, '}},
                {'chunk': {'bytes': b'how can I help?'}}
            ]
        }

        result = lambda_handler(valid_event, None)

        assert result['statusCode'] == 200
        assert result['body'] == 'Hello, how can I help?'
        mock_bedrock_client.invoke_agent.assert_called_once_with(
            agentId='test-agent-id',
            agentAliasId='test-alias-id',
            sessionId='test-session',
            inputText='Hello, agent!',
            enableTrace=True
        )

    def test_missing_agent_id(self, mock_bedrock_client):
        """Test missing agent_id returns 400 error."""
        from main import lambda_handler

        event = {
            'body': json.dumps({
                'alias_id': 'test-alias-id'
            })
        }

        result = lambda_handler(event, None)

        assert result['statusCode'] == 400
        body = json.loads(result['body'])
        assert 'agent_id' in body['error']
        mock_bedrock_client.invoke_agent.assert_not_called()

    def test_missing_alias_id(self, mock_bedrock_client):
        """Test missing alias_id returns 400 error."""
        from main import lambda_handler

        event = {
            'body': json.dumps({
                'agent_id': 'test-agent-id'
            })
        }

        result = lambda_handler(event, None)

        assert result['statusCode'] == 400
        body = json.loads(result['body'])
        assert 'alias_id' in body['error']
        mock_bedrock_client.invoke_agent.assert_not_called()

    def test_invalid_json_payload(self, mock_bedrock_client):
        """Test invalid JSON returns 400 error."""
        from main import lambda_handler

        event = {'body': 'not valid json'}

        result = lambda_handler(event, None)

        assert result['statusCode'] == 400
        body = json.loads(result['body'])
        assert 'Invalid JSON' in body['error']

    def test_default_session_and_prompt(self, mock_bedrock_client):
        """Test default values for session_id and prompt."""
        from main import lambda_handler

        mock_bedrock_client.invoke_agent.return_value = {
            'completion': [{'chunk': {'bytes': b'Response'}}]
        }

        event = {
            'body': json.dumps({
                'agent_id': 'test-agent-id',
                'alias_id': 'test-alias-id'
            })
        }

        result = lambda_handler(event, None)

        assert result['statusCode'] == 200
        mock_bedrock_client.invoke_agent.assert_called_once_with(
            agentId='test-agent-id',
            agentAliasId='test-alias-id',
            sessionId='default',
            inputText='Hello',
            enableTrace=True
        )

    def test_bedrock_client_exception(self, mock_bedrock_client, valid_event):
        """Test Bedrock client exception returns 500 error."""
        from main import lambda_handler

        mock_bedrock_client.invoke_agent.side_effect = Exception('Bedrock service error')

        result = lambda_handler(valid_event, None)

        assert result['statusCode'] == 500
        body = json.loads(result['body'])
        assert 'Failed to invoke agent' in body['error']
        assert 'Bedrock service error' in body['error']

    def test_empty_completion_response(self, mock_bedrock_client, valid_event):
        """Test empty completion response returns empty body."""
        from main import lambda_handler

        mock_bedrock_client.invoke_agent.return_value = {
            'completion': []
        }

        result = lambda_handler(valid_event, None)

        assert result['statusCode'] == 200
        assert result['body'] == ''

    def test_body_as_dict(self, mock_bedrock_client):
        """Test handler works when body is already a dict (non-API Gateway invocation)."""
        from main import lambda_handler

        mock_bedrock_client.invoke_agent.return_value = {
            'completion': [{'chunk': {'bytes': b'Response'}}]
        }

        event = {
            'body': {
                'agent_id': 'test-agent-id',
                'alias_id': 'test-alias-id'
            }
        }

        result = lambda_handler(event, None)

        assert result['statusCode'] == 200
