variable "aws_region" {
  default = "us-east-1"
}

variable "environment" {
  default = "dev"
}

variable "project_name" {
  default = "cocina-inteligente"
}

variable "anthropic_api_key" {
  type      = string
  sensitive = true
}

variable "whatsapp_token" {
  type      = string
  sensitive = true
}

variable "whatsapp_phone_number_id" {
  type = string
}

variable "whatsapp_business_account_id" {
  type = string
}
