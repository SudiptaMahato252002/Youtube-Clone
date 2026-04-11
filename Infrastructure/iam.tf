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
  assume_role_policy = jsonencode({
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



resource "aws_iam_role" "ecs_instance_role" {
    name="ecs-instance-role"
    assume_role_policy = jsonencode({
        Version="2012-10-17"
        Statement=[{
            Effect="Allow"
            Action="sts:AssumeRole"
            Principal={
                Service="ec2.amazonaws.com"
            }
        }]
    })
  
}

resource "aws_iam_role_policy_attachment" "ecs_instance_policy" {
    role=aws_iam_role.ecs_instance_role.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
  
}

resource "aws_iam_role_policy_attachment" "ecr_pull" {
    role = aws_iam_role.ecs_instance_role.name
    policy_arn="arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_instance_profile" "ecs_instance_profile" {
  name = "ecsInstanceProfile"
  role = aws_iam_role.ecs_instance_role.name
}


resource "aws_iam_role" "ecs_task_role" {
  name="video-worker-task-role"
  assume_role_policy = jsonencode({
    Version="2012-10-17"
    Statement=[{
        Effect="Allow"
        Action="sts:AssumeRole"
        Principal={
        Service="ecs-tasks.amazonaws.com"
    }    
    }]
  })
}

resource "aws_iam_role_policy" "ecs_persmissions" {
  role = aws_iam_role.ecs_task_role.name
  policy = jsonencode({
    Version="2012-10-17"
    Statement=[{
        Effect="Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage"
        ]
        Resource=aws_sqs_queue.video_processing_queue.arn
    },
    {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource="${aws_s3_bucket.raw_videos.arn}/*"
    }]
  })
}