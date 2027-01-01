# Without this, Terraform looks for a provider called hashicorp/jamfpro, which doesn't exist
terraform {
  required_providers {
    jamfpro = {
      source = "deploymenttheory/jamfpro"
    }
  }
}
