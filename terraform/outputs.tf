output "instance_id" {
  description = "EC2 instance ID (connect with: aws ssm start-session --target <id>)"
  value       = aws_instance.app.id
}

output "artifacts_bucket" {
  description = "Name of the private, encrypted S3 bucket"
  value       = aws_s3_bucket.artifacts.bucket
}

output "ec2_role_arn" {
  description = "ARN of the least-privilege IAM role attached to the instance"
  value       = aws_iam_role.app.arn
}
