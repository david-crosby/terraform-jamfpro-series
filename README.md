# Terraform with Jamf Pro

The code from my YouTube series on managing Jamf Pro with Terraform. It starts with an empty folder and ends with a pipeline that deploys your changes for you.

It's for Jamf admins who know their way around the console but haven't used Terraform. You don't need to be a developer.

- **Watch:** [Plan & Apply on YouTube](https://www.youtube.com/@plan-and-apply)
- **Playlist:** [`$ man terraform | Jamf Pro as code`](https://www.youtube.com/playlist?list=PLREyWJAfmqU8)

> Use a test Jamf Pro instance with no real devices on it. Please don't learn this on production.

## Thank you to Deployment Theory

This series uses the Jamf Pro provider, which is written and maintained by [Deployment Theory](https://github.com/deploymenttheory). It's a community project, not made by Jamf, and none of this would exist without them.

- [The provider](https://github.com/deploymenttheory/terraform-provider-jamfpro) (give it a star)
- [Provider documentation](https://registry.terraform.io/providers/deploymenttheory/jamfpro/latest/docs)
- [Their training](https://github.com/deploymenttheory/terraform-training-jamfpro)
- [Their demo pipeline](https://github.com/deploymenttheory/terraform-demo-jamfpro-v2)
- Help: `#terraform-provider-jamfpro` on the Mac Admins Slack

## Episodes

Each episode has a tag, so you can see the code exactly as it was at the end of that video. Tags are added as the episodes are made.

| Tag | Episode |
|---|---|
| `ep01` | Getting set up, and our first change |
| `ep02` | Scripts and extension attributes |
| `ep03` | State, drift and importing what you already have |
| `ep04` | Smart groups, policies and configuration profiles |
| `ep05` | Modules, environments and remote state |
| `ep06` | Plan on a pull request, apply on merge |

## What you need

- A Mac with [Homebrew](https://brew.sh)
- Terraform 1.13 or later
- A test Jamf Pro instance, with permission to create API roles and clients. Episode 4 onwards needs Jamf Pro 11.28 or later

## Getting started

**1. Install Terraform**

```zsh
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

**2. Get the code**

```zsh
git clone --branch ep01 https://github.com/david-crosby/terraform-jamfpro-series.git
cd terraform-jamfpro-series
```

**3. Create an API role and client**

In Jamf Pro, go to **Settings > System > API roles and clients**.

Create a role with the privileges listed [below](#api-privileges), then a client that uses it. Set the access token lifetime to 900 seconds. Five minutes or less won't work, because the provider asks for a new token five minutes before the old one runs out.

**4. Save the client ID and secret in your Keychain**

Each command asks you for the value, so it never ends up in your shell history.

```zsh
security add-generic-password -a "$USER" -s "jamfpro-tf-client-id" -T "" -w
security add-generic-password -a "$USER" -s "jamfpro-tf-client-secret" -T "" -w
```

**5. Add your Jamf Pro address**

```zsh
cp env.zsh.example env.zsh
```

Open `env.zsh` and change `yourinstance` to your own. Git ignores this file, so it stays on your Mac.

**6. Run it**

```zsh
source ./env.zsh
terraform init
terraform plan -parallelism=1
terraform apply -parallelism=1
```

macOS asks before it reads each Keychain item. Click **Allow**, not **Always Allow**. You need to run `source ./env.zsh` again in every new Terminal window.

`-parallelism=1` makes one change at a time, which is more reliable with Jamf Pro.

These steps are for episodes 1 to 4. Episode 5 moves things around, so read the next section too.

## From episode 5

The code is now in folders, and state lives in [HCP Terraform](https://app.terraform.io). The free tier is enough.

| Folder | What's in it |
|---|---|
| `modules/` | Building blocks you can use again. `scripted_policy` makes a script and the policy that runs it |
| `envs/sandbox/` | One Jamf Pro instance, with its own state. Run Terraform from here |
| `scripts/` and `profiles/` | Files that every environment shares |

**1. Move into the environment folder**

```zsh
cd envs/sandbox
cp env.zsh.example env.zsh
```

Add your Jamf Pro address to `env.zsh`, as before. If you've been following along with your own state file, move it into this folder too, or Terraform will try to make everything again.

**2. Connect to HCP Terraform**

Create a free account and an organisation. In `cloud.tf`, change `plan-and-apply` to the name of yours. Then:

```zsh
terraform login
terraform init
```

Say `yes` if it offers to migrate your existing state.

**3. Keep the runs on your Mac**

In HCP Terraform, open the `jamfpro-sandbox` workspace and go to **Settings > General**. Under **Execution mode**, choose **Local (custom)** and save. HCP Terraform then only looks after your state, and never sees your Jamf Pro credentials.

**4. Run it**

```zsh
source ./env.zsh
terraform plan -parallelism=1
```

## From episode 6

GitHub Actions now runs Terraform for you. You need your own copy of this repo on GitHub, and the HCP Terraform set-up from episode 5.

| Workflow | When it runs | What it does |
|---|---|---|
| `terraform.yml` | On a pull request | Checks the code and shows you the plan |
| `terraform.yml` | After a merge to `main` | Waits for your approval, then applies |
| `drift.yml` | Weekdays at 06:17 UTC, or when you start it | Fails if Jamf Pro no longer matches the code |

**1. Make a second API client**

In Jamf Pro, add a client called `Terraform CI` with the same role and a 900 second token lifetime. If you ever need to cut the pipeline off, yours keeps working.

**2. Make an HCP Terraform token**

In your organisation, go to **Settings > API tokens > Team tokens** and create one with an expiry date.

**3. Add four secrets**

In GitHub, go to **Settings > Secrets and variables > Actions** and add these as repository secrets. The names have to match exactly.

| Secret | Value |
|---|---|
| `JAMFPRO_INSTANCE_FQDN` | Your Jamf Pro address, with `https://` on the front |
| `JAMFPRO_CLIENT_ID` | The client ID from step 1 |
| `JAMFPRO_CLIENT_SECRET` | The client secret from step 1 |
| `TF_API_TOKEN` | The token from step 2 |

**4. Make the approval step**

Go to **Settings > Environments** and create one called `sandbox`.

- Turn on **Required reviewers** and add yourself
- Turn off **Allow administrators to bypass configured protection rules**
- Limit **Deployment branches and tags** to `main`

On GitHub's Free, Pro and Team plans, required reviewers only work on public repos. In a private repo on those plans, a merge applies straight away. Anyone can read a public repo's logs, so never print anything private in a workflow.

**5. Protect `main`**

Open a pull request first, so the `plan` check has run once. Then go to **Settings > Rulesets**, create a branch ruleset for the default branch, and set it to **Active**. Require a pull request, and require the `plan` check to pass.

Working alone, leave the required approvals at 0, as you can't approve your own pull request. In a team, set it to 1 and turn on **Prevent self-review** in the environment.

## API privileges

Start with only what you need, and add more as you go.

| Episode | Create, Read, Update and Delete on |
|---|---|
| `ep01` | Categories |
| `ep02` | Scripts, Computer Extension Attributes |
| `ep04` | Smart Computer Groups, Policies, macOS Configuration Profiles |

## If something goes wrong

| What you see | What to check |
|---|---|
| `token lifetime is shorter than buffer period` | The access token lifetime is five minutes or less. Raise it on the API client. |
| Terraform asks you to type in values | You may have copied the full example from the provider docs. The provider block here is empty on purpose. |
| An error about the auth method | Your settings haven't loaded. Run `source ./env.zsh`. |
| `401 Unauthorized` | The client is disabled, or the ID or secret in your Keychain is wrong. |
| `403` with `INVALID_PRIVILEGE` | The API role is missing a privilege. Check the table above. |
| `Custom parallelism values are currently not supported` | The HCP Terraform workspace is still on Remote. Set **Execution mode** to **Local (custom)**. |
| `client_secret must be provided` in GitHub | A secret is missing, or its name is spelt differently in the workflow. In the log, a secret that loaded shows as `***` and one that didn't is blank. |
| The plan fails at **Check formatting** | Run `terraform fmt -recursive` and push again. |
| Init in GitHub says it changed the lock file | It only has your Mac's checksum. In `envs/sandbox`, run `terraform providers lock -platform=darwin_arm64 -platform=linux_amd64` and commit it. |
| The apply changed more than the pull request showed | Something changed in Jamf Pro in between. Apply makes a fresh plan, so approve soon after you merge. |
| The plan wants to create everything again | Terraform can't see your state. Check you're in the right folder, and that your state came with you. |

Still stuck? Leave a comment on the video. For problems with the provider itself, ask in the Slack channel above.

## About

Made by David "Bing" Crosby. Find me on [LinkedIn](https://www.linkedin.com/in/david-bing-crosby/).

This is an independent project. Views are my own and not those of my employer.