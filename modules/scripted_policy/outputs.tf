output "script_id" {
  description = "Jamf Pro ID of the script."
  value       = jamfpro_script.this.id
}

output "policy_id" {
  description = "Jamf Pro ID of the policy."
  value       = jamfpro_policy.this.id
}
