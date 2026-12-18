output "vpc_id" {
  description = "ID of the SELVA VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "availability_zones" {
  description = "Availability Zones used by SELVA"
  value       = aws_subnet.private[*].availability_zone
}

output "launch_template_id" {
  description = "ID of the SELVA EC2 launch template"
  value       = aws_launch_template.web.id
}

output "launch_template_version" {
  description = "Latest version of the launch template"
  value       = aws_launch_template.web.latest_version
}

output "load_balancer_dns" {
  description = "Public DNS name of the SELVA load balancer"
  value       = aws_lb.web.dns_name
}

output "website_url" {
  description = "Public URL of the SELVA development website"
  value       = "http://${aws_lb.web.dns_name}"
}

output "target_group_arn" {
  description = "ARN of the SELVA application target group"
  value       = aws_lb_target_group.web.arn
}

output "autoscaling_group_name" {
  description = "Name of the SELVA Auto Scaling Group"
  value       = aws_autoscaling_group.web.name
}

output "minimum_capacity" {
  description = "Configured minimum application capacity"
  value       = var.min_size
}

output "desired_capacity" {
  description = "Configured desired application capacity"
  value       = var.desired_capacity
}

output "maximum_capacity" {
  description = "Configured maximum application capacity"
  value       = var.max_size
}
