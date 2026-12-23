################################################################################
# Package lookup
#
# The package is found the way it is installed: by where it is visible, since
# its publisher is usually another NRN, or another organization.
################################################################################
data "nullplatform_package" "this" {
  visible_at = var.nrn
  slug       = var.package_slug
}

################################################################################
# Place
#
# `np package configure` for one place: an NRN and its dimensions. The platform
# runs the manifest the installed version keeps: it creates what the manifest
# says for configure there, with var.values filled in (the place's settings,
# the channel of its agent), and records the place with what it created. The
# tasks of the manifest's configure hooks run on the machine running the apply.
# Other values configure the place again; destroying removes what configuring
# created there, the last created first, and then the place.
#
# The package must be installed at nrn or above it first. Wire
# var.package_version to package_installation's installed_version: the place
# then waits for the installation, and is configured again when it moves.
################################################################################
resource "nullplatform_package_configuration" "this" {
  package_id = data.nullplatform_package.this.id
  nrn        = var.nrn
  dimensions = var.dimensions
  version    = var.package_version

  values   = length(var.values) > 0 ? jsonencode(var.values) : null
  imports  = length(var.imports) > 0 ? var.imports : null
  no_hooks = var.no_hooks ? true : null
}
