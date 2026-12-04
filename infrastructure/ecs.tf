# IAM Role allowing ECS Fargate to pull images from ECR
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "kotlin-sandbox-exec-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ECS Cluster & Task Definition
resource "aws_ecs_cluster" "main" {
  name = "kotlin-sandbox-cluster"
}

resource "aws_ecs_task_definition" "kotlin-sandbox-app" {
  family                   = "kotlin-sandbox"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256" # 0.25 vCPU
  memory                   = "512" # 512 MB
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([{
    name      = "kotlin-app"
    image     = "${aws_ecr_repository.kotlin-sandbox.repository_url}:latest"
    essential = true
    portMappings = [{
      containerPort = 8080
      hostPort      = 8080
      protocol      = "tcp"
    }]
  }])
}

# 6. Service
resource "aws_ecs_service" "kotlin-sandbox-app" {
  name            = "kotlin-sandbox-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.kotlin-sandbox-app.arn
  desired_count   = 0
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.public[*].id
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }
}


