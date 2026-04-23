output "kops_access_key_id" {
  value = aws_iam_access_key.kops.id
}

output "kops_secret_access_key" {
  value     = aws_iam_access_key.kops.secret
  sensitive = true
}

output "kops_user_arn" {
  value = aws_iam_user.kops.arn
}
