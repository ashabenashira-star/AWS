output "ec2_public_ips" {
  description = "Public IP addresses of the deployed EC2 instances"
  value       = { for k, instance in aws_instance.my_instance : k => instance.public_ip }
}
