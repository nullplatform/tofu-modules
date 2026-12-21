################################################################################
# Package lookup
#
# The package is owned by its publisher, usually another organization that
# made it visible to every organization (visible_to organization=*), so it is
# found by where it is visible, not by its owner NRN. `version` resolves the
# exact revision this installation pins.
################################################################################
data "nullplatform_package" "this" {
  visible_at = var.nrn
  slug       = var.package_slug
  version    = var.package_version
}

################################################################################
# Installation
#
# New services and scopes under visible_to are born with default_revision_id.
# The installation does not follow the publisher's default afterwards: moving
# to another version is changing var.package_version.
#
# A version published with its manifest (`np package publish`) is installed by
# running it, as `np package install` does: the platform creates what the
# manifest says for install, the tasks of its install hooks run on the machine
# running the apply, and what was made is recorded on the installation and
# removed when it is destroyed. A version that keeps no manifest is installed
# by its installation alone, as before. Left at their defaults, the three
# arguments below are not sent.
################################################################################
resource "nullplatform_package_installation" "this" {
  nrn                 = var.nrn
  package_id          = data.nullplatform_package.this.id
  default_revision_id = data.nullplatform_package.this.revision_id
  visible_to          = var.visible_to

  meta     = var.meta == null ? null : jsonencode(var.meta)
  imports  = length(var.imports) > 0 ? var.imports : null
  no_hooks = var.no_hooks ? true : null
}

################################################################################
# Specification
#
# A service or scope package pins one specification. It belongs to the
# publisher and is readable at nrn only once the installation covers it. The
# id references the installation id instead of a depends_on: the id is unknown
# only while the installation is being created, so later plans (a version
# upgrade) read the specification at plan time.
################################################################################
data "nullplatform_service_specification" "this" {
  count = length(local.specification_ids) == 1 ? 1 : 0

  id = nullplatform_package_installation.this.id != "" ? one(local.specification_ids) : one(local.specification_ids)
}
