
resource "aws_dynamodb_table" "main" {
  name         = "${var.project_name}-${var.environment}-${var.dynamodb_table_name}"
  billing_mode = var.dynamodb_billing_mode
  hash_key     = "PK"
  range_key    = "SK"

  read_capacity  = var.dynamodb_billing_mode == "PROVISIONED" ? var.dynamodb_read_capacity : null
  write_capacity = var.dynamodb_billing_mode == "PROVISIONED" ? var.dynamodb_write_capacity : null

  attribute {
    name = "PK"
    type = "S"
  }

  attribute {
    name = "SK"
    type = "S"
  }

  attribute {
    name = "GSI1PK"
    type = "S"
  }

  attribute {
    name = "GSI1SK"
    type = "S"
  }

  global_secondary_index {
    name            = "GSI1"
    hash_key        = "GSI1PK"
    range_key       = "GSI1SK"
    projection_type = "ALL"

    read_capacity  = var.dynamodb_billing_mode == "PROVISIONED" ? var.dynamodb_read_capacity : null
    write_capacity = var.dynamodb_billing_mode == "PROVISIONED" ? var.dynamodb_write_capacity : null
  }

  ttl {
    attribute_name = "TTL"
    enabled        = true
  }
  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-${var.dynamodb_table_name}"
  }

  lifecycle {
    prevent_destroy = false # Set to true in production
  }
}


resource "aws_appautoscaling_target" "dynamodb_read" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  max_capacity       = var.dynamodb_read_capacity * 5
  min_capacity       = var.dynamodb_read_capacity
  resource_id        = "table/${aws_dynamodb_table.main.name}"
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "dynamodb_read" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  name               = "${var.project_name}-${var.environment}-dynamodb-read-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.dynamodb_read[0].resource_id
  scalable_dimension = aws_appautoscaling_target.dynamodb_read[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.dynamodb_read[0].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
    target_value       = 70.0
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}

resource "aws_appautoscaling_target" "dynamodb_write" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  max_capacity       = var.dynamodb_write_capacity * 5
  min_capacity       = var.dynamodb_write_capacity
  resource_id        = "table/${aws_dynamodb_table.main.name}"
  scalable_dimension = "dynamodb:table:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "dynamodb_write" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  name               = "${var.project_name}-${var.environment}-dynamodb-write-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.dynamodb_write[0].resource_id
  scalable_dimension = aws_appautoscaling_target.dynamodb_write[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.dynamodb_write[0].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }
    target_value       = 70.0
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}


resource "aws_appautoscaling_target" "dynamodb_gsi_read" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  max_capacity       = var.dynamodb_read_capacity * 5
  min_capacity       = var.dynamodb_read_capacity
  resource_id        = "table/${aws_dynamodb_table.main.name}/index/GSI1"
  scalable_dimension = "dynamodb:index:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "dynamodb_gsi_read" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  name               = "${var.project_name}-${var.environment}-dynamodb-gsi-read-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.dynamodb_gsi_read[0].resource_id
  scalable_dimension = aws_appautoscaling_target.dynamodb_gsi_read[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.dynamodb_gsi_read[0].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
    target_value = 70.0
  }
}

resource "aws_appautoscaling_target" "dynamodb_gsi_write" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  max_capacity       = var.dynamodb_write_capacity * 5
  min_capacity       = var.dynamodb_write_capacity
  resource_id        = "table/${aws_dynamodb_table.main.name}/index/GSI1"
  scalable_dimension = "dynamodb:index:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "dynamodb_gsi_write" {
  count = var.dynamodb_billing_mode == "PROVISIONED" && var.dynamodb_enable_autoscaling ? 1 : 0

  name               = "${var.project_name}-${var.environment}-dynamodb-gsi-write-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.dynamodb_gsi_write[0].resource_id
  scalable_dimension = aws_appautoscaling_target.dynamodb_gsi_write[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.dynamodb_gsi_write[0].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }
    target_value = 70.0
  }
}
