output "instance_id" {
  description = "Bastion EC2 instance ID"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Bastion public IP"
  value       = var.associate_eip ? aws_eip.this[0].public_ip : aws_instance.this.public_ip
}

output "public_dns" {
  description = "Bastion public DNS"
  value       = aws_instance.this.public_dns
}

output "private_ip" {
  description = "Bastion private IP"
  value       = aws_instance.this.private_ip
}

output "instance_profile_name" {
  description = "Bastion instance profile name"
  value       = aws_iam_instance_profile.this.name
}
