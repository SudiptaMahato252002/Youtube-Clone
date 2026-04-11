resource "aws_s3_bucket" "raw_videos" {
    bucket = "${var.project_name}-raw-videos-${var.environment}"

    tags = {
        Project     = var.project_name
        Environment = var.environment
        Stage       = "1"
    }
}

resource "aws_s3_bucket_public_access_block" "raw_videos" {
    bucket = aws_s3_bucket.raw_videos.id
    block_public_acls = true
    block_public_policy = true
    ignore_public_acls = true
    restrict_public_buckets = true
}

resource "aws_s3_bucket_cors_configuration" "raw_videos" {
    bucket = aws_s3_bucket.raw_videos.id
    
    cors_rule {
      allowed_headers = ["*"]
      allowed_methods = ["PUT"]
      allowed_origins = ["*"]
      expose_headers = ["ETag"]
      max_age_seconds = 3000
    }
}

resource "aws_s3_bucket_notification" "enable_eventbridge" {
    bucket = aws_s3_bucket.raw_videos.id
    eventbridge = true
}


resource "aws_cloudwatch_event_rule" "s3_upload_rule" {
    name = "${var.project_name}-s3-upload-${var.environment}"
    event_pattern = jsonencode({
        source=["aws.s3"]
        detail-type=["Object Created"]
        detail={
            bucket={
                name=[aws_s3_bucket.raw_videos.bucket]
            }
            object={
                key=[{
                    prefix="raw/"
                }]
            }
        }
    })
}

resource "aws_cloudwatch_event_target" "lambda_target" {
    rule = aws_cloudwatch_event_rule.s3_upload_rule.name
    target_id = "SendToLambda"
    arn = aws_lambda_function.enqueue_job.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
    statement_id = "AllowEventBridgeInvoke"
    action = "lambda:InvokeFunction"
    function_name = aws_lambda_function.enqueue_job.function_name
    principal = "events.amazonaws.com"
    source_arn = aws_cloudwatch_event_rule.s3_upload_rule.arn
}

output "raw_videos_bucket_name" {
  value = aws_s3_bucket.raw_videos.bucket
}