resource "jamfpro_category" "terraform_managed" {
  name     = "Terraform Managed"
  priority = 9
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
  script_contents = file("${path.module}/../../scripts/flush-dns-cache.zsh")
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

locals {
  # Widen a rollout by adding the next ring here, so every promotion is a reviewable one-line change
  rename_policy_rings = ["Ring 0 - IT", "Ring 1 - Early Adopters", "Ring 2 - Broad"]
}

module "rename_computer_to_serial" {
  source = "../../modules/scripted_policy"

  name             = "Rename Computer to Serial"
  script_contents  = file("${path.module}/../../scripts/rename-computer-to-serial.zsh")
  category_id      = jamfpro_category.terraform_managed.id
  scope_group_ids  = [for ring in local.rename_policy_rings : jamfpro_smart_computer_group_v3.ring[ring].id]
  info             = "Sets the computer name to PREFIX-SERIAL."
  parameter4_label = "Name prefix (defaults to MAC)"
  parameter4       = "LAB"
}

# The provider only compares cleanly with profiles Jamf Pro generated, so this one was built in the console first
resource "jamfpro_macos_configuration_profile_plist" "login_window_message" {
  name                = "Login Window Message"
  description         = "Managed by Terraform."
  category_id         = jamfpro_category.terraform_managed.id
  level               = "System"
  distribution_method = "Install Automatically"
  redeploy_on_update  = "Newly Assigned"
  user_removable      = false
  payloads            = file("${path.module}/../../profiles/login-window-message.mobileconfig")

  scope {
    all_computers      = false
    computer_group_ids = [jamfpro_smart_computer_group_v3.ring["Ring 0 - IT"].id]
  }
}
