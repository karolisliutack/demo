import json
import os
import uuid
import logging
from datetime import datetime
import boto3
from botocore.exceptions import ClientError

# Configure logging
logger = logging.getLogger()
log_level = os.environ.get('LOG_LEVEL', 'INFO')
logger.setLevel(log_level)

# Initialize DynamoDB client
dynamodb = boto3.resource('dynamodb')
table_name = os.environ.get('DYNAMODB_TABLE')
table = dynamodb.Table(table_name)

# API key configuration (optional, for bonus feature)
API_KEY_ENABLED = os.environ.get('API_KEY_ENABLED', 'false').lower() == 'true'
API_KEY = os.environ.get('API_KEY', '')


def validate_api_key(event):
    """Validate API key from request header if API key auth is enabled."""
    if not API_KEY_ENABLED:
        return True

    headers = event.get('headers', {})
    provided_key = headers.get('x-api-key', '')

    if not provided_key or provided_key != API_KEY:
        return False
    return True


def lambda_handler(event, context):
    """
    Lambda handler for health check API endpoint.

    Validates request, logs event, generates unique ID,
    saves to DynamoDB, and returns health status.
    """
    try:
        # Log the complete request event to CloudWatch
        logger.info("Received event: %s", json.dumps(event))

        # Validate API key if enabled
        if not validate_api_key(event):
            logger.warning("Invalid or missing API key")
            return {
                'statusCode': 403,
                'headers': {
                    'Content-Type': 'application/json'
                },
                'body': json.dumps({
                    'error': 'Forbidden',
                    'message': 'Invalid or missing API key'
                })
            }

        # Extract HTTP method and body
        http_method = event.get('requestContext', {}).get('http', {}).get('method', 'UNKNOWN')
        logger.info("HTTP Method: %s", http_method)

        # Parse request body for POST requests
        payload = None
        if http_method == 'POST':
            try:
                body = event.get('body', '')
                if not body:
                    logger.warning("Empty request body for POST request")
                    return {
                        'statusCode': 400,
                        'headers': {
                            'Content-Type': 'application/json'
                        },
                        'body': json.dumps({
                            'error': 'Bad Request',
                            'message': 'Request body must contain a JSON object with "payload" key'
                        })
                    }

                request_body = json.loads(body)

                # Input validation: JSON body must contain "payload" key
                if 'payload' not in request_body:
                    logger.warning("Request body missing required 'payload' key")
                    return {
                        'statusCode': 400,
                        'headers': {
                            'Content-Type': 'application/json'
                        },
                        'body': json.dumps({
                            'error': 'Bad Request',
                            'message': 'Request body must contain "payload" key'
                        })
                    }

                payload = str(request_body['payload'])

            except json.JSONDecodeError as e:
                logger.error("Invalid JSON in request body: %s", str(e))
                return {
                    'statusCode': 400,
                    'headers': {
                        'Content-Type': 'application/json'
                    },
                    'body': json.dumps({
                        'error': 'Bad Request',
                        'message': 'Invalid JSON in request body'
                    })
                }

        # Generate unique ID for this request
        request_id = str(uuid.uuid4())
        timestamp = int(datetime.utcnow().timestamp())

        # Prepare item for DynamoDB (exclude None values)
        item = {
            'request_id': request_id,
            'timestamp': timestamp,
            'http_method': http_method,
            'source_ip': event.get('requestContext', {}).get('http', {}).get('sourceIp', 'unknown'),
            'user_agent': event.get('requestContext', {}).get('http', {}).get('userAgent', 'unknown'),
            'environment': os.environ.get('ENVIRONMENT', 'unknown'),
        }

        # Only add payload if present (DynamoDB does not accept None values)
        if payload is not None:
            item['payload'] = payload

        # Save request to DynamoDB
        try:
            table.put_item(Item=item)
            logger.info("Successfully saved request %s to DynamoDB", request_id)
        except ClientError as e:
            logger.error("Error saving to DynamoDB: %s", str(e))
            return {
                'statusCode': 500,
                'headers': {
                    'Content-Type': 'application/json'
                },
                'body': json.dumps({
                    'error': 'Internal Server Error',
                    'message': 'Failed to save request to database'
                })
            }

        # Return successful response
        response = {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': json.dumps({
                'status': 'healthy',
                'message': 'Request processed and saved.',
                'request_id': request_id,
                'timestamp': timestamp
            })
        }

        logger.info("Returning successful response for request %s", request_id)
        return response

    except Exception as e:
        logger.error("Unexpected error: %s", str(e), exc_info=True)
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': json.dumps({
                'error': 'Internal Server Error',
                'message': 'An unexpected error occurred'
            })
        }
