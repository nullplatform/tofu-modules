variable "nrn" {
  description = "NRN of the installing organization where the package is installed (an organization, account, namespace or application). The package is looked up as visible there."
  type        = string
}

variable "package_slug" {
  description = "Slug of the package to install."
  type        = string
}

variable "package_version" {
  description = "Exact semver of the package revision to install (X.Y.Z, without a leading v). New services and scopes are born with it."
  type        = string

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.package_version))
    error_message = "package_version must be a semver X.Y.Z, without a leading v."
  }
}

variable "visible_to" {
  description = "Where inside the installing organization the package's specifications are usable: these NRNs and everything below them. Null uses [nrn]. Every entry must be under the installing organization."
  type        = list(string)
  default     = null
}

################################################################################
# A version that keeps a manifest
################################################################################
variable "meta" {
  description = "The package's own parameters where it is installed, e.g. { time_zone = \"UTC\" }: what they are read for is the package's to say. Stored as given and never a secret. Null leaves the installation's parameters as they are."
  type        = any
  default     = null
}

variable "imports" {
  description = "For a version that keeps a manifest: components already there that installing must use instead of creating, by their name in the manifest, e.g. { scope-type = \"<id>\" }. Each is used as it is, and uninstalling leaves it."
  type        = map(string)
  default     = {}
}

variable "no_hooks" {
  description = "For a version that keeps a manifest: leave out what the package's own tasks (the hooks of its manifest) make, when installing, moving to another version and uninstalling. False runs them on the machine running the apply, which then needs git, read access to the package's repository and mise."
  type        = bool
  default     = false
}
