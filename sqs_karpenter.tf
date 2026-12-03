resource "aws_sqs_queue" "karpenter" {
  name                       = format("%s-karpenter", var.project_name)
  delay_seconds              = 0
  message_retention_seconds  = 86400
  receive_wait_time_seconds  = 10
  visibility_timeout_seconds = 60
  sqs_managed_sse_enabled    = true

  tags = var.tags
}

data "aws_iam_policy_document" "karpenter_queue" {
  statement {
    effect    = "Allow"
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.karpenter.arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com", "sqs.amazonaws.com"]
    }
  }

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["sqs:*"]
    resources = [aws_sqs_queue.karpenter.arn]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_sqs_queue_policy" "karpenter" {
  queue_url = aws_sqs_queue.karpenter.id
  policy    = data.aws_iam_policy_document.karpenter_queue.json
}

resource "aws_cloudwatch_event_rule" "karpenter_instance_terminate" {

  name        = format("%s-karpenter-instance-terminate", var.project_name)
  description = var.project_name

  event_pattern = jsonencode({
    source = ["aws.autoscaling"]
    detail-type = [
      "EC2 Instance-terminate Lifecycle Action"
    ]
  })
}

resource "aws_cloudwatch_event_target" "karpenter_instance_terminate" {

  rule      = aws_cloudwatch_event_rule.karpenter_instance_terminate.name
  target_id = "SendToSQS"
  arn       = aws_sqs_queue.karpenter.arn
}


resource "aws_cloudwatch_event_rule" "karpenter_scheduled_change" {

  name        = format("%s-karpenter-scheduled-change", var.project_name)
  description = var.project_name

  event_pattern = jsonencode({
    source = ["aws.health"]
    detail-type = [
      "AWS Health Event"
    ]
    detail = {
      service = [
        "EC2"
      ]
      eventTypeCategory = [
        "scheduledChange"
      ]
    }
  })
}

resource "aws_cloudwatch_event_target" "karpenter_scheduled_change" {

  rule      = aws_cloudwatch_event_rule.karpenter_scheduled_change.name
  target_id = "SendToSQS"
  arn       = aws_sqs_queue.karpenter.arn
}

resource "aws_cloudwatch_event_rule" "karpenter_spot_termination" {

  name        = format("%s-karpenter-spot-termination", var.project_name)
  description = var.project_name

  event_pattern = jsonencode({
    source = ["aws.ec2"]
    detail-type = [
      "EC2 Spot Instance Interruption Warning"
    ]
  })
}

resource "aws_cloudwatch_event_target" "karpenter_spot_termination" {

  rule      = aws_cloudwatch_event_rule.karpenter_spot_termination.name
  target_id = "SendToSQS"
  arn       = aws_sqs_queue.karpenter.arn
}


resource "aws_cloudwatch_event_rule" "karpenter_rebalance" {

  name        = format("%s-karpenter-rebalance", var.project_name)
  description = var.project_name

  event_pattern = jsonencode({
    source = ["aws.ec2"]
    detail-type = [
      "EC2 Instance Rebalance Recommendation"
    ]
  })
}

resource "aws_cloudwatch_event_target" "karpenter_rebalance" {

  rule      = aws_cloudwatch_event_rule.karpenter_rebalance.name
  target_id = "SendToSQS"
  arn       = aws_sqs_queue.karpenter.arn
}


resource "aws_cloudwatch_event_rule" "karpenter_state_change" {

  name        = format("%s-karpenter-state-change", var.project_name)
  description = var.project_name

  event_pattern = jsonencode({
    source = ["aws.ec2"]
    detail-type = [
      "EC2 Instance State-change Notification"
    ]
  })
}

resource "aws_cloudwatch_event_target" "karpenter_state_change" {

  rule      = aws_cloudwatch_event_rule.karpenter_state_change.name
  target_id = "SendToSQS"
  arn       = aws_sqs_queue.karpenter.arn
}