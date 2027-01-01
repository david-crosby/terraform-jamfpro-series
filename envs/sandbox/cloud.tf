# State lives here so a teammate or a pipeline can use it, with a lock so only one change runs at a time
terraform {
  cloud {
    organization = "plan-and-apply"

    workspaces {
      name = "jamfpro-sandbox"
    }
  }
}
