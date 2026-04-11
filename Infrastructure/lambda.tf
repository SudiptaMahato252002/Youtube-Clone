resource "aws_lambda_function" "presigned_url" {
    function_name= "${var.project_name}-presigned-url-${var.environment}"
    description   = "Generates an S3 presigned URL for direct video upload from the client"

    filename="${path.module}/../Lambda/presigned-url-lambda.zip"
    source_code_hash=filebase64sha256("${path.module}/../Lambda/presigned-url-lambda.zip")

    handler="index.handler"
    runtime="nodejs20.x"

    role=aws_iam_role.presigned_url_lambda.arn
    timeout = 10
    memory_size = 128

    environment {
      variables = {
        RAW_BUCKET_NAME= aws_s3_bucket.raw_videos.bucket
        PRESIGNED_URL_TTL_SECONDS = "900"
        AWS_NODEJS_CONNECTION_REUSE_ENABLED = "1"

      }
    }

    tags = {
        Project     = var.project_name
        Environment = var.environment
        Stage       = "1"
    }

    depends_on = [
        aws_iam_role_policy_attachment.presigned_url_basic_execution,
        aws_iam_role_policy.presigned_url_s3
    ]
}

resource "aws_cloudwatch_log_group" "presigned_url_lambda" {
    name              = "/aws/lambda/${aws_lambda_function.presigned_url.function_name}"
    retention_in_days = 7
}



resource "aws_lambda_function" "enqueue_job" {
    function_name = "${var.project_name}-enqueue-job-${var.environment}"
    description   = "Triggered by S3 upload via EventBridge — pushes video job onto SQS"

    filename="${path.module}/../Lambda/enqueue-job-lambda.zip"
    source_code_hash=filebase64sha256("${path.module}/../Lambda/enqueue-job-lambda.zip")

    handler="index.handler"
    runtime="nodejs20.x"

    role = aws_iam_role.enqueue_job_lambda.arn
    timeout = 10
    memory_size = 128

     environment {
        variables = {
        SQS_URL = aws_sqs_queue.video_processing_queue.url
        AWS_NODEJS_CONNECTION_REUSE_ENABLED = "1"
        }
    }

    tags = {
        Project     = var.project_name
        Environment = var.environment
        Stage       = "1"
    }

}

resource "aws_cloudwatch_log_group" "enqueue_job_lambda" {
    name="/aws/lambda/${aws_lambda_function.enqueue_job.function_name}"
    retention_in_days = 7
}