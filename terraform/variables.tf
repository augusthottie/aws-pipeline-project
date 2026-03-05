variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "aws-pipeline-tf"
}

variable "repo_name" {
  description = "CodeCommit repository name"
  type        = string
  default     = "aws-pipeline-demo"
}

variable "branch_name" {
  description = "Branch to trigger pipeline"
  type        = string
  default     = "main"
}

variable "instance_type" {
  description = "EC2 instance type for deployment targets"
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 3000
}

variable "approval_email" {
  description = "Email address for pipeline approval notifications"
  type        = string
}

variable "termination_wait_minutes" {
  description = "Minutes to wait before terminating blue instances after traffic shift"
  type        = number
  default     = 5
}
