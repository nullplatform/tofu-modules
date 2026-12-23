terraform {
  required_providers {
    nullplatform = {
      source = "nullplatform/nullplatform"
      # nullplatform_package_installation installs a version that keeps a
      # manifest by running it, and takes meta, imports and no_hooks.
      version = ">= 0.0.115"
    }
  }
}
