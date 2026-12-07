variable "user_email" {
  description = "Email address for CloudWatch notifications"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}