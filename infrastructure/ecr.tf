# ECR Repository for the Docker Image
resource "aws_ecr_repository" "kotlin-sandbox" {
  name         = "kotlin-sandbox"
  force_delete = true
}

output "ecr_repository_url" {
  value = aws_ecr_repository.kotlin-sandbox.repository_url
}
