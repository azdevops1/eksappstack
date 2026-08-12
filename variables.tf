variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix used for all resources"
  type        = string
  default     = "ledger-demo"
}

variable "environment" {
  description = "Environment name (used for tagging / cost allocation)"
  type        = string
  default     = "dev"
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.30"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS managed node group"
  type        = string
  default     = "t3.medium"
}

variable "app_image" {
  description = "Container image for the demo app"
  type        = string
  default     = "nginxdemos/hello:latest"
}

variable "cost_center" {
  description = "Cost center tag applied to all resources for cost allocation"
  type        = string
  default     = "platform-eng"
}
