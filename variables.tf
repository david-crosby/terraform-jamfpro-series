variable "deployment_rings" {
  description = "Rings used to stage changes across the fleet, smallest and most tolerant first."
  type        = list(string)
  default     = ["Ring 0 - IT", "Ring 1 - Early Adopters", "Ring 2 - Broad"]
}
