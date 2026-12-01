variable "report_port" {
  description = "Host port published for the report container"
  type        = number
  default     = 8800
}

variable "student_id_last4" {
  type        = string
}
