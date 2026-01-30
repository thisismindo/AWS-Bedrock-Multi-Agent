variable "lambda_function_name" {
  description = "Name of the Lambda function to monitor."
  type        = string
}

variable "api_gateway_name" {
  description = "Name of the API Gateway REST API to monitor."
  type        = string
}

variable "api_gateway_stage" {
  description = "Name of the API Gateway stage to monitor."
  type        = string
}

variable "alarm_actions" {
  description = "List of ARNs to notify when alarm triggers (e.g., SNS topic ARNs). Leave empty for no notifications."
  type        = list(string)
  default     = []
}

variable "lambda_error_threshold" {
  description = "Number of Lambda errors to trigger alarm."
  type        = number
  default     = 1
}

variable "lambda_throttle_threshold" {
  description = "Number of Lambda throttles to trigger alarm."
  type        = number
  default     = 1
}

variable "api_5xx_threshold" {
  description = "Number of API Gateway 5XX errors to trigger alarm."
  type        = number
  default     = 1
}

variable "api_4xx_threshold" {
  description = "Number of API Gateway 4XX errors to trigger alarm."
  type        = number
  default     = 10
}

variable "evaluation_periods" {
  description = "Number of periods to evaluate for alarm."
  type        = number
  default     = 1
}

variable "period_seconds" {
  description = "Period in seconds for each evaluation."
  type        = number
  default     = 300
}
