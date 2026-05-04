output "instance_id" {
  description = "Load generator EC2 instance ID"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Load generator EC2 private IP"
  value       = aws_instance.this.private_ip
}

output "instance_profile_name" {
  description = "Load generator EC2 instance profile name"
  value       = aws_iam_instance_profile.this.name
}
