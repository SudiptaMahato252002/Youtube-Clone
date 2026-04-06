resource "aws_iam_role" "presigned_url_lambda" {
    name="${var.project_name}-presigned-url-lambda-${var.environment}"

    assume_role_policy = jsonencode({
        Version="2012-10-17"
        Statement=[{
            Effect="Allow"
            Principal={Service="lambda.amazonaws.com"}
            Action="sts:AssumeRole"
        }]
    })
  
}


resource "aws_iam_role_policy_attachment" "presigned_url_basic_execution" {
    role = aws_iam_role.presigned_url_lambda.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"

}

resource "aws_iam_role_policy" "presigned_url_s3" {
    name = "allow-s3-presigned-put"
    role = aws_iam_role.presigned_url_lambda.id
    policy = jsonencode({
        Version="2012-10-17"
        Statement=[{
            Effect="Allow"
            Action =["s3:PutObject"]
            Resource="${aws_s3_bucket.raw_videos.arn}/raw/*"
        }]
    })
    
}

resource "aws_iam_role" "enqueue_job_lambda" {
  name = "${var.project_name}-enqueue-job-lambda-${var.environment}"
  assume_role_policy = jsondecode({
        Version = "2012-10-17"
        Statement=[{
            Effect    = "Allow"
            Principal = { Service = "lambda.amazonaws.com" }
            Action    = "sts:AssumeRole"
        }]
  })
}


resource "aws_iam_role_policy_attachment" "enqueue_job_basic_execution" {
  role = aws_iam_role.enqueue_job_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}


resource "aws_iam_role_policy" "enqueue_job_sqs" {
    name="allow-sqs-send"
    role=aws_iam_role.enqueue_job_lambda.id
    policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["sqs:SendMessage"]
      Resource = aws_sqs_queue.video_processing_queue.arn
    }]
  })
}