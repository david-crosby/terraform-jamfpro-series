output "rename_script_id" {
  description = "Jamf Pro ID of the rename script, handy when checking things in the console."
  value       = jamfpro_script.rename_computer_to_serial.id
}

output "deployment_ring_ea_id" {
  description = "Jamf Pro ID of the Deployment Ring extension attribute."
  value       = jamfpro_computer_extension_attribute.deployment_ring.id
}
