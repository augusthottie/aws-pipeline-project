output "alb_dns_name" {
  description = "ALB DNS name — access your app here"
  value       = "http://${aws_lb.main.dns_name}"
}

output "pipeline_name" {
  description = "CodePipeline name"
  value       = aws_codepipeline.pipeline.name
}

output "codedeploy_app" {
  description = "CodeDeploy application name"
  value       = aws_codedeploy_app.app.name
}

output "codebuild_project" {
  description = "CodeBuild project name"
  value       = aws_codebuild_project.build.name
}

output "artifact_bucket" {
  description = "S3 bucket for pipeline artifacts"
  value       = aws_s3_bucket.artifacts.id
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.app.name
}

output "sns_topic_arn" {
  description = "SNS topic for approval notifications (confirm subscription via email)"
  value       = aws_sns_topic.approval.arn
}
