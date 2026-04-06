resource "aws_apigatewayv2_api" "main" {
    name = "${var.project_name}-api-${var.environment}"
    protocol_type = "HTTP"
    description   = "Video platform API — Stage 1: presigned URL endpoint"

    cors_configuration {
        allow_headers = ["Content-Type"]
        allow_methods = ["GET","POST","PUT","OPTIONS"]
        allow_origins = var.allowed_upload_origins
        max_age = 300
    }

    tags = {
        Project     = var.project_name
        Environment = var.environment
    }
}

resource "aws_cloudwatch_log_group" "api_gateway" {
  name              = "/aws/apigateway/${var.project_name}-${var.environment}"
  retention_in_days = 7
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.main.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
  destination_arn = aws_cloudwatch_log_group.api_gateway.arn

  format = jsonencode({
    requestId = "$context.requestId"
    ip        = "$context.identity.sourceIp"
    requestTime = "$context.requestTime"
    httpMethod = "$context.httpMethod"
    routeKey   = "$context.routeKey"
    status     = "$context.status"
  })
}

}



resource "aws_apigatewayv2_integration" "lambda_integration" {
    api_id = aws_apigatewayv2_api.main.id
    integration_type = "AWS_PROXY"
    integration_uri = aws_lambda_function.presigned_url.invoke_arn
    payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "upload_url" {
    api_id = aws_apigatewayv2_api.main.id
    route_key = "POST /upload-url"
    target = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
  
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id = "AllowAPIGatewayInvoke"
  action="lambda:InvokeFunction"
  function_name = aws_lambda_function.presigned_url.function_name
  principal = "apigateway.amazonaws.com"
  source_arn= "${aws_apigatewayv2_api.main.execution_arn}/*/*/upload-url"
  depends_on = [aws_apigatewayv2_route.upload_url]
}  

