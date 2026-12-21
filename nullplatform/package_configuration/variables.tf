variable "nrn" {
  description = "NRN of the place the package is configured for (an organization, account, namespace or application). The package must be installed there or above."
  type        = string
}

variable "package_slug" {
  description = "Slug of the installed package."
  type        = string
}

variable "dimensions" {
  description = "Dimensions of the place, e.g. { environment = \"production\" }. Empty configures everything under nrn. Changing them configures another place."
  type        = map(string)
  default     = {}
}

variable "values" {
  description = "The package's values for this place, by the names its manifest reads them: usually one group per form the package brings, laid out as that form is, e.g. { settings = { size = \"large\" }, channel = { selector = { cluster = \"production\" } } }. A component the package marks optional and given no values is not created here. The platform does not answer them with the place, so a value changed outside OpenTofu is not seen."
  type        = any
  default     = {}
}

variable "package_version" {
  description = "Version of the package the place is configured with: the version of the installation that governs it. Wire it to package_installation's installed_version: the place then waits for the installation and is configured again when the installation moves. A version the installation is not on is refused. Null only reports the version."
  type        = string
  default     = null
}

variable "imports" {
  description = "Components already there that this configuration must use instead of creating, by their name in the package's manifest, e.g. { channel = \"<id>\" }. Each is used as it is, and removing the place leaves it."
  type        = map(string)
  default     = {}
}

variable "no_hooks" {
  description = "Leave out what the package's own tasks (the hooks of its manifest) make, when the place is configured and when it is removed. False runs them on the machine running the apply, which then needs git, read access to the package's repository and mise."
  type        = bool
  default     = false
}
