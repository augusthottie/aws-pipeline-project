resource "aws_codepipeline" "pipeline" {
  name     = "${var.project_name}-pipeline"
  role_arn = aws_iam_role.codepipeline.arn

  artifact_store {
    location = aws_s3_bucket.artifacts.id
    type     = "S3"
  }

  # =========================================================================
  # Stage 1: Source — CodeCommit
  # =========================================================================
  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeCommit"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        RepositoryName       = var.repo_name
        BranchName           = var.branch_name
        PollForSourceChanges = false
      }
    }
  }

  # =========================================================================
  # Stage 2: Build — CodeBuild
  # =========================================================================
  stage {
    name = "Build"

    action {
      name             = "Build"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["build_output"]

      configuration = {
        ProjectName = aws_codebuild_project.build.name
      }
    }
  }

  # =========================================================================
  # Stage 3: Approval — Manual with SNS
  # =========================================================================
  stage {
    name = "Approval"

    action {
      name     = "ApproveManually"
      category = "Approval"
      owner    = "AWS"
      provider = "Manual"
      version  = "1"

      configuration = {
        NotificationArn = aws_sns_topic.approval.arn
        CustomData      = "New build is ready for deployment. Please review and approve."
      }
    }
  }

  # =========================================================================
  # Stage 4: Deploy — CodeDeploy Blue/Green
  # =========================================================================
  stage {
    name = "Deploy"

    action {
      name            = "Deploy"
      category        = "Deploy"
      owner           = "AWS"
      provider        = "CodeDeploy"
      version         = "1"
      input_artifacts = ["build_output"]

      configuration = {
        ApplicationName     = aws_codedeploy_app.app.name
        DeploymentGroupName = aws_codedeploy_deployment_group.blue_green.deployment_group_name
      }
    }
  }
}

# =============================================================================
# CloudWatch Event Rule — trigger pipeline on CodeCommit push
# =============================================================================

resource "aws_cloudwatch_event_rule" "codecommit" {
  name        = "${var.project_name}-codecommit-trigger"
  description = "Trigger pipeline on push to ${var.branch_name}"

  event_pattern = jsonencode({
    source      = ["aws.codecommit"]
    detail-type = ["CodeCommit Repository State Change"]
    resources   = ["arn:aws:codecommit:${var.aws_region}:${data.aws_caller_identity.current.account_id}:${var.repo_name}"]
    detail = {
      event         = ["referenceCreated", "referenceUpdated"]
      referenceType = ["branch"]
      referenceName = [var.branch_name]
    }
  })
}

resource "aws_cloudwatch_event_target" "codepipeline" {
  rule     = aws_cloudwatch_event_rule.codecommit.name
  arn      = aws_codepipeline.pipeline.arn
  role_arn = aws_iam_role.eventbridge.arn
}

# =============================================================================
# EventBridge Role — allow CloudWatch Events to trigger pipeline
# =============================================================================

resource "aws_iam_role" "eventbridge" {
  name = "${var.project_name}-eventbridge-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "eventbridge" {
  name = "${var.project_name}-eventbridge-policy"
  role = aws_iam_role.eventbridge.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "codepipeline:StartPipelineExecution"
      Resource = aws_codepipeline.pipeline.arn
    }]
  })
}
