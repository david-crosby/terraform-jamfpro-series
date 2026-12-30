resource "jamfpro_category" "terraform_managed" {
  name     = "Terraform Managed"
  priority = 9
}

resource "jamfpro_script" "rename_computer_to_serial" {
  name            = "Rename Computer to Serial"
  category_id     = jamfpro_category.terraform_managed.id
  priority        = "AFTER"
  script_contents = file("${path.module}/scripts/rename-computer-to-serial.zsh")
  info            = "Sets the computer name to PREFIX-SERIAL."
  notes           = "Managed by Terraform. Edit in Git, not in Jamf Pro."
  parameter4      = "Name prefix (defaults to MAC)"
}

resource "jamfpro_computer_extension_attribute" "deployment_ring" {
  name                   = "Deployment Ring"
  description            = "Which ring this Mac receives changes in. Managed by Terraform."
  enabled                = true
  input_type             = "POPUP"
  popup_menu_choices     = var.deployment_rings
  inventory_display_type = "GENERAL"
  data_type              = "STRING"
}

# Built by hand in the console, then adopted with an import block in episode 3
resource "jamfpro_script" "flush_dns_cache" {
  name            = "Flush DNS Cache"
  category_id     = jamfpro_category.terraform_managed.id
  priority        = "AFTER"
  script_contents = file("${path.module}/scripts/flush-dns-cache.zsh")
}

resource "jamfpro_smart_computer_group_v3" "ring" {
  for_each = toset(var.deployment_rings)

  name        = "Deployment Ring: ${each.value}"
  description = "Macs in ${each.value}. Managed by Terraform."

  criteria {
    name        = jamfpro_computer_extension_attribute.deployment_ring.name
    priority    = 0
    search_type = "is"
    value       = each.value
  }
}
