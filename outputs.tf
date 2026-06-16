output "ec2_public_ip" {
  description = "Visit this IP in your browser to see your portfolio"
  value       = aws_instance.portfolio.public_ip
}

output "s3_bucket_name" {
  description = "S3 bucket for build artifacts"
  value       = aws_s3_bucket.portfolio_assets.bucket
}

output "environment" {
  value = terraform.workspace
}