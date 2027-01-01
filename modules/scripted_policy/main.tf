resource "jamfpro_script" "this" {
  name            = var.name
  category_id     = var.category_id
  priority        = "AFTER"
  script_contents = var.script_contents
  info            = var.info
  notes           = "Managed by Terraform. Edit in Git, not in Jamf Pro."
  parameter4      = var.parameter4_label
}

resource "jamfpro_policy" "this" {
  name            = var.name
  enabled         = true
  category_id     = var.category_id
  frequency       = var.frequency
  trigger_checkin = true

  scope {
    all_computers      = false
    computer_group_ids = var.scope_group_ids
  }

  payloads {
    scripts {
      id         = jamfpro_script.this.id
      priority   = "After"
      parameter4 = var.parameter4
    }

    maintenance {
      recon = true
    }
  }
}
