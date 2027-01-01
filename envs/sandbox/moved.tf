# Same objects in Jamf Pro, new addresses in code. Keep these until everyone
# with an older copy of the repo has applied them
moved {
  from = jamfpro_script.rename_computer_to_serial
  to   = module.rename_computer_to_serial.jamfpro_script.this
}

moved {
  from = jamfpro_policy.rename_computer_to_serial
  to   = module.rename_computer_to_serial.jamfpro_policy.this
}
