variable "instance_type" {
  description = "The type of instance to use"
  default     = "t3.micro"
}

variable "env" {
  description = "The environment for the instance"
  default     = "dev"
}