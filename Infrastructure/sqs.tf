resource "aws_sqs_queue" "video_processing_queue" {
    name = "${var.project_name}-video-processing-${var.environment}"
    delay_seconds = 60
    message_retention_seconds = 86400
    tags = {
        Project     = var.project_name
        Environment = var.environment
    }
}


output "video_processing_queue_url" {
  value = aws_sqs_queue.video_processing_queue.id
}
