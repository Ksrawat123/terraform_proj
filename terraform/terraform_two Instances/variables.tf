variable "region" {
  description = "AWS region"
  default     = "ap-south-1"
}

variable "flask_port" {
  default = 5000
}

variable "express_port" {
  default = 3000
}

variable "key_name" {
  description = "terrafarm_ec2"
}

variable "public_ssh_cidr" {
  description = "CIDR block allowed to SSH (e.g., your IP)"
  default     = "0.0.0.0/0"
}
