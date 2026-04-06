variable "project_name" {
    type = string
    description = "Used as a prefix for all resource names"
    default = "video-platform"
  
}
variable "environment" {
    type = string
    default = "dev"
}

variable "allowed_upload_origins" {
  type = list(string)
  description = "Origins allowed to call the upload API and PUT to S3 via presigned URL"
  default = [ "*" ]
}

variable "aws_region" {
    type = string
    default = "ap-south-1"
}


