# Changelog

## Unreleased


### Features

* **packages:** `scope_definition` takes `service_spec_slug`, and `service_definition` takes `service_slug` and `link_slugs`, to publish a specification under a plain name with a namespaced slug ("AWS Lambda" as `np-aws-lambda`), so a specification published for every organization can live next to the copies organizations already run under the derived slug. Omitted, the platform keeps deriving the slug from the name. Requires provider >= 0.0.113
* **service_definition:** action specifications pass `external` from their template, so their forms can resolve fields through external context
* **agent:** `rbac_scope` and `rbac_additional_namespaces` limit the agent's permissions to its namespace and a list of extra namespaces. Requires chart >= 5.0.0
* **agent:** `rbac_rules` sets the agent's own RBAC rules. Requires chart >= 5.0.0
* **agent:** `worker_service_accounts` runs each package's worker with its own ServiceAccount, RBAC and cloud identity. Requires chart >= 5.0.0
* **container_orchestration/eks:** `alb_autocreate_enabled`, `alb_autocreate_name_prefix` and `alb_autocreate_timeout_seconds` turn on ALB autocreation for k8s scopes from the provider
* **eks:** the vpc-cni addon enforces Kubernetes NetworkPolicies (`enable_network_policy`, on by default). NetworkPolicies already in the cluster start being enforced
* **agent:** `rbac_scope` and `worker_service_accounts[*].scope` accept `"labeled"`: the ServiceAccount that runs scopes gets the scopes permissions only in namespaces labeled `nullplatform=true`. Adds `rbac_gateway_namespaces` / `gateway_namespaces` (namespaces without the label where it reads the gateways) and `labeled_namespaces_ready`. Requires chart >= 5.2.0 and `admission_policy.create`

### Bug Fixes

* **packages:** drop `package.requires_providers` from `scope_definition` and `service_definition`, and the `missing_optional_requirements` output from `package_installation`, `scope_package_installation` and `service_package_installation`: the platform never accepted the declaration and provider 0.0.112 removed both, so a `tofu init -upgrade` under the `>= 0.0.110` pin failed to validate. The modules now require provider >= 0.0.112
* **external_dns:** support public and private DNS on Azure with ExternalDNS: `label_filter` now applies to the `azure` and `azure-private-dns` providers, and the new `gateway_name` limits route sources to one Gateway, so a public instance keeps internal scopes out of the public zone while an `azure-private-dns` instance publishes them in the Private DNS zone (split-horizon)

## [9.35.0](https://github.com/nullplatform/tofu-modules/compare/v9.34.0...v9.35.0) (2026-12-30)


### Features

* **base,container_orchestration:** in-cluster gateway ports and service_to_service switch ([#717](https://github.com/nullplatform/tofu-modules/issues/717)) ([9b6ef5a](https://github.com/nullplatform/tofu-modules/commit/9b6ef5ac262ac91e5fc78aabb5428f37c0db0aec))

## [9.34.0](https://github.com/nullplatform/tofu-modules/compare/v9.33.2...v9.34.0) (2026-12-29)


### Features

* **base,istio:** pin Istio 1.31.6 and Gateway API v1.6.0 ([54b6754](https://github.com/nullplatform/tofu-modules/commit/54b6754dd78eab472c4cd06da7f34a40df14361e))
* **base,istio:** pin Istio 1.31.6 and Gateway API v1.6.0 ([#758](https://github.com/nullplatform/tofu-modules/issues/758)) ([3b94262](https://github.com/nullplatform/tofu-modules/commit/3b9426275314be08178f203f5458a13b6cbed826))


### Bug Fixes

* **ci:** map every VERSIONS.md row and keep Istio one minor behind ([772e845](https://github.com/nullplatform/tofu-modules/commit/772e845033723101d529c33111f367a0c31a1c2b))

## [9.33.2](https://github.com/nullplatform/tofu-modules/compare/v9.33.1...v9.33.2) (2026-12-28)


### Bug Fixes

* **agent:** deploy the agent into var.namespace ([#754](https://github.com/nullplatform/tofu-modules/issues/754)) ([c11cf58](https://github.com/nullplatform/tofu-modules/commit/c11cf585da7c72b520c6cf70e9d1bdf262ed31fc))

## [9.33.1](https://github.com/nullplatform/tofu-modules/compare/v9.33.0...v9.33.1) (2026-12-28)


### Bug Fixes

* **agent:** derive legacy istio template paths from the agent image's home ([#716](https://github.com/nullplatform/tofu-modules/issues/716)) ([902dbc7](https://github.com/nullplatform/tofu-modules/commit/902dbc72a4f56bc00d980e6011265811099c3ab2))

## [9.33.0](https://github.com/nullplatform/tofu-modules/compare/v9.32.0...v9.33.0) (2026-12-23)


### Features

* **container_orchestration:** add traffic_proxy to eks, aks and gke ([#752](https://github.com/nullplatform/tofu-modules/issues/752)) ([6ea4d25](https://github.com/nullplatform/tofu-modules/commit/6ea4d250e0447c6afa8b8be626930ec5d6a6cd63))

## [9.32.0](https://github.com/nullplatform/tofu-modules/compare/v9.31.0...v9.32.0) (2026-12-21)


### Features

* **gke:** take the network from a shared vpc host project ([ea89251](https://github.com/nullplatform/tofu-modules/commit/ea892513b45aaf70a425d10bf5a0cf1e902969bb))
* **gke:** take the network from a shared vpc host project ([#750](https://github.com/nullplatform/tofu-modules/issues/750)) ([1df5458](https://github.com/nullplatform/tofu-modules/commit/1df54584241edc0ab4e972406a649767c22e6f4d))

## [9.31.0](https://github.com/nullplatform/tofu-modules/compare/v9.30.1...v9.31.0) (2026-12-21)


### Features

* **base:** pass additional gateways to the base chart ([#748](https://github.com/nullplatform/tofu-modules/issues/748)) ([0f4ae32](https://github.com/nullplatform/tofu-modules/commit/0f4ae32731860e098c77f4f40fc060c67e5f4d26))

## [9.30.1](https://github.com/nullplatform/tofu-modules/compare/v9.30.0...v9.30.1) (2026-12-17)


### Bug Fixes

* **istio:** default image_hub to docker.io/istio ([#744](https://github.com/nullplatform/tofu-modules/issues/744)) ([d16694e](https://github.com/nullplatform/tofu-modules/commit/d16694e24cc05529dd84a64a86afef1437e2bcca))

## [9.30.0](https://github.com/nullplatform/tofu-modules/compare/v9.29.0...v9.30.0) (2026-12-16)


### Features

* **agent:** add admission_policy to turn on the chart's admission policy ([#740](https://github.com/nullplatform/tofu-modules/issues/740)) ([b35eb7d](https://github.com/nullplatform/tofu-modules/commit/b35eb7dce00575abbca78280eff4d62c3806a51c))

## [9.29.0](https://github.com/nullplatform/tofu-modules/compare/v9.28.0...v9.29.0) (2026-12-16)


### Features

* **base:** label the nullplatform and agent namespaces nullplatform=true ([9b5e6f5](https://github.com/nullplatform/tofu-modules/commit/9b5e6f57f92ff70133fa5971f8542367a33deced))
* **base:** label the nullplatform and agent namespaces nullplatform=true ([#723](https://github.com/nullplatform/tofu-modules/issues/723)) ([add2c20](https://github.com/nullplatform/tofu-modules/commit/add2c2063128d7c81d62b197f3582b1237919ad7))

## [9.28.0](https://github.com/nullplatform/tofu-modules/compare/v9.27.0...v9.28.0) (2026-12-10)


### Features

* **parameter_storage_definition:** add repository_token for private repositories ([#733](https://github.com/nullplatform/tofu-modules/issues/733)) ([3d29346](https://github.com/nullplatform/tofu-modules/commit/3d29346f09e1aeb442f4d79034dccb3ce857fd9b))

## [9.27.0](https://github.com/nullplatform/tofu-modules/compare/v9.26.1...v9.27.0) (2026-12-05)


### Features

* **container_orchestration/eks:** configure ALB autocreation from the provider ([6235242](https://github.com/nullplatform/tofu-modules/commit/6235242fc3314580c47f177fdbfc713c29a15a58))
* **container_orchestration/eks:** configure ALB autocreation from the provider ([#731](https://github.com/nullplatform/tofu-modules/issues/731)) ([bcf9011](https://github.com/nullplatform/tofu-modules/commit/bcf9011c760984c3a32760d1d0d64a32b9ab702d))

## [9.26.1](https://github.com/nullplatform/tofu-modules/compare/v9.26.0...v9.26.1) (2026-12-04)


### Bug Fixes

* **gcp:** allow google provider 6.x in gke, iam and security ([2c5b509](https://github.com/nullplatform/tofu-modules/commit/2c5b5098558674fde215d0770eef2213203db7a6))
* **gcp:** allow google provider 6.x in gke, iam and security ([#729](https://github.com/nullplatform/tofu-modules/issues/729)) ([9197184](https://github.com/nullplatform/tofu-modules/commit/919718403b7f831e08533ae6e15d2032fd57726c))

## [9.26.0](https://github.com/nullplatform/tofu-modules/compare/v9.25.0...v9.26.0) (2026-12-02)


### Features

* **nullplatform/approvals:** add checklist and action modules ([#703](https://github.com/nullplatform/tofu-modules/issues/703)) ([603dfc6](https://github.com/nullplatform/tofu-modules/commit/603dfc648cb63a3b428876fc14dd1f774c7d880a))

## [9.25.0](https://github.com/nullplatform/tofu-modules/compare/v9.24.0...v9.25.0) (2026-12-02)


### Features

* **nullplatform/workflows:** add workflow module ([#712](https://github.com/nullplatform/tofu-modules/issues/712)) ([8e1fa52](https://github.com/nullplatform/tofu-modules/commit/8e1fa52c0e78e222650d7283318413f8ab0a4ed2))

## [9.24.0](https://github.com/nullplatform/tofu-modules/compare/v9.23.0...v9.24.0) (2026-12-02)


### Features

* **eks:** enforce NetworkPolicies through the vpc-cni addon ([#722](https://github.com/nullplatform/tofu-modules/issues/722)) ([0e452b8](https://github.com/nullplatform/tofu-modules/commit/0e452b8d50849283d5fe86dde7b0f97a1e56c2fc))

## [9.23.0](https://github.com/nullplatform/tofu-modules/compare/v9.22.0...v9.23.0) (2026-12-02)


### Features

* **agent:** scope the agent's RBAC and give each worker its own ServiceAccount ([#721](https://github.com/nullplatform/tofu-modules/issues/721)) ([0bb6da7](https://github.com/nullplatform/tofu-modules/commit/0bb6da797d2d477bbf577f888d449e63704b9bb2))

## [9.22.0](https://github.com/nullplatform/tofu-modules/compare/v9.21.0...v9.22.0) (2026-11-30)


### Features

* **parameter_storage_definition_agent_association:** add optional filters ([#718](https://github.com/nullplatform/tofu-modules/issues/718)) ([5555152](https://github.com/nullplatform/tofu-modules/commit/555515299e4b6e131df639342d080a8390e9b3e3))

## [9.21.0](https://github.com/nullplatform/tofu-modules/compare/v9.20.0...v9.21.0) (2026-11-26)


### Features

* **service_definition:** pass external to action specifications ([#641](https://github.com/nullplatform/tofu-modules/issues/641)) ([00ffb3b](https://github.com/nullplatform/tofu-modules/commit/00ffb3b45410d6a1c0c1dc749ba930be17d0870f))

## [9.20.0](https://github.com/nullplatform/tofu-modules/compare/v9.19.1...v9.20.0) (2026-11-25)


### Features

* **agent:** make --command-executor-debug configurable ([#709](https://github.com/nullplatform/tofu-modules/issues/709)) ([0b67378](https://github.com/nullplatform/tofu-modules/commit/0b67378aafcdfec9196a065458e912205f7a9a9c))

## [9.19.1](https://github.com/nullplatform/tofu-modules/compare/v9.19.0...v9.19.1) (2026-11-25)


### Bug Fixes

* **scope_definition_agent_association:** reject enabled_override on worker channels ([#708](https://github.com/nullplatform/tofu-modules/issues/708)) ([2baff99](https://github.com/nullplatform/tofu-modules/commit/2baff999899e6a1f93e1116f71425ec59c32f7ca))

## [9.19.0](https://github.com/nullplatform/tofu-modules/compare/v9.18.0...v9.19.0) (2026-11-24)


### Features

* **base,istio:** gateway access logs for scopes without the nginx sidecar ([#682](https://github.com/nullplatform/tofu-modules/issues/682)) ([3ca53b4](https://github.com/nullplatform/tofu-modules/commit/3ca53b4af150c2fdd431e2c526047606bc8f1d2d))

## [9.18.0](https://github.com/nullplatform/tofu-modules/compare/v9.17.3...v9.18.0) (2026-11-18)


### Features

* **istio:** let consumers choose the image hub ([#702](https://github.com/nullplatform/tofu-modules/issues/702)) ([b017a8d](https://github.com/nullplatform/tofu-modules/commit/b017a8d24c1e98ed20ebe09d8b6b5ceebd761c24))

## [9.17.3](https://github.com/nullplatform/tofu-modules/compare/v9.17.2...v9.17.3) (2026-11-17)


### Bug Fixes

* **eks:** mirror API default attrs to stop provider_config plan drift ([#698](https://github.com/nullplatform/tofu-modules/issues/698)) ([2d0ade9](https://github.com/nullplatform/tofu-modules/commit/2d0ade9a8da12e1b6ddcc45822bde53115431c79))

## [9.17.2](https://github.com/nullplatform/tofu-modules/compare/v9.17.1...v9.17.2) (2026-11-17)


### Bug Fixes

* **istio:** point the chart repository at blob.istio.io ([7cc8811](https://github.com/nullplatform/tofu-modules/commit/7cc881119c5611c14c7ebee291e9d61afb4b17d6))
* **istio:** point the chart repository at blob.istio.io ([#699](https://github.com/nullplatform/tofu-modules/issues/699)) ([e61f7f9](https://github.com/nullplatform/tofu-modules/commit/e61f7f96b4ea88e4d9d03c209dcc273d0fcc7b62))

## [9.17.1](https://github.com/nullplatform/tofu-modules/compare/v9.17.0...v9.17.1) (2026-11-16)


### Bug Fixes

* **external_dns:** create provider secrets after their namespace ([#696](https://github.com/nullplatform/tofu-modules/issues/696)) ([2128c8b](https://github.com/nullplatform/tofu-modules/commit/2128c8bd1a2797a4268770883c269600930a878e))

## [9.17.0](https://github.com/nullplatform/tofu-modules/compare/v9.16.0...v9.17.0) (2026-11-13)


### Features

* **scope_configuration:** read payload defaults from the scope's spec schema ([#691](https://github.com/nullplatform/tofu-modules/issues/691)) ([472a054](https://github.com/nullplatform/tofu-modules/commit/472a054858e4a2c6aafd04f9428ba91993889418))

## [9.16.0](https://github.com/nullplatform/tofu-modules/compare/v9.15.0...v9.16.0) (2026-11-13)


### Features

* **nullplatform:** service_package_publish and scope_package_publish ([#693](https://github.com/nullplatform/tofu-modules/issues/693)) ([db66e36](https://github.com/nullplatform/tofu-modules/commit/db66e366e232a1a2efe4f670ec964b3db8aac0f1))

## [9.15.0](https://github.com/nullplatform/tofu-modules/compare/v9.14.0...v9.15.0) (2026-11-12)


### Features

* **container_orchestration:** default naming_strategy to qualified ([#657](https://github.com/nullplatform/tofu-modules/issues/657)) ([4009913](https://github.com/nullplatform/tofu-modules/commit/400991394148fe7db739cefb2340d2040488a835))


### Bug Fixes

* **prometheus:** stop scraping the logs-controller twice ([#683](https://github.com/nullplatform/tofu-modules/issues/683)) ([2576c30](https://github.com/nullplatform/tofu-modules/commit/2576c303156e2234ed0a40e7e966114467b7d114))

## [9.14.0](https://github.com/nullplatform/tofu-modules/compare/v9.13.1...v9.14.0) (2026-11-11)


### Features

* **infrastructure:** require pinned chart and Kubernetes versions ([#670](https://github.com/nullplatform/tofu-modules/issues/670)) ([cf3b4be](https://github.com/nullplatform/tofu-modules/commit/cf3b4be98d42e201f98e03c4fc8aa5fcad90605d))

## [9.13.1](https://github.com/nullplatform/tofu-modules/compare/v9.13.0...v9.13.1) (2026-11-11)


### Bug Fixes

* **scope_configuration:** mirror every static-files spec default to stop drift ([#680](https://github.com/nullplatform/tofu-modules/issues/680)) ([adba7fb](https://github.com/nullplatform/tofu-modules/commit/adba7fb604dad9009fbdd594024b77e12af7a5be))

## [9.13.0](https://github.com/nullplatform/tofu-modules/compare/v9.12.0...v9.13.0) (2026-11-10)


### Features

* **agent:** add topology_spread_constraints variable ([#678](https://github.com/nullplatform/tofu-modules/issues/678)) ([0509917](https://github.com/nullplatform/tofu-modules/commit/0509917c3debaf86edbee75c8ee59a31916b104e))

## [9.12.0](https://github.com/nullplatform/tofu-modules/compare/v9.11.4...v9.12.0) (2026-11-09)


### Features

* **packages:** publish a specification under a plain name with a slug of its own ([#676](https://github.com/nullplatform/tofu-modules/issues/676)) ([d73bef6](https://github.com/nullplatform/tofu-modules/commit/d73bef600f7ba67f6aacee387a07f59785502f8e))

## [9.11.4](https://github.com/nullplatform/tofu-modules/compare/v9.11.3...v9.11.4) (2026-11-09)


### Bug Fixes

* **scope_package_installation:** create the scope type after the installation ([#669](https://github.com/nullplatform/tofu-modules/issues/669)) ([611cbc8](https://github.com/nullplatform/tofu-modules/commit/611cbc8eb372c9a88b4b86364d979f1b72024257))

## [9.11.3](https://github.com/nullplatform/tofu-modules/compare/v9.11.2...v9.11.3) (2026-11-06)


### Bug Fixes

* **packages:** drop requires_providers and missing_optional_requirements, removed from the provider ([39dbb4f](https://github.com/nullplatform/tofu-modules/commit/39dbb4f1a69cd05771a8bcf3a6abfe9c6993d7c1))
* **packages:** drop requires_providers and missing_optional_requirements, removed from the provider ([#675](https://github.com/nullplatform/tofu-modules/issues/675)) ([0e0cde1](https://github.com/nullplatform/tofu-modules/commit/0e0cde1881e105239405aa1f3111da1e1b047771))

## [9.11.2](https://github.com/nullplatform/tofu-modules/compare/v9.11.1...v9.11.2) (2026-11-06)


### Bug Fixes

* **scope_definition:** surface gomplate errors when a template fails to render ([#672](https://github.com/nullplatform/tofu-modules/issues/672)) ([d46bd20](https://github.com/nullplatform/tofu-modules/commit/d46bd20407e1a49042bf1ef0d0c60a2d68dd43e8))

## [9.11.1](https://github.com/nullplatform/tofu-modules/compare/v9.11.0...v9.11.1) (2026-11-03)


### Bug Fixes

* check out files with LF line endings on every platform ([#665](https://github.com/nullplatform/tofu-modules/issues/665)) ([ce98923](https://github.com/nullplatform/tofu-modules/commit/ce98923e3c220a9fea2887d374a106eb510aeece))

## [9.11.0](https://github.com/nullplatform/tofu-modules/compare/v9.10.0...v9.11.0) (2026-11-03)


### Features

* **parameters:** run the parameters provider as a worker (package-exec) ([#660](https://github.com/nullplatform/tofu-modules/issues/660)) ([bdc7162](https://github.com/nullplatform/tofu-modules/commit/bdc71624e5eeaff0a98d1de80b3662d46b52edae))

## [9.10.0](https://github.com/nullplatform/tofu-modules/compare/v9.9.0...v9.10.0) (2026-11-02)


### Features

* **container_orchestration:** publish scope routes on additional gateways ([#666](https://github.com/nullplatform/tofu-modules/issues/666)) ([ab47292](https://github.com/nullplatform/tofu-modules/commit/ab47292b346571728ebd1c29be39b95aa1739113))

## [9.9.0](https://github.com/nullplatform/tofu-modules/compare/v9.8.0...v9.9.0) (2026-10-30)


### Features

* **package-installation:** layered installs and a drop-in for scope_definition ([#662](https://github.com/nullplatform/tofu-modules/issues/662)) ([fa5230b](https://github.com/nullplatform/tofu-modules/commit/fa5230b6617d426383b0775049e336de05148a1f))

## [9.8.0](https://github.com/nullplatform/tofu-modules/compare/v9.7.0...v9.8.0) (2026-10-29)


### Features

* **agent:** add replicas and affinity variables ([#658](https://github.com/nullplatform/tofu-modules/issues/658)) ([a1fd490](https://github.com/nullplatform/tofu-modules/commit/a1fd490e3467aff43637881bc495a0c510ca96d9))

## [9.7.0](https://github.com/nullplatform/tofu-modules/compare/v9.6.0...v9.7.0) (2026-10-29)


### Features

* **packages:** add package installation modules ([#651](https://github.com/nullplatform/tofu-modules/issues/651)) ([cc219fe](https://github.com/nullplatform/tofu-modules/commit/cc219fe6955083e283d1a991c3c8300fd41a6c68))
* **scope_definition:** let a published package skip the scope type and NRN settings ([315f35b](https://github.com/nullplatform/tofu-modules/commit/315f35ba951fc6f505aeb3311da339b1c7634f1a))
* **scope_definition:** require np_api_key only to write the NRN settings ([c681cbc](https://github.com/nullplatform/tofu-modules/commit/c681cbcaa5dd04dd166708fdf69df8fc60371786))

## [9.6.0](https://github.com/nullplatform/tofu-modules/compare/v9.5.0...v9.6.0) (2026-10-27)


### Features

* **iam:** add ci-build-workflow-role to push assets with CI OIDC instead of access keys ([#652](https://github.com/nullplatform/tofu-modules/issues/652)) ([c616cc9](https://github.com/nullplatform/tofu-modules/commit/c616cc92b2781e2d267d22dca7c23c0c7b611261))

## [9.5.0](https://github.com/nullplatform/tofu-modules/compare/v9.4.0...v9.5.0) (2026-10-26)


### Features

* **agent:** expose resources for the agent and its workers ([#649](https://github.com/nullplatform/tofu-modules/issues/649)) ([1eb3d62](https://github.com/nullplatform/tofu-modules/commit/1eb3d62239bed301c95333d3ec2ec9ec78a0b77e))

## [9.4.0](https://github.com/nullplatform/tofu-modules/compare/v9.3.0...v9.4.0) (2026-10-20)


### Features

* **service_definition:** add visible_to override for the service specification ([#646](https://github.com/nullplatform/tofu-modules/issues/646)) ([46e2c0b](https://github.com/nullplatform/tofu-modules/commit/46e2c0b812bc913ab1429c36d971c0a812ec5605))

## [9.3.0](https://github.com/nullplatform/tofu-modules/compare/v9.2.0...v9.3.0) (2026-10-20)


### Features

* **scope_definition:** template_env_vars for spec templates ([#617](https://github.com/nullplatform/tofu-modules/issues/617)) ([c168c0a](https://github.com/nullplatform/tofu-modules/commit/c168c0a38c172cc6e1254e4e632027c0164b89bf))

## [9.2.0](https://github.com/nullplatform/tofu-modules/compare/v9.1.0...v9.2.0) (2026-10-20)


### Features

* **agent:** expose shutdown_drain_timeout_seconds ([#643](https://github.com/nullplatform/tofu-modules/issues/643)) ([1b08ec5](https://github.com/nullplatform/tofu-modules/commit/1b08ec5c06087d3e9dcc5d1eb1b936b482a56fb6))

## [9.1.0](https://github.com/nullplatform/tofu-modules/compare/v9.0.1...v9.1.0) (2026-10-19)


### Features

* **agent:** protect worker pods from autoscaler evictions ([#639](https://github.com/nullplatform/tofu-modules/issues/639)) ([da901e0](https://github.com/nullplatform/tofu-modules/commit/da901e035f8259605aa53cbbc38db4f283a4bf41))

## [9.0.1](https://github.com/nullplatform/tofu-modules/compare/v9.0.0...v9.0.1) (2026-10-19)


### Bug Fixes

* **ci:** commit VERSIONS.md separately and log the drift report ([#637](https://github.com/nullplatform/tofu-modules/issues/637)) ([2088d37](https://github.com/nullplatform/tofu-modules/commit/2088d37119d257b3bfdd866a0576642c91bbd1b1))

## [9.0.0](https://github.com/nullplatform/tofu-modules/compare/v8.9.1...v9.0.0) (2026-10-19)


### ⚠ BREAKING CHANGES

* **api_key:** type no longer accepts "scope_notification" or "service_notification", and the specification_slug input is removed. Remove those module calls and omit api_key in scope_definition_agent_association, service_definition_agent_association and parameter_storage_definition_agent_association so the platform manages the channel credential.

### Features

* **api_key:** remove scope_notification and service_notification types ([#629](https://github.com/nullplatform/tofu-modules/issues/629)) ([8e75fe2](https://github.com/nullplatform/tofu-modules/commit/8e75fe2af6c2cd4b9e066c4620b32544ab568a95))

## [8.9.1](https://github.com/nullplatform/tofu-modules/compare/v8.9.0...v8.9.1) (2026-10-16)


### Bug Fixes

* **ci:** retry public ECR reads in check-versions-upstream ([#635](https://github.com/nullplatform/tofu-modules/issues/635)) ([70e82d5](https://github.com/nullplatform/tofu-modules/commit/70e82d52c6986334033a91a8a3d9df0a3fb2f254))

## [8.9.0](https://github.com/nullplatform/tofu-modules/compare/v8.8.0...v8.9.0) (2026-10-16)


### Features

* **agent:** expose pod disruption settings of the agent chart ([#633](https://github.com/nullplatform/tofu-modules/issues/633)) ([9d4879b](https://github.com/nullplatform/tofu-modules/commit/9d4879bcc9b509f82663d66fe1d16d29e2453de2))

## [8.8.0](https://github.com/nullplatform/tofu-modules/compare/v8.7.1...v8.8.0) (2026-10-16)


### Features

* **ci:** track scopes, gateway-api and EKS Kubernetes versions in VERSIONS.md ([#631](https://github.com/nullplatform/tofu-modules/issues/631)) ([5931645](https://github.com/nullplatform/tofu-modules/commit/59316456eff37df3be656c0b624cbaae9ad44aab))

## [8.7.1](https://github.com/nullplatform/tofu-modules/compare/v8.7.0...v8.7.1) (2026-10-16)


### Bug Fixes

* **docs:** correct VERSIONS.md pins and validate its Ready-to-paste block ([#628](https://github.com/nullplatform/tofu-modules/issues/628)) ([1049144](https://github.com/nullplatform/tofu-modules/commit/1049144fd499f2a5108338a82aa7524b5cbdd394))

## [8.7.0](https://github.com/nullplatform/tofu-modules/compare/v8.6.0...v8.7.0) (2026-10-12)


### Features

* **ecr:** configure the build workflow IAM role instead of, or alongside, static keys ([#587](https://github.com/nullplatform/tofu-modules/issues/587)) ([d739b4f](https://github.com/nullplatform/tofu-modules/commit/d739b4f9cd82299457033e27483a89ce950395c3))

## [8.6.0](https://github.com/nullplatform/tofu-modules/compare/v8.5.0...v8.6.0) (2026-10-12)


### Features

* **agent_association:** make api_key optional for a platform-managed credential ([9446fd3](https://github.com/nullplatform/tofu-modules/commit/9446fd3b3a3c312daadb15959bd51532ffc9e4e3))
* **agent_association:** make api_key optional for a platform-managed credential ([#624](https://github.com/nullplatform/tofu-modules/issues/624)) ([7baf78f](https://github.com/nullplatform/tofu-modules/commit/7baf78fc18fcec9a11e948a84791d6b3e8eb84cd))

## [8.5.0](https://github.com/nullplatform/tofu-modules/compare/v8.4.0...v8.5.0) (2026-10-09)


### Features

* **azure:** support AKS Workload Identity for the agent and grant several roles per identity ([#621](https://github.com/nullplatform/tofu-modules/issues/621)) ([7fae4d0](https://github.com/nullplatform/tofu-modules/commit/7fae4d046a39ebb028ffb9f8490eb14ab07a6918))

## [8.4.0](https://github.com/nullplatform/tofu-modules/compare/v8.3.1...v8.4.0) (2026-10-08)


### Features

* **azure/acr_push_token:** add a push-only ACR token for CI ([fd0d75c](https://github.com/nullplatform/tofu-modules/commit/fd0d75c6927659e6c6a9d5f8715ed3844f00dcaa))
* **azure/acr:** allow disabling the admin user ([93601ab](https://github.com/nullplatform/tofu-modules/commit/93601abac11382505c89f147d091f702cf4f3024))
* **azure:** pull from ACR without secrets and push with a scoped token ([#622](https://github.com/nullplatform/tofu-modules/issues/622)) ([acd3098](https://github.com/nullplatform/tofu-modules/commit/acd3098ac1d785b5ef38151347b5eb5dee34bc21))

## [8.3.1](https://github.com/nullplatform/tofu-modules/compare/v8.3.0...v8.3.1) (2026-10-06)


### Bug Fixes

* **scope_configuration:** azure_distribution's only valid value is "front-door", not "blob-cdn" ([#618](https://github.com/nullplatform/tofu-modules/issues/618)) ([80a04d9](https://github.com/nullplatform/tofu-modules/commit/80a04d95f7ba62746f8adb704ee93a37f14e6eda))

## [8.3.0](https://github.com/nullplatform/tofu-modules/compare/v8.2.1...v8.3.0) (2026-10-06)


### Features

* **service_definition_agent_association:** route service telemetry notifications ([#613](https://github.com/nullplatform/tofu-modules/issues/613)) ([831cb5c](https://github.com/nullplatform/tofu-modules/commit/831cb5ca9212c2bbcaaba4a90ea00fd8a54a3784))

## [8.2.1](https://github.com/nullplatform/tofu-modules/compare/v8.2.0...v8.2.1) (2026-10-05)


### Bug Fixes

* apply label_filter on Azure and add gateway_name to external_dns ([049cf7d](https://github.com/nullplatform/tofu-modules/commit/049cf7d6ee1a1b5fcedb3366ecf7e815a4ea3c7e))
* apply label_filter on Azure and add gateway_name to external_dns ([#614](https://github.com/nullplatform/tofu-modules/issues/614)) ([e1babb1](https://github.com/nullplatform/tofu-modules/commit/e1babb1db0c6817ea7f90a1069f095586f594851))

## [8.2.0](https://github.com/nullplatform/tofu-modules/compare/v8.1.0...v8.2.0) (2026-10-01)


### Features

* **container_orchestration:** configure Kubernetes object naming per cluster ([#611](https://github.com/nullplatform/tofu-modules/issues/611)) ([7be76ee](https://github.com/nullplatform/tofu-modules/commit/7be76ee53a2f660762beaa44a5723ad5a1e98dbf))

## [8.1.0](https://github.com/nullplatform/tofu-modules/compare/v8.0.0...v8.1.0) (2026-09-28)


### Features

* **agent:** let installs tune the agent's liveness and readiness probes ([#609](https://github.com/nullplatform/tofu-modules/issues/609)) ([99fb7da](https://github.com/nullplatform/tofu-modules/commit/99fb7da184cd88b2844960d4dc73e15541e41672))

## [8.0.0](https://github.com/nullplatform/tofu-modules/compare/v7.14.0...v8.0.0) (2026-09-23)


### ⚠ BREAKING CHANGES

* **agent:** var.worker_ingress no longer exists. Any tfvars setting it must switch to ingress_stack — same values ("alb"/"istio"), same default ("istio"), same behavior otherwise.

### Features

* **agent:** worker orchestration opt-in, agent keeps its deploy env vars ([#594](https://github.com/nullplatform/tofu-modules/issues/594)) ([a55e414](https://github.com/nullplatform/tofu-modules/commit/a55e414170c6dec5d4e18c7166d10ec1eaa42834))

## [7.14.0](https://github.com/nullplatform/tofu-modules/compare/v7.13.0...v7.14.0) (2026-09-22)


### Features

* **scope_configuration:** expose the static-files distribution settings ([#605](https://github.com/nullplatform/tofu-modules/issues/605)) ([26cab10](https://github.com/nullplatform/tofu-modules/commit/26cab104d3ea9402f51d30781fadac31d8a60279))

## [7.13.0](https://github.com/nullplatform/tofu-modules/compare/v7.12.0...v7.13.0) (2026-09-22)


### Features

* **scope_definition_agent_association:** allow extra environment variables via extra_environment ([#598](https://github.com/nullplatform/tofu-modules/issues/598)) ([324166e](https://github.com/nullplatform/tofu-modules/commit/324166ec87fa65616993cad4ea221943722dfb86))

## [7.12.0](https://github.com/nullplatform/tofu-modules/compare/v7.11.1...v7.12.0) (2026-09-22)


### Features

* **agent:** let the agent pull its own image from a private registry ([#601](https://github.com/nullplatform/tofu-modules/issues/601)) ([ac74f9b](https://github.com/nullplatform/tofu-modules/commit/ac74f9bb3308671774475a44b6e45dc087d6b051))

## [7.11.1](https://github.com/nullplatform/tofu-modules/compare/v7.11.0...v7.11.1) (2026-09-22)


### Bug Fixes

* **docs:** track external-dns and aws-load-balancer-controller in VERSIONS.md ([#597](https://github.com/nullplatform/tofu-modules/issues/597)) ([42ad18d](https://github.com/nullplatform/tofu-modules/commit/42ad18dac641ade48c751b362d818e695245d758))

## [7.11.0](https://github.com/nullplatform/tofu-modules/compare/v7.10.1...v7.11.0) (2026-09-16)


### Features

* **cloud:** allow pinning aws account_id and region by variable ([#592](https://github.com/nullplatform/tofu-modules/issues/592)) ([c4f2c09](https://github.com/nullplatform/tofu-modules/commit/c4f2c0904e5887685bba5213cc897eb99d82f238))

## [7.10.1](https://github.com/nullplatform/tofu-modules/compare/v7.10.0...v7.10.1) (2026-09-16)


### Bug Fixes

* **packages:** require provider 0.0.104 where packages are published ([44dcbef](https://github.com/nullplatform/tofu-modules/commit/44dcbef569de5067e7e62b470b86421527c9cc5b))
* **packages:** require provider 0.0.104 where packages are published ([#590](https://github.com/nullplatform/tofu-modules/issues/590)) ([6da8e43](https://github.com/nullplatform/tofu-modules/commit/6da8e43c39b8f9989258a1c8d63f24a3211825d6))

## [7.10.0](https://github.com/nullplatform/tofu-modules/compare/v7.9.1...v7.10.0) (2026-09-16)


### Features

* accept on-premise clusters in base, agent and external_dns ([#588](https://github.com/nullplatform/tofu-modules/issues/588)) ([43ed69b](https://github.com/nullplatform/tofu-modules/commit/43ed69b42858604d25aa84a84262525b26e81774))

## [7.9.1](https://github.com/nullplatform/tofu-modules/compare/v7.9.0...v7.9.1) (2026-09-14)


### Bug Fixes

* deploy workloads into their own namespace, not the agent's ([#585](https://github.com/nullplatform/tofu-modules/issues/585)) ([b99b7d0](https://github.com/nullplatform/tofu-modules/commit/b99b7d0eeaa8369ed9f01b5e872e96e7e1f64183))

## [7.9.0](https://github.com/nullplatform/tofu-modules/compare/v7.8.1...v7.9.0) (2026-09-11)


### Features

* **agent:** default worker idleTTL to 30m so stale workers get reaped ([#580](https://github.com/nullplatform/tofu-modules/issues/580)) ([83aaefb](https://github.com/nullplatform/tofu-modules/commit/83aaefb24aaadf1f88b78147163eed7acf7b335b))

## [7.8.1](https://github.com/nullplatform/tofu-modules/compare/v7.8.0...v7.8.1) (2026-09-11)


### Bug Fixes

* **service_definition:** honrar dimensions del template y admitir la forma required ([#561](https://github.com/nullplatform/tofu-modules/issues/561)) ([33fa317](https://github.com/nullplatform/tofu-modules/commit/33fa317600c5028dcb0670208272d62a15a15687))

## [7.8.0](https://github.com/nullplatform/tofu-modules/compare/v7.7.0...v7.8.0) (2026-09-11)


### Features

* **eks:** pin the cluster addon versions with addon_versions ([#581](https://github.com/nullplatform/tofu-modules/issues/581)) ([ee87a05](https://github.com/nullplatform/tofu-modules/commit/ee87a051edc39fa6201a5723f66d7e31e165662b))

## [7.7.0](https://github.com/nullplatform/tofu-modules/compare/v7.6.0...v7.7.0) (2026-09-09)


### Features

* **agent:** publish the k8s scope env to every k8s worker and take cluster_name as input ([#578](https://github.com/nullplatform/tofu-modules/issues/578)) ([cd1fc41](https://github.com/nullplatform/tofu-modules/commit/cd1fc41141f148123089d262f5105bf126e0f63f))

## [7.6.0](https://github.com/nullplatform/tofu-modules/compare/v7.5.0...v7.6.0) (2026-09-08)


### Features

* **agent:** select the worker ingress stack with worker_ingress instead of three template paths ([#576](https://github.com/nullplatform/tofu-modules/issues/576)) ([1579cb5](https://github.com/nullplatform/tofu-modules/commit/1579cb593842619f76fc48bcd6e2a04e82e449ac))

## [7.5.0](https://github.com/nullplatform/tofu-modules/compare/v7.4.2...v7.5.0) (2026-09-08)


### Features

* **ci:** keep VERSIONS.md current in the release PR ([#572](https://github.com/nullplatform/tofu-modules/issues/572)) ([8491cc3](https://github.com/nullplatform/tofu-modules/commit/8491cc3c35be7c42dbdd1c72c17060eb9838c258))

## [7.4.2](https://github.com/nullplatform/tofu-modules/compare/v7.4.1...v7.4.2) (2026-09-07)


### Bug Fixes

* **base:** stop requiring a control plane image and an API key the chart no longer uses ([#567](https://github.com/nullplatform/tofu-modules/issues/567)) ([a0d6865](https://github.com/nullplatform/tofu-modules/commit/a0d68658c75fd062953320163030b3063707847c))

## [7.4.1](https://github.com/nullplatform/tofu-modules/compare/v7.4.0...v7.4.1) (2026-09-07)


### Bug Fixes

* **agent:** render the worker block with indent so long strings keep no newline ([#566](https://github.com/nullplatform/tofu-modules/issues/566)) ([1c838e5](https://github.com/nullplatform/tofu-modules/commit/1c838e5085aac0310ba8a98d0b0c5e5bed42898b))

## [7.4.0](https://github.com/nullplatform/tofu-modules/compare/v7.3.1...v7.4.0) (2026-09-07)


### Features

* **packages:** artifact lookup by tag and across visibility (provider 0.0.102) ([fa51676](https://github.com/nullplatform/tofu-modules/commit/fa5167646f60077975e7b88a72cc32173fd36b4b))
* **packages:** artifact lookup by tag and across visibility (provider 0.0.102) ([#568](https://github.com/nullplatform/tofu-modules/issues/568)) ([1a13ec9](https://github.com/nullplatform/tofu-modules/commit/1a13ec9f5d228ab91c51f09c2459d66a64abd36e))


### Bug Fixes

* restore the two tracked .terraform.lock.hcl files deleted by accident ([8e728a8](https://github.com/nullplatform/tofu-modules/commit/8e728a86292454da0325650a1d82152cecdaf2a8))

## [7.3.1](https://github.com/nullplatform/tofu-modules/compare/v7.3.0...v7.3.1) (2026-09-04)


### Bug Fixes

* **istio:** bump default Istio version to 1.30.4 ([#564](https://github.com/nullplatform/tofu-modules/issues/564)) ([4af4e9b](https://github.com/nullplatform/tofu-modules/commit/4af4e9be19ca54ebdb49f82440862882bbfa4a64))

## [7.3.0](https://github.com/nullplatform/tofu-modules/compare/v7.2.1...v7.3.0) (2026-09-04)


### Features

* **nullplatform:** cover Lambda@Edge associations and aws-parameter-store in the provider_config modules ([#562](https://github.com/nullplatform/tofu-modules/issues/562)) ([bdb03e0](https://github.com/nullplatform/tofu-modules/commit/bdb03e0955eee89c6d3551f2b6035e11da6dc49f))

## [7.2.1](https://github.com/nullplatform/tofu-modules/compare/v7.2.0...v7.2.1) (2026-09-03)


### Bug Fixes

* **docs:** correct VERSIONS.md's stale agent_repos_scope reference ([#559](https://github.com/nullplatform/tofu-modules/issues/559)) ([1d9da83](https://github.com/nullplatform/tofu-modules/commit/1d9da833b12806d806b0b7324adcbe1c86c28271))

## [7.2.0](https://github.com/nullplatform/tofu-modules/compare/v8.0.0...v7.2.0) (2026-09-03)


### Miscellaneous Chores

* force release version to 7.2.0 ([#556](https://github.com/nullplatform/tofu-modules/issues/556)) ([3abfc8c](https://github.com/nullplatform/tofu-modules/commit/3abfc8ce3b2649d7519e3dea3dc9da83af734a66))

## [8.0.0](https://github.com/nullplatform/tofu-modules/compare/v7.1.0...v8.0.0) (2026-09-03)


### ⚠ BREAKING CHANGES

* DNS_TYPE, DOMAIN, USE_ACCOUNT_SLUG, SERVICE_TEMPLATE, INITIAL_INGRESS_PATH, and BLUE_GREEN_INGRESS_PATH are no longer set on the agent pod's own env — only on the worker's. Callers relying on those keys being present in the agent pod's configuration.values must move that dependency to the worker.

### Miscellaneous Chores

* merge 6.x into main + worker-orchestrator support for services ([#554](https://github.com/nullplatform/tofu-modules/issues/554)) ([34238fd](https://github.com/nullplatform/tofu-modules/commit/34238fd257ee791fdc8e9f79842ed8d921505a1c))

## [6.22.1](https://github.com/nullplatform/tofu-modules/compare/v6.22.0...v6.22.1) (2026-09-01)


### Bug Fixes

* **base:** expose gateway_api_crd_ref, default to v1.3.0 for Istio 1.27 ([#544](https://github.com/nullplatform/tofu-modules/issues/544)) ([4bf8323](https://github.com/nullplatform/tofu-modules/commit/4bf8323b32716944411b745e2f15aae8da1a64d2))

## [6.22.0](https://github.com/nullplatform/tofu-modules/compare/v6.21.0...v6.22.0) (2026-09-01)


### Features

* **istio:** remove legacy istio-ingressgateway helm release ([#543](https://github.com/nullplatform/tofu-modules/issues/543)) ([957dbc4](https://github.com/nullplatform/tofu-modules/commit/957dbc4b7f9ed1346511f49042fd939143d3831f))

## [6.21.0](https://github.com/nullplatform/tofu-modules/compare/v6.20.0...v6.21.0) (2026-08-28)


### Features

* **api_key:** add base type ([#538](https://github.com/nullplatform/tofu-modules/issues/538)) ([272cbd0](https://github.com/nullplatform/tofu-modules/commit/272cbd08410dd78183363e1642c8a79478266cbd))

## [6.20.0](https://github.com/nullplatform/tofu-modules/compare/v6.19.1...v6.20.0) (2026-08-28)


### Features

* require an explicit version for everything the modules deploy ([#540](https://github.com/nullplatform/tofu-modules/issues/540)) ([868ad98](https://github.com/nullplatform/tofu-modules/commit/868ad989663aa15e4dbdea98fa940e668e4994c2))

## [6.19.1](https://github.com/nullplatform/tofu-modules/compare/v6.19.0...v6.19.1) (2026-08-21)


### Bug Fixes

* **base:** bump default nullplatform_base_helm_version to 2.44.0 ([#534](https://github.com/nullplatform/tofu-modules/issues/534)) ([a7e91b7](https://github.com/nullplatform/tofu-modules/commit/a7e91b7ad613da19de3a653c497152480e33f15d))

## [6.19.0](https://github.com/nullplatform/tofu-modules/compare/v6.18.0...v6.19.0) (2026-08-21)


### Features

* **external_dns:** add google provider support ([#532](https://github.com/nullplatform/tofu-modules/issues/532)) ([222ff52](https://github.com/nullplatform/tofu-modules/commit/222ff522601d3b4f5c85cc016e79981fa58cd5c4))

## [7.1.0](https://github.com/nullplatform/tofu-modules/compare/v7.0.3...v7.1.0) (2026-08-19)


### Features

* **service_definition:** package block (mirrors scope_definition + links) ([2a943ec](https://github.com/nullplatform/tofu-modules/commit/2a943ec30ed7230241fb756b9e7cdb58824148ce))
* **service_definition:** package block (mirrors scope_definition + links) ([#530](https://github.com/nullplatform/tofu-modules/issues/530)) ([16aaed3](https://github.com/nullplatform/tofu-modules/commit/16aaed31c1f0507406739477e2857a3d4ad210f4))


### Bug Fixes

* **service_definition:** pin default (use_default_actions) actions into the package BOM ([c1493b5](https://github.com/nullplatform/tofu-modules/commit/c1493b5a1024094606a4a67cd6c05d5812daab90))

## [6.18.0](https://github.com/nullplatform/tofu-modules/compare/v6.17.0...v6.18.0) (2026-08-19)


### Features

* **istio:** expose istio_ingressgateway_replicas to guarantee HA for node drains ([#379](https://github.com/nullplatform/tofu-modules/issues/379)) ([058986c](https://github.com/nullplatform/tofu-modules/commit/058986c7c5aaf8a998bd25bcf021fc40c2fd0dce))

## [6.17.0](https://github.com/nullplatform/tofu-modules/compare/v6.16.1...v6.17.0) (2026-08-19)


### Features

* **base:** make logs controller and control plane agent image tags configurable ([#527](https://github.com/nullplatform/tofu-modules/issues/527)) ([1c892a5](https://github.com/nullplatform/tofu-modules/commit/1c892a566950b81a9201dc0d89e1c091dbbd6eb6))

## [6.16.1](https://github.com/nullplatform/tofu-modules/compare/v6.16.0...v6.16.1) (2026-08-14)


### Bug Fixes

* **gcp/security:** resolve the subnetwork in its own project and region ([#520](https://github.com/nullplatform/tofu-modules/issues/520)) ([0b8f322](https://github.com/nullplatform/tofu-modules/commit/0b8f322f600de9e80630bd09764a421cc5249c20))

## [6.16.0](https://github.com/nullplatform/tofu-modules/compare/v6.15.0...v6.16.0) (2026-08-14)


### Features

* **gcp/backend:** add GCS terraform state bucket module ([#511](https://github.com/nullplatform/tofu-modules/issues/511)) ([9355c6e](https://github.com/nullplatform/tofu-modules/commit/9355c6e4fcb6cb38be04f01fea264a54f7ac3c9c))

## [6.15.0](https://github.com/nullplatform/tofu-modules/compare/v6.14.0...v6.15.0) (2026-08-14)


### Features

* **gcp/artifact-registry:** optional static service account key ([#514](https://github.com/nullplatform/tofu-modules/issues/514)) ([aaa9674](https://github.com/nullplatform/tofu-modules/commit/aaa96740639412dccc74b4dce56ca55f03511de5))

## [6.14.0](https://github.com/nullplatform/tofu-modules/compare/v6.13.1...v6.14.0) (2026-08-14)


### Features

* **nullplatform/agent:** require ingress templates for non-aws clouds ([#515](https://github.com/nullplatform/tofu-modules/issues/515)) ([fbb4198](https://github.com/nullplatform/tofu-modules/commit/fbb4198d33b1da084e033e7b371d35d9509c6ed9))

## [6.13.1](https://github.com/nullplatform/tofu-modules/compare/v6.13.0...v6.13.1) (2026-08-14)


### Bug Fixes

* **gcp/security:** handle full resource path in cluster subnetwork lookup ([#512](https://github.com/nullplatform/tofu-modules/issues/512)) ([e790af4](https://github.com/nullplatform/tofu-modules/commit/e790af437e4358a1e1254f00c3dba226fbc51b31))

## [6.13.0](https://github.com/nullplatform/tofu-modules/compare/v6.12.0...v6.13.0) (2026-08-13)


### Features

* **aks:** support disabling local accounts with an Entra ID authorization path ([#461](https://github.com/nullplatform/tofu-modules/issues/461)) ([3e3c412](https://github.com/nullplatform/tofu-modules/commit/3e3c412b5a996241da6a904f9e86b3faf51c6487))

## [6.12.0](https://github.com/nullplatform/tofu-modules/compare/v6.11.3...v6.12.0) (2026-08-12)


### Features

* **eks:** add traffic_manager_port variable ([#509](https://github.com/nullplatform/tofu-modules/issues/509)) ([b2165b2](https://github.com/nullplatform/tofu-modules/commit/b2165b2e0cdd922922b4eb029c9f69512c8d0e62))

## [7.0.3](https://github.com/nullplatform/tofu-modules/compare/v7.0.2...v7.0.3) (2026-08-11)


### Bug Fixes

* **ci:** correct release-please target-branch resolution for the dual release line scheme ([#504](https://github.com/nullplatform/tofu-modules/issues/504)) ([e09ff45](https://github.com/nullplatform/tofu-modules/commit/e09ff45fc88bdf88556ef8ab864077f63446a972))

## [7.0.2](https://github.com/nullplatform/tofu-modules/compare/v7.0.1...v7.0.2) (2026-08-11)


### Bug Fixes

* **azure:** make the internal gateway LB subnet configurable and grantable ([#494](https://github.com/nullplatform/tofu-modules/issues/494)) ([38df735](https://github.com/nullplatform/tofu-modules/commit/38df735aa04122c5a2aae6eef369771b9905b6cb))

## [7.0.1](https://github.com/nullplatform/tofu-modules/compare/v7.0.0...v7.0.1) (2026-08-11)


### Bug Fixes

* **azure/aks_route_table:** stable trigger instead of timestamp() ([#474](https://github.com/nullplatform/tofu-modules/issues/474)) ([#493](https://github.com/nullplatform/tofu-modules/issues/493)) ([dad52fa](https://github.com/nullplatform/tofu-modules/commit/dad52fad010915756586d05c1915b4d5bc1d1adf))

## [6.11.3](https://github.com/nullplatform/tofu-modules/compare/v6.11.2...v6.11.3) (2026-08-11)


### Bug Fixes

* **azure/aks_route_table:** stable trigger instead of timestamp() ([#474](https://github.com/nullplatform/tofu-modules/issues/474)) ([#493](https://github.com/nullplatform/tofu-modules/issues/493)) ([8d07ed2](https://github.com/nullplatform/tofu-modules/commit/8d07ed22635586a4e30baec79fcbbe994b78ddf3))
* **azure:** make the internal gateway LB subnet configurable and grantable ([#494](https://github.com/nullplatform/tofu-modules/issues/494)) ([36f4540](https://github.com/nullplatform/tofu-modules/commit/36f45406a7bde29126939739a19f7a9139f2d31a))
* **ci:** correct release-please target-branch resolution for the dual release line scheme ([#504](https://github.com/nullplatform/tofu-modules/issues/504)) ([895385e](https://github.com/nullplatform/tofu-modules/commit/895385ee0c76802b1773d07cf80ba5420d766ddf))

## [7.0.0](https://github.com/nullplatform/tofu-modules/compare/v6.11.2...v7.0.0) (2026-08-10)


### ⚠ BREAKING CHANGES

* **scope_configuration:** target the aws-lambda scope configuration ([#491](https://github.com/nullplatform/tofu-modules/issues/491))

### Bug Fixes

* **scope_configuration:** target the aws-lambda scope configuration ([#491](https://github.com/nullplatform/tofu-modules/issues/491)) ([ab61fc6](https://github.com/nullplatform/tofu-modules/commit/ab61fc60346bad27ad6bd174c49370f09f739555))

## [6.11.2](https://github.com/nullplatform/tofu-modules/compare/v6.11.1...v6.11.2) (2026-08-07)


### Bug Fixes

* **azure/aks:** make node pools HA-capable (zones + counts) ([#473](https://github.com/nullplatform/tofu-modules/issues/473)) ([dc453bf](https://github.com/nullplatform/tofu-modules/commit/dc453bfa7b9d85e6b851ea0704175d6600acb3bd))

## [6.11.1](https://github.com/nullplatform/tofu-modules/compare/v6.11.0...v6.11.1) (2026-08-07)


### Bug Fixes

* **docs:** bump usage example ref to current release tag ([b685c35](https://github.com/nullplatform/tofu-modules/commit/b685c35369d0a98f2d0e23fe7a216da822184ed3))
* **docs:** bump usage example ref to current release tag ([#486](https://github.com/nullplatform/tofu-modules/issues/486)) ([6feea3d](https://github.com/nullplatform/tofu-modules/commit/6feea3d238d3428a5847f3893c1183f03856e554))

## [6.11.0](https://github.com/nullplatform/tofu-modules/compare/v6.10.0...v6.11.0) (2026-08-07)


### Features

* **agent:** worker orchestration passthrough + chart 2.37.0 ([#478](https://github.com/nullplatform/tofu-modules/issues/478)) ([6758a95](https://github.com/nullplatform/tofu-modules/commit/6758a9566e9e0623dec4d91172e8793ed8234c68))
* **service_definition:** allow pinning specs to a tag or commit SHA ([#470](https://github.com/nullplatform/tofu-modules/issues/470)) ([15b6d47](https://github.com/nullplatform/tofu-modules/commit/15b6d473375031b31f7c8b17049e315bef4fc879))


### Bug Fixes

* **azure/vnet:** let a subnet declare its route table ([#475](https://github.com/nullplatform/tofu-modules/issues/475)) ([d2a5faf](https://github.com/nullplatform/tofu-modules/commit/d2a5faf83e8f3297503f961e30a0a3d5b60ae015))
* **docs:** update usage example to a current release tag ([a167934](https://github.com/nullplatform/tofu-modules/commit/a167934eaa22e97d3a704c1cb1f00ffe731d8ca3))
* **docs:** update usage example to a current release tag ([#484](https://github.com/nullplatform/tofu-modules/issues/484)) ([ed6f5b0](https://github.com/nullplatform/tofu-modules/commit/ed6f5b06a907ef538c3cb44cb1614e9474414de9))
* **nullplatform:** fail template fetches that do not return 200 ([#482](https://github.com/nullplatform/tofu-modules/issues/482)) ([c47b78b](https://github.com/nullplatform/tofu-modules/commit/c47b78bcf1c46f40304208637d50b3eb81577844))

## [6.10.0](https://github.com/nullplatform/tofu-modules/compare/v6.9.0...v6.10.0) (2026-08-07)


### Features

* **service_definition:** forward link spec fields from the template ([#477](https://github.com/nullplatform/tofu-modules/issues/477)) ([2994e6b](https://github.com/nullplatform/tofu-modules/commit/2994e6b67a81d00aba769dc7951155cf762e4253))


### Bug Fixes

* **ci:** compare release PR author against REST-style bot login ([4e00860](https://github.com/nullplatform/tofu-modules/commit/4e008609e2e8f674d647ae16158a8d5d3807ad67))
* **ci:** compare release PR author against REST-style bot login ([#481](https://github.com/nullplatform/tofu-modules/issues/481)) ([75a16ea](https://github.com/nullplatform/tofu-modules/commit/75a16ea5d6ab3fefb3955ecbf9a66adb91f70d81))
* **ci:** trigger release PR auto-merge via workflow_run instead of pull_request ([e7eff48](https://github.com/nullplatform/tofu-modules/commit/e7eff48c66daacfa73594bd7a465c7403f5cfe6b))
* **ci:** trigger release PR auto-merge via workflow_run instead of pull_request ([#479](https://github.com/nullplatform/tofu-modules/issues/479)) ([80738de](https://github.com/nullplatform/tofu-modules/commit/80738de1b9b1deeaf44121546ce7f51ca4697028))
* **eks:** support an optional aws_profile for the kubernetes provider exec plugin ([#471](https://github.com/nullplatform/tofu-modules/issues/471)) ([ccb2f5f](https://github.com/nullplatform/tofu-modules/commit/ccb2f5f013221bd848a80a983064c4f46dcfc76d))

## [6.8.2](https://github.com/nullplatform/tofu-modules/compare/v6.8.1...v6.8.2) (2026-08-06)


### Bug Fixes

* **service_definition:** wire `icon` on action specifications ([#468](https://github.com/nullplatform/tofu-modules/issues/468)) ([ae2ac09](https://github.com/nullplatform/tofu-modules/commit/ae2ac092fddb13e000c86d88bf0df4fe6c92da83))

## [6.8.1](https://github.com/nullplatform/tofu-modules/compare/v6.8.0...v6.8.1) (2026-08-04)


### Bug Fixes

* **code_repository:** align bitbucket config with the current specification ([#463](https://github.com/nullplatform/tofu-modules/issues/463)) ([402c4df](https://github.com/nullplatform/tofu-modules/commit/402c4dfd91eb61b8e0c995559fef81159704fddb))

## [6.8.0](https://github.com/nullplatform/tofu-modules/compare/v6.7.2...v6.8.0) (2026-08-03)


### Features

* **scope_definition:** read action list from service spec by default ([#458](https://github.com/nullplatform/tofu-modules/issues/458)) ([3695dbe](https://github.com/nullplatform/tofu-modules/commit/3695dbedc8966a0c032a0fdbcd271a760d73016a))

## [6.7.2](https://github.com/nullplatform/tofu-modules/compare/v6.7.1...v6.7.2) (2026-07-30)


### Bug Fixes

* allow gateway egress to additional VPC CIDR blocks ([#452](https://github.com/nullplatform/tofu-modules/issues/452)) ([c6a9f3a](https://github.com/nullplatform/tofu-modules/commit/c6a9f3a0567825a4c130766b4034c582d31d7151))
* use pull_request trigger with per-PR concurrency instead of workflow_run ([#455](https://github.com/nullplatform/tofu-modules/issues/455)) ([6475fb6](https://github.com/nullplatform/tofu-modules/commit/6475fb682b7d8fa0a80c2e0363a14edbfe312225))

## [6.7.1](https://github.com/nullplatform/tofu-modules/compare/v6.7.0...v6.7.1) (2026-07-28)


### Bug Fixes

* **azure/aks:** make ACR attach plan-stable for greenfield applies ([#448](https://github.com/nullplatform/tofu-modules/issues/448)) ([92b29f8](https://github.com/nullplatform/tofu-modules/commit/92b29f8fb93a3bd85c633851efa08f3e2422698f))

## [6.7.0](https://github.com/nullplatform/tofu-modules/compare/v6.6.0...v6.7.0) (2026-07-23)


### Features

* add Bitbucket support to code_repository and service_definition modules ([#445](https://github.com/nullplatform/tofu-modules/issues/445)) ([2b680b9](https://github.com/nullplatform/tofu-modules/commit/2b680b952238a304f9c15cba82c5e9fa25180d12))

## [6.6.0](https://github.com/nullplatform/tofu-modules/compare/v6.5.0...v6.6.0) (2026-07-16)


### Features

* **iam:** add cloudwatch IAM module for the logs controller ([#443](https://github.com/nullplatform/tofu-modules/issues/443)) ([35b3b33](https://github.com/nullplatform/tofu-modules/commit/35b3b330ed24d6327132e113dfbeb9a1f831ea4f))

## [6.5.0](https://github.com/nullplatform/tofu-modules/compare/v6.4.0...v6.5.0) (2026-07-16)


### Features

* **base:** pass cloudwatch service account annotations for IRSA support ([#441](https://github.com/nullplatform/tofu-modules/issues/441)) ([65f0598](https://github.com/nullplatform/tofu-modules/commit/65f059813fd41205b456063e7aaf956a80bf3b4d))

## [6.4.0](https://github.com/nullplatform/tofu-modules/compare/v6.3.1...v6.4.0) (2026-07-15)


### Features

* **agent_association:** add configurable description input for notification channels ([#439](https://github.com/nullplatform/tofu-modules/issues/439)) ([7663877](https://github.com/nullplatform/tofu-modules/commit/7663877bad9fcbf95162e7ecf8f816722cd6944d))


### Bug Fixes

* **scope_definition:** remove ignore_changes masking a redundant depends_on drift bug ([#438](https://github.com/nullplatform/tofu-modules/issues/438)) ([2a715b6](https://github.com/nullplatform/tofu-modules/commit/2a715b6ecc39001e6b1dff6511019e2bea46d140))

## [6.3.1](https://github.com/nullplatform/tofu-modules/compare/v6.3.0...v6.3.1) (2026-07-14)


### Bug Fixes

* **parameter_storage_definition:** derive slug output from the created resource ([#436](https://github.com/nullplatform/tofu-modules/issues/436)) ([d27b92a](https://github.com/nullplatform/tofu-modules/commit/d27b92ae2f9ad56a14815494e76d62707abcbf39))

## [6.3.0](https://github.com/nullplatform/tofu-modules/compare/v6.2.2...v6.3.0) (2026-07-13)


### Features

* **cloud/aws/vpc:** optional load_balancer input for networking config ([#433](https://github.com/nullplatform/tofu-modules/issues/433)) ([de919ea](https://github.com/nullplatform/tofu-modules/commit/de919eac95ad92583165e9f25c6659b1cc246de3))

## [6.2.2](https://github.com/nullplatform/tofu-modules/compare/v6.2.1...v6.2.2) (2026-07-08)


### Bug Fixes

* use printf over echo to preserve backslashes in rendered templates ([#431](https://github.com/nullplatform/tofu-modules/issues/431)) ([7d62a2d](https://github.com/nullplatform/tofu-modules/commit/7d62a2ded96faf060ce1259d0aeaad75a05ee58c))

## [6.2.1](https://github.com/nullplatform/tofu-modules/compare/v6.2.0...v6.2.1) (2026-07-06)


### Bug Fixes

* **commons/external_dns:** use only the crd source, drop unused gateway-httproute ([#423](https://github.com/nullplatform/tofu-modules/issues/423)) ([a33103c](https://github.com/nullplatform/tofu-modules/commit/a33103cd4e09f160e44a9576ab9486a7bff4e676))

## [6.2.0](https://github.com/nullplatform/tofu-modules/compare/v6.1.0...v6.2.0) (2026-07-06)


### Features

* **parameter_storage:** add definition, configuration and agent association modules ([#428](https://github.com/nullplatform/tofu-modules/issues/428)) ([3f6a5c7](https://github.com/nullplatform/tofu-modules/commit/3f6a5c7b7d144477e31732a6695e10433faac15f))

## [6.1.0](https://github.com/nullplatform/tofu-modules/compare/v6.0.0...v6.1.0) (2026-07-03)


### Features

* **iam/s3:** release renamed s3 module (formerly s3-assets) ([#425](https://github.com/nullplatform/tofu-modules/issues/425)) ([687338e](https://github.com/nullplatform/tofu-modules/commit/687338e79510a4baca6ead2f8b22e0993b6af217))

## [6.0.0](https://github.com/nullplatform/tofu-modules/compare/v5.3.1...v6.0.0) (2026-07-01)


### ⚠ BREAKING CHANGES

* **iam/agent:** clusters that relied on the implicit permissions role must now pass it explicitly in assume_role_arns.

### Features

* **iam/agent:** require explicit assume_role_arns, drop implicit permissions role ([#421](https://github.com/nullplatform/tofu-modules/issues/421)) ([44b8fd6](https://github.com/nullplatform/tofu-modules/commit/44b8fd6d631c1fab3247383728a5d64efea5687f))

## [5.3.1](https://github.com/nullplatform/tofu-modules/compare/v5.3.0...v5.3.1) (2026-06-29)


### Bug Fixes

* move infrastructure/aws/iam/s3 to scopes-static-files requirements ([#419](https://github.com/nullplatform/tofu-modules/issues/419)) ([33d9b50](https://github.com/nullplatform/tofu-modules/commit/33d9b50a71917291ac66bc20a86a84c9b6f37722))

## [5.3.0](https://github.com/nullplatform/tofu-modules/compare/v5.2.0...v5.3.0) (2026-06-26)


### Features

* **iam:** add Pod Identity support to cert-manager and external-dns modules ([#409](https://github.com/nullplatform/tofu-modules/issues/409)) ([1f4e5ff](https://github.com/nullplatform/tofu-modules/commit/1f4e5ff1a37dea78c396dcf176a1c1db308f503b))

## [5.2.0](https://github.com/nullplatform/tofu-modules/compare/v5.1.0...v5.2.0) (2026-06-25)


### Features

* **cloud/aws:** make hosted_public_zone_id optional for private-only ([#408](https://github.com/nullplatform/tofu-modules/issues/408)) ([7f52d4b](https://github.com/nullplatform/tofu-modules/commit/7f52d4b9078543694d54d501a0ddb9188f2d26c3))

## [5.1.0](https://github.com/nullplatform/tofu-modules/compare/v5.1.0...v5.1.0) (2026-06-25)


### ⚠ BREAKING CHANGES

* **iam/agent:** the IRSA token no longer has Route53/EKS/ELB/AVP permissions directly. The agent must assume the permissions role (exposed via the nullplatform_agent_permissions_role_arn output) to use them.
* **iam:** infrastructure/aws/iam/ecr no longer creates the build workflow user, access key or group, and no longer outputs build_workflow_access_key_id / build_workflow_access_key_secret. Consumers must instantiate the new build-user module, pass its group_name to ecr (new required input build_workflow_group_name) and to s3-assets, take the build credentials from build-user outputs, and run a tofu state mv to preserve the existing user and access key (see infrastructure/aws/iam/build-user/README.md). The IAM group is renamed from ecr-managers to asset-publishers (recreated; does not rotate the user's keys).
* **dns,ingress,iam:** support disabling public-side resources ([#364](https://github.com/nullplatform/tofu-modules/issues/364))
* **nullplatform/dimension:** callers of `nullplatform/dimensions` must migrate to `nullplatform/dimension` and run a `terraform state mv` to preserve the existing dimension (resource labels changed from `environment` / `environment_value` to `this`). Migration steps are documented in the new module's README.
* **security,eks:** cluster_security_group_id and gateway_port variables removed from infrastructure/aws/security. Callers must replace those inputs with a separate module eks_gateway_rules call using infrastructure/aws/eks-gateway-rules.

### Features

* **613:** add support cert manager for oci ([#152](https://github.com/nullplatform/tofu-modules/issues/152)) ([1282171](https://github.com/nullplatform/tofu-modules/commit/12821712e781ae1b976feeafa6f29b4be0abb4c4))
* **account:** make repository_prefix and repository_provider optional ([#326](https://github.com/nullplatform/tofu-modules/issues/326)) ([a0a079a](https://github.com/nullplatform/tofu-modules/commit/a0a079a97fafbdfd5bb6d51cd271fdf191c30d91))
* add additional_policies variable to agent IAM module ([#233](https://github.com/nullplatform/tofu-modules/issues/233)) ([7762406](https://github.com/nullplatform/tofu-modules/commit/77624065a5686d00be0355db014a8dd738858a8c))
* add ebs and storage class for eks ([#298](https://github.com/nullplatform/tofu-modules/issues/298)) ([8c00ba3](https://github.com/nullplatform/tofu-modules/commit/8c00ba3b67a6ca1960a70c04c9108c5df2edd3f3))
* add eks_cluster_primary_security_group_id output ([#236](https://github.com/nullplatform/tofu-modules/issues/236)) ([46412f8](https://github.com/nullplatform/tofu-modules/commit/46412f809fac72cceeb8fd918435ef029cb4852e))
* add extra_envs variable to agent module ([#229](https://github.com/nullplatform/tofu-modules/issues/229)) ([996b24f](https://github.com/nullplatform/tofu-modules/commit/996b24fbdd044b5483387deff1b56ff0b7375520))
* add istio security groups ([#190](https://github.com/nullplatform/tofu-modules/issues/190)) ([5e06e8c](https://github.com/nullplatform/tofu-modules/commit/5e06e8c5c8737c89c3081e85c9445f123a3d3de3))
* add pre-configured api_key modules for agent, scope and service notifications ([d5d1d76](https://github.com/nullplatform/tofu-modules/commit/d5d1d7622cab8b8905ee6ddf89a39e25a3a103b5))
* add scope_configuration module ([#271](https://github.com/nullplatform/tofu-modules/issues/271)) ([a49e943](https://github.com/nullplatform/tofu-modules/commit/a49e943f0159e5b0808cd616f892252f32402183))
* **agent:** add config external-dns to aws config ([3d69436](https://github.com/nullplatform/tofu-modules/commit/3d694365764e92a23a0c1f2c2a076c644801d2d0))
* **agent:** add config external-dns to aws config ([#105](https://github.com/nullplatform/tofu-modules/issues/105)) ([1a828f9](https://github.com/nullplatform/tofu-modules/commit/1a828f97f671ea4dfcdf34bb49ee7e21ec5dac43))
* **agent:** IAM assume-role support + multi-instance parametrization ([#386](https://github.com/nullplatform/tofu-modules/issues/386)) ([b82df52](https://github.com/nullplatform/tofu-modules/commit/b82df529244fbf85aab52a23d748ea59c31fb11e))
* **agent:** move identical variables to global configuration ([2b78254](https://github.com/nullplatform/tofu-modules/commit/2b78254ab4d16251ac3d1c4504189b5ce3201841))
* aks acr integration ([#120](https://github.com/nullplatform/tofu-modules/issues/120)) ([e2237b6](https://github.com/nullplatform/tofu-modules/commit/e2237b608ee9ccfabb40582582ab0e664640e13a))
* **api-key:** add custom_grants support for multi-NRN grants ([#276](https://github.com/nullplatform/tofu-modules/issues/276)) ([ce70c59](https://github.com/nullplatform/tofu-modules/commit/ce70c59cec7aaa3f072a6c54d1e82f238df00928))
* **aws-backend:** make backend module compliant with OpenTofu S3 backend docs ([#238](https://github.com/nullplatform/tofu-modules/issues/238)) ([d494c20](https://github.com/nullplatform/tofu-modules/commit/d494c20153232076fbd7ad6978dd501938b18284))
* **aws-eks:** add private access to k8s API ([7d971ad](https://github.com/nullplatform/tofu-modules/commit/7d971adae341ae920b93d0d71a01705de364be90))
* **aws-vpc:** disable public ip to EC2 ([973f1bc](https://github.com/nullplatform/tofu-modules/commit/973f1bc600fba7b2aac7450604c3b48086674fe2))
* **azure/aks:** enforce workload identity — hardcode oidc_issuer_enabled ([#358](https://github.com/nullplatform/tofu-modules/issues/358)) ([e542032](https://github.com/nullplatform/tofu-modules/commit/e5420325565a3099ebab6add83e3a0db508defb7))
* **azure/cloud:** support passing authentication credentials as variables ([#381](https://github.com/nullplatform/tofu-modules/issues/381)) ([2313640](https://github.com/nullplatform/tofu-modules/commit/23136401e863b2d0cbad643a75a0ac6839de6dbc))
* **azure:** Add private DNS zone module ([813cad3](https://github.com/nullplatform/tofu-modules/commit/813cad3709d212cc3d78bab5000261f8afec2aa4))
* **azure:** Add private DNS zone module ([#90](https://github.com/nullplatform/tofu-modules/issues/90)) ([5d4399e](https://github.com/nullplatform/tofu-modules/commit/5d4399ea5f1823cc5d96c1075083b74d426b4ff1))
* **azure:** AKS routing infra — aks_route_table module, vnet drift fix, security improvements ([#360](https://github.com/nullplatform/tofu-modules/issues/360)) ([15c2372](https://github.com/nullplatform/tofu-modules/commit/15c2372bb7b9820834e31ad1517d5e624d5a37dd))
* **azure:** unify variable names and update module conventions ([41d4f3b](https://github.com/nullplatform/tofu-modules/commit/41d4f3b36ef6d6e072358321b41884139c0ed82b))
* **azure:** unify variable names and update module conventions ([#162](https://github.com/nullplatform/tofu-modules/issues/162)) ([d8bccf1](https://github.com/nullplatform/tofu-modules/commit/d8bccf17878008538978d2127e678364f988ff34))
* **backend:** add optional KMS encryption and IAM bucket policy ([#246](https://github.com/nullplatform/tofu-modules/issues/246)) ([1af61bd](https://github.com/nullplatform/tofu-modules/commit/1af61bd8f2c47c70d0261184d91648c31d9103a8))
* **base:** add gateway_public_azure_load_balancer_subnet ([#403](https://github.com/nullplatform/tofu-modules/issues/403)) ([b9b6f5e](https://github.com/nullplatform/tofu-modules/commit/b9b6f5e8b769623d981594064461bfaff963d30c))
* **base:** add gateway_public_load_balancer_type and fix public gateway name ([#392](https://github.com/nullplatform/tofu-modules/issues/392)) ([116fc70](https://github.com/nullplatform/tofu-modules/commit/116fc708441a9c312ede558f5825f639db14caed))
* **base:** security and nrn tags ([#160](https://github.com/nullplatform/tofu-modules/issues/160)) ([2ad4b2f](https://github.com/nullplatform/tofu-modules/commit/2ad4b2f9227b89032d5a2259a513a3a75a14014f))
* **cert-manager:** add aws support ([858e346](https://github.com/nullplatform/tofu-modules/commit/858e3464fa74de5f64e67fcfe60bf5c6199cb177))
* **cert-manager:** add Azure Workload Identity support ([#272](https://github.com/nullplatform/tofu-modules/issues/272)) ([800249c](https://github.com/nullplatform/tofu-modules/commit/800249caad39e4728d293cd70ecf612b3a1c8cc5))
* **chart:** new version of charts ([#122](https://github.com/nullplatform/tofu-modules/issues/122)) ([83a8b39](https://github.com/nullplatform/tofu-modules/commit/83a8b399b836ca053fe8fc7b8689d1c198cd4e32))
* **ci:** enable AI readme generator workflow ([#203](https://github.com/nullplatform/tofu-modules/issues/203)) ([5ed8c84](https://github.com/nullplatform/tofu-modules/commit/5ed8c8492cc0825a4b8094b63f35e795da37f833))
* **ci:** integrate AI readme generation into Release Please workflow ([#209](https://github.com/nullplatform/tofu-modules/issues/209)) ([5ea8de5](https://github.com/nullplatform/tofu-modules/commit/5ea8de5726e89330ac4141e94726740fc0f76224))
* **cloud-dns:** DNSSEC enabled by default for public zones ([#393](https://github.com/nullplatform/tofu-modules/issues/393)) ([c2e606d](https://github.com/nullplatform/tofu-modules/commit/c2e606d4d52bb49d5c73de03fd32dfeffe16e5b9))
* **commons/azure:** Workload Identity for cert-manager and external-dns, with Service Principal fallback ([#361](https://github.com/nullplatform/tofu-modules/issues/361)) ([f11896e](https://github.com/nullplatform/tofu-modules/commit/f11896e3314e4661134a89002e5caaa1b1ff248f))
* container orchestration ([#216](https://github.com/nullplatform/tofu-modules/issues/216)) ([1a87622](https://github.com/nullplatform/tofu-modules/commit/1a8762245f86762aec6fc300297170cf454e9190))
* **customers-aws-image:** update readme ([f367a8f](https://github.com/nullplatform/tofu-modules/commit/f367a8f4e6cc303958e02d76c6ff1197b05d919e))
* **dns,ingress,iam:** support disabling public-side resources ([#364](https://github.com/nullplatform/tofu-modules/issues/364)) ([872efa1](https://github.com/nullplatform/tofu-modules/commit/872efa17520793e6369c670d3f6cf1ea5de4cff7))
* do not require org nrn ([#261](https://github.com/nullplatform/tofu-modules/issues/261)) ([25d5a5b](https://github.com/nullplatform/tofu-modules/commit/25d5a5befe31ca27dcc86d2000281e339e44adbc))
* **ecr:** migrate IAM to infrastructure/aws/iam/ecr module ([#372](https://github.com/nullplatform/tofu-modules/issues/372)) ([faa35b8](https://github.com/nullplatform/tofu-modules/commit/faa35b8fb48aa32ca829e878be4bd0c21db4f1a2))
* edit readme ([#222](https://github.com/nullplatform/tofu-modules/issues/222)) ([4f94816](https://github.com/nullplatform/tofu-modules/commit/4f94816cb9bdbbe86b14ef8709e39f59ac34f8c2))
* eks version ([#270](https://github.com/nullplatform/tofu-modules/issues/270)) ([8bf801e](https://github.com/nullplatform/tofu-modules/commit/8bf801e2edaee0e0c6b3ed70197342831b192623))
* **eks:** expose ami_release_version and use_latest_ami_release_version ([#334](https://github.com/nullplatform/tofu-modules/issues/334)) ([1d88c1e](https://github.com/nullplatform/tofu-modules/commit/1d88c1e2b9197b1e893d2cc394ead7707b2ce3bf))
* **eks:** expose control plane logging configuration ([#242](https://github.com/nullplatform/tofu-modules/issues/242)) ([322d3f6](https://github.com/nullplatform/tofu-modules/commit/322d3f626354bd285687141c43c8883b97fe4d49))
* **esternal-dns:** resolve conflicts ([4f71b63](https://github.com/nullplatform/tofu-modules/commit/4f71b6359456c3c4e201deec7aed30c6b72092bd))
* **external_dns:** add label_filter support for Route53 provider ([#371](https://github.com/nullplatform/tofu-modules/issues/371)) ([0827191](https://github.com/nullplatform/tofu-modules/commit/082719174c164425d7063fc26edfba546724fdfd))
* **external_dns:** support azure-private-dns provider ([#369](https://github.com/nullplatform/tofu-modules/issues/369)) ([3a0ebf5](https://github.com/nullplatform/tofu-modules/commit/3a0ebf5c13baf7efc6c800266073db88c9436ee0))
* **externaldns:** support multi external dns ([#97](https://github.com/nullplatform/tofu-modules/issues/97)) ([3ddbd8e](https://github.com/nullplatform/tofu-modules/commit/3ddbd8ebf152722be693539493229a6f6098a27c))
* **gcp:** unify variable names and rename modules for consistency ([3a619f8](https://github.com/nullplatform/tofu-modules/commit/3a619f8a096e01f295b83d63bed3294b07c04fc8))
* **iam/agent:** split agent role into agent + permissions roles ([#397](https://github.com/nullplatform/tofu-modules/issues/397)) ([9df28f5](https://github.com/nullplatform/tofu-modules/commit/9df28f53ae726a251eb7ed937b88dd1057452672))
* **iam:** separate build workflow user from asset repositories + add S3 asset support ([#402](https://github.com/nullplatform/tofu-modules/issues/402)) ([9ae9e09](https://github.com/nullplatform/tofu-modules/commit/9ae9e095e5090d08508b97e6ec4da1a1b7e2ab6a))
* **identity-access-control:** add cloud-agnostic provider config module ([#387](https://github.com/nullplatform/tofu-modules/issues/387)) ([ddcc212](https://github.com/nullplatform/tofu-modules/commit/ddcc2124376dae7ebe11236f79eba74c505f5442))
* **infra:** add v1 to namespace external dns ([ae35596](https://github.com/nullplatform/tofu-modules/commit/ae3559643f72bd3f8f188dfc215e449fae70d813))
* **infrastructure/aws/eks:** expose encryption_config (backward-compatible) ([#324](https://github.com/nullplatform/tofu-modules/issues/324)) ([f3294d6](https://github.com/nullplatform/tofu-modules/commit/f3294d69eb202bc13e9ad2889f45166370c2d550))
* introduce api_key module for unified API key management  ([#155](https://github.com/nullplatform/tofu-modules/issues/155)) ([aded8a6](https://github.com/nullplatform/tofu-modules/commit/aded8a6b048590d2427f8072e419edd91af83064))
* **istio:** expose istiod_replicas to guarantee HA for node drains ([#292](https://github.com/nullplatform/tofu-modules/issues/292)) ([05a081f](https://github.com/nullplatform/tofu-modules/commit/05a081f7e175b42280ffe40aa108a90281482857))
* **nullplatform-base:** update version ([a872b6f](https://github.com/nullplatform/tofu-modules/commit/a872b6f5e3875b6988b2b432065b7ce819644555))
* **nullplatform/asset/ecr:** add configurable cross-account pull policy ([#330](https://github.com/nullplatform/tofu-modules/issues/330)) ([6f4392f](https://github.com/nullplatform/tofu-modules/commit/6f4392f2761561567f6df5024b81815b110fe5ad))
* **nullplatform/asset/ecr:** add ecr:SetRepositoryPolicy to manager policy ([#307](https://github.com/nullplatform/tofu-modules/issues/307)) ([a0520b5](https://github.com/nullplatform/tofu-modules/commit/a0520b574b7fede83ea4bc98f067fa3db32b17d9))
* **nullplatform/base:** add per-provider log/metrics split and applicationLogs toggle ([#362](https://github.com/nullplatform/tofu-modules/issues/362)) ([b6fb844](https://github.com/nullplatform/tofu-modules/commit/b6fb84460882de589f6945bddc295b750e416397))
* **nullplatform/cloud/aws/vpc:** implement aws-networking-configuration provider config ([#255](https://github.com/nullplatform/tofu-modules/issues/255)) ([3c3439b](https://github.com/nullplatform/tofu-modules/commit/3c3439b5ddde154636b696404169d0a0117e3262))
* **nullplatform/scope_definition:** add extra_visible_to_nrns for org-wide sharing ([#304](https://github.com/nullplatform/tofu-modules/issues/304)) ([b52d0f0](https://github.com/nullplatform/tofu-modules/commit/b52d0f0139f8877262ea4fee3475239a93dd1bc3))
* **nullplatform/scope_definition:** expose scope_configuration_name_override (backward-compatible) ([#328](https://github.com/nullplatform/tofu-modules/issues/328)) ([8ef0b0e](https://github.com/nullplatform/tofu-modules/commit/8ef0b0ef85a038fbf374d1ec959d7227b78e6c50))
* OCI security list auto-management and namespace race condition fix ([#197](https://github.com/nullplatform/tofu-modules/issues/197)) ([3d2a723](https://github.com/nullplatform/tofu-modules/commit/3d2a723cce84718f9e23c140fbad8b26855f00e5))
* oci test ([#213](https://github.com/nullplatform/tofu-modules/issues/213)) ([33594c7](https://github.com/nullplatform/tofu-modules/commit/33594c7ffcb07f79ecc914bbbd482bedde9dae08))
* **oci:** add support for oci ([#146](https://github.com/nullplatform/tofu-modules/issues/146)) ([ffaa72d](https://github.com/nullplatform/tofu-modules/commit/ffaa72d6d529ef168a422b7a4242a80a56920104))
* **oci:** cloud provider ([#175](https://github.com/nullplatform/tofu-modules/issues/175)) ([bcdc2b5](https://github.com/nullplatform/tofu-modules/commit/bcdc2b55818859d660c5694a4bc20c051b9e6563))
* **provider:** add support for azure devops ([#133](https://github.com/nullplatform/tofu-modules/issues/133)) ([e0125d9](https://github.com/nullplatform/tofu-modules/commit/e0125d921a288f866623661caf30d95be592e77d))
* rename route53 to dns and add diagnose actions to scope definition ([#215](https://github.com/nullplatform/tofu-modules/issues/215)) ([a40c98b](https://github.com/nullplatform/tofu-modules/commit/a40c98b9d3a092cc6eb132b770edf11c3f225118))
* **scope_configuration:** support icon ([#348](https://github.com/nullplatform/tofu-modules/issues/348)) ([a4db9cf](https://github.com/nullplatform/tofu-modules/commit/a4db9cfa33c2dbe85d64dc2a3e77ddebaf9027a4))
* **scope-definition-agent-association:** add extra_filters support ([#353](https://github.com/nullplatform/tofu-modules/issues/353)) ([0b0191f](https://github.com/nullplatform/tofu-modules/commit/0b0191f1c326049afec456d3741292f0d2aed51b))
* **scope-definition:** add description field to nullplatform_service_specification ([#273](https://github.com/nullplatform/tofu-modules/issues/273)) ([f9ee6ea](https://github.com/nullplatform/tofu-modules/commit/f9ee6ea670260874899aa0620eaf0ef19fb04389))
* **scope-definition:** add optional scope configuration support ([#254](https://github.com/nullplatform/tofu-modules/issues/254)) ([b585706](https://github.com/nullplatform/tofu-modules/commit/b585706f43007d0467d9ab2f3fac7976283d6ca8))
* **scope:** parameterize repository values ([#110](https://github.com/nullplatform/tofu-modules/issues/110)) ([297c1a3](https://github.com/nullplatform/tofu-modules/commit/297c1a3ed788faf13cc9ef76c9480ad2227db9dc))
* **security,eks:** extract gateway SG rules into dedicated eks-gateway-rules module ([#314](https://github.com/nullplatform/tofu-modules/issues/314)) ([bb5a1dd](https://github.com/nullplatform/tofu-modules/commit/bb5a1ddd232fcc4fdc49cabe2ed2506d3814f3c1))
* service definition and service association channel ([#121](https://github.com/nullplatform/tofu-modules/issues/121)) ([44e6a8e](https://github.com/nullplatform/tofu-modules/commit/44e6a8e35bf3ed9cf42b0cd090eae215e62ff71a))
* **service-definition:** add local filesystem provider for spec loading ([#278](https://github.com/nullplatform/tofu-modules/issues/278)) ([f24d7c9](https://github.com/nullplatform/tofu-modules/commit/f24d7c93be4415d9fd38bb8975fed08fcf538ee0))
* **service:** add support to gitlab ([#249](https://github.com/nullplatform/tofu-modules/issues/249)) ([1d41de6](https://github.com/nullplatform/tofu-modules/commit/1d41de6c312008f82a77bc51b4d27962d9c825d0))
* support to different cni of oke ([#250](https://github.com/nullplatform/tofu-modules/issues/250)) ([9905b57](https://github.com/nullplatform/tofu-modules/commit/9905b57ab87ba05dc8ba2f7980eea337d36885db))
* **tofu:** run fmt ([371342b](https://github.com/nullplatform/tofu-modules/commit/371342bf77151e4f5c70e4e3a3a27c605af16454))
* update nullplatform provider to &gt;= 0.0.86 across all modules ([#322](https://github.com/nullplatform/tofu-modules/issues/322)) ([6b5e5ce](https://github.com/nullplatform/tofu-modules/commit/6b5e5ce1649721eb7010903d2229004d0225f97f))
* **vpc:** export security group IDs as output ([#258](https://github.com/nullplatform/tofu-modules/issues/258)) ([7509399](https://github.com/nullplatform/tofu-modules/commit/750939944c9c13b2e4e6447587173e10a86d5f27))


### Bug Fixes

* **acm:** fix logic ([cafffea](https://github.com/nullplatform/tofu-modules/commit/cafffea8c62d26716da2ad70564ccffc01c2f428))
* actions ([#227](https://github.com/nullplatform/tofu-modules/issues/227)) ([1bff3ae](https://github.com/nullplatform/tofu-modules/commit/1bff3ae87930036fbbceee00a3918f362846ece1))
* add disclaimer for registration_enabled usage ([ac1fd0a](https://github.com/nullplatform/tofu-modules/commit/ac1fd0a60b373656a922e5836a8f38fb5986e807))
* add missing description and type fields to module variables ([#268](https://github.com/nullplatform/tofu-modules/issues/268)) ([36faf96](https://github.com/nullplatform/tofu-modules/commit/36faf96018e4ce5fc618761fc1b41e55f0537754))
* add push release-please ([#225](https://github.com/nullplatform/tofu-modules/issues/225)) ([1803560](https://github.com/nullplatform/tofu-modules/commit/1803560f13001b309fe0a04e77a28da1cd8d0fbe))
* add terraform-docs step to release PR generation flow ([#262](https://github.com/nullplatform/tofu-modules/issues/262)) ([5a35267](https://github.com/nullplatform/tofu-modules/commit/5a35267bf7c503b8a73c83ab1d3d2ac7904f1d6c))
* add validation for virtual_network_links ([76438d0](https://github.com/nullplatform/tofu-modules/commit/76438d08e1160f3d18e292f5bfa2c35ac7a3283e))
* **agent:** add permission to verifiedpermissions ([7d2c50c](https://github.com/nullplatform/tofu-modules/commit/7d2c50cbf2afcbd16724723e3cb12e235af7ea11))
* **agent:** add permission to verifiedpermissions ([#145](https://github.com/nullplatform/tofu-modules/issues/145)) ([369012e](https://github.com/nullplatform/tofu-modules/commit/369012e79199a5f70d696a5f2dc082ed76d208b4))
* **agent:** move cross-variable validations to lifecycle preconditions ([#341](https://github.com/nullplatform/tofu-modules/issues/341)) ([799f26c](https://github.com/nullplatform/tofu-modules/commit/799f26cd80c319468a08ce1675cf94736ff25511))
* **aks:** add network contributor ([0305ade](https://github.com/nullplatform/tofu-modules/commit/0305ade8dda6389a57e47cb4999abeb9e2362f5c))
* **aks:** add network contributor ([#114](https://github.com/nullplatform/tofu-modules/issues/114)) ([1542270](https://github.com/nullplatform/tofu-modules/commit/1542270b0f8a34ff52918bbdcbca42a75936f5e8))
* **alb-controller:** fix sa to v1 ([ab6f557](https://github.com/nullplatform/tofu-modules/commit/ab6f5574e047112dd5b5ea4a6067e6cd99f58c5f))
* **alb-controller:** fix sa to v1 ([8a9d1d3](https://github.com/nullplatform/tofu-modules/commit/8a9d1d3b083041d53fa3001c1ab51f549459fe4a))
* api key lifecycle ([#163](https://github.com/nullplatform/tofu-modules/issues/163)) ([beaa60f](https://github.com/nullplatform/tofu-modules/commit/beaa60fdcc527122acac669f78a8ccf10a687042))
* api key lifecycle ([#165](https://github.com/nullplatform/tofu-modules/issues/165)) ([86fd93e](https://github.com/nullplatform/tofu-modules/commit/86fd93e8be4569b41b43b791585260f3168425c7))
* **api_key:** add create_before_destroy to prevent service disruption ([7efc3ed](https://github.com/nullplatform/tofu-modules/commit/7efc3edb82945e50d39734eb1a1b0de6b29d58fc))
* **api_key:** convert tuple to map in dynamic block for_each ([#342](https://github.com/nullplatform/tofu-modules/issues/342)) ([1d38bba](https://github.com/nullplatform/tofu-modules/commit/1d38bba2637f8dbc768f17c0e03c683fa7a6b567))
* **api_key:** rename backend.tf to providers.tf and add version constraint ([543b174](https://github.com/nullplatform/tofu-modules/commit/543b17409f56b8be9336fc67bef8f69475448d9c))
* **api_key:** replace concat with merge to produce map(string) for tags ([#346](https://github.com/nullplatform/tofu-modules/issues/346)) ([9cf26ea](https://github.com/nullplatform/tofu-modules/commit/9cf26eae330365eaded55c98b62497bc9b2f9b7b))
* **api_key:** use tomap and map(string) to satisfy for_each type constraint ([#344](https://github.com/nullplatform/tofu-modules/issues/344)) ([bf02402](https://github.com/nullplatform/tofu-modules/commit/bf02402702f450c764eb73d5a8be0af591ef6949))
* **aws-eks:** fix name varible ([2b178e1](https://github.com/nullplatform/tofu-modules/commit/2b178e11321408c165465c8b345d1acb36a26f63))
* **aws-region:** use .name instead of .region attribute in aws_region data source ([0d0912e](https://github.com/nullplatform/tofu-modules/commit/0d0912eab1a91b3d22cdf6e6f6b5116a1872c839))
* **aws-region:** use .name instead of .region attribute in aws_region data source ([#154](https://github.com/nullplatform/tofu-modules/issues/154)) ([7094878](https://github.com/nullplatform/tofu-modules/commit/7094878a5eabcd8838c9e2be967450e0028cb415))
* **aws-security:** resolve confllicts ([34a4c27](https://github.com/nullplatform/tofu-modules/commit/34a4c2755bce9f88d11ea65b445d72b88b162e64))
* **aws/cloud:** allow to update attributes ([#363](https://github.com/nullplatform/tofu-modules/issues/363)) ([f99f9a1](https://github.com/nullplatform/tofu-modules/commit/f99f9a1d2471687ff7205c3b8f4ced833f612d8a))
* **azure-aks:** add role to vnet ([b40d33d](https://github.com/nullplatform/tofu-modules/commit/b40d33d4f80cbed3c552a5b4f7ac593c145ff5f3))
* **azure-aks:** principal_id variable ([6e3d54c](https://github.com/nullplatform/tofu-modules/commit/6e3d54c4bc00833161a03d4c65d0b9db8aba9b9f))
* **azure-aks:** principal_id variable ([6232bf0](https://github.com/nullplatform/tofu-modules/commit/6232bf0f44c7c99377b220f28895bd7a52039b35))
* **azure/vnet:** relax azurerm provider constraint to ~&gt; 4.0 ([a4985ec](https://github.com/nullplatform/tofu-modules/commit/a4985ec66da8a792cf31b443761caf117b3d88c4))
* **base-gateways:** add annottaion to LB use subnet private ([8e3b09e](https://github.com/nullplatform/tofu-modules/commit/8e3b09e0a57f0a86e0494145b69d8da0540123d7))
* **base:** adding gateway name parameter ([#139](https://github.com/nullplatform/tofu-modules/issues/139)) ([a47a299](https://github.com/nullplatform/tofu-modules/commit/a47a299a890570a2960b90195247de9b45d0921a))
* **base:** disabled webhook option ([2496ba4](https://github.com/nullplatform/tofu-modules/commit/2496ba4bd091f7bc8f6f2e19de18a2ff003ceee8))
* **base:** remove dangerous helm release options ([#302](https://github.com/nullplatform/tofu-modules/issues/302)) ([66cdd18](https://github.com/nullplatform/tofu-modules/commit/66cdd180c6f253990891c82aa2c675b2846072a0))
* **base:** update outputs to use input vars instead of removed modules ([ac34128](https://github.com/nullplatform/tofu-modules/commit/ac34128a98a1758f827e00b4a4bc34a6c6b07e85))
* **base:** update version chart ([0bc1fbd](https://github.com/nullplatform/tofu-modules/commit/0bc1fbdd45ae873a42c13c7a8618bd5f54f140ca))
* **base:** update version chart ([#116](https://github.com/nullplatform/tofu-modules/issues/116)) ([26a1034](https://github.com/nullplatform/tofu-modules/commit/26a1034eec4285cb3fca8f8904c0a4d2da76524f))
* **base:** update version heml chart ([b8bec08](https://github.com/nullplatform/tofu-modules/commit/b8bec0826d820583f5cbbb2e1b065554e967fa15))
* **cert manager:** fix linter ([#95](https://github.com/nullplatform/tofu-modules/issues/95)) ([260d4c2](https://github.com/nullplatform/tofu-modules/commit/260d4c246c25f924fe49ead3801562cf188b25f4))
* **cert_manager,external_dns:** move cross-variable validations to terraform_data preconditions ([#315](https://github.com/nullplatform/tofu-modules/issues/315)) ([a213e35](https://github.com/nullplatform/tofu-modules/commit/a213e357ddeef15d364e11e64ed5b4615efdd8f8))
* **cert-manager-iam:** fix allow hosted zone ([e819f79](https://github.com/nullplatform/tofu-modules/commit/e819f79b97656a75832242d2f6be13218583baff))
* **cert-manager-iam:** fix sa name & add private zone managed ([5142697](https://github.com/nullplatform/tofu-modules/commit/51426976d172439c55700e8df560027e10be904a))
* **cert-manager:** add helm options ([7bd7b2c](https://github.com/nullplatform/tofu-modules/commit/7bd7b2cbd36dba868805f11cabaaab7966bc1d5a))
* **cert-manager:** remove deafult to mandatory variables ([351a7f9](https://github.com/nullplatform/tofu-modules/commit/351a7f98c1de121640bd9b8a29bcb8b09069114d))
* **cert-manager:** remove IRSA ([6383227](https://github.com/nullplatform/tofu-modules/commit/63832273477c7bb8220633444d28158e8554b929))
* **cert-manager:** resolve conflicts ([c6a3cb7](https://github.com/nullplatform/tofu-modules/commit/c6a3cb7e2a864038fed59334302ca2803cffb2a5))
* **chart-base:** add istio gateway security groups ([#143](https://github.com/nullplatform/tofu-modules/issues/143)) ([03fa7be](https://github.com/nullplatform/tofu-modules/commit/03fa7be2d3c9970b41935e683b5b58df71de27a1))
* **ci:** correct workflow reference path in tofu-test pipeline ([0c97f44](https://github.com/nullplatform/tofu-modules/commit/0c97f44f4d38198056391e89e579ca739a82e439))
* **ci:** pass secrets to readme-generator workflow ([#207](https://github.com/nullplatform/tofu-modules/issues/207)) ([a99fa51](https://github.com/nullplatform/tofu-modules/commit/a99fa5104bf79ed5bf1512e7d23befa126d93133))
* **ci:** remove push trigger from tofu-test workflow ([#205](https://github.com/nullplatform/tofu-modules/issues/205)) ([aef2384](https://github.com/nullplatform/tofu-modules/commit/aef23846f41fded075b0b54370032f1e5f24c317))
* **ci:** restore git permissions after secondary checkout ([#264](https://github.com/nullplatform/tofu-modules/issues/264)) ([a1d81a5](https://github.com/nullplatform/tofu-modules/commit/a1d81a5a8d4ece8f8082e0eb9f60c1617c926b9c))
* **ci:** skip branch validation and commitlint for release-please branches ([#300](https://github.com/nullplatform/tofu-modules/issues/300)) ([ce771a5](https://github.com/nullplatform/tofu-modules/commit/ce771a53de110a837d8c9fb47a671e172145a0cf))
* **ci:** skip deleted modules in readme generation ([#301](https://github.com/nullplatform/tofu-modules/issues/301)) ([5f74c38](https://github.com/nullplatform/tofu-modules/commit/5f74c382add33acc33b5e8d143d837f1ebd1e902))
* **ci:** update readme versions to release target and exclude root README ([#211](https://github.com/nullplatform/tofu-modules/issues/211)) ([2b70f1b](https://github.com/nullplatform/tofu-modules/commit/2b70f1bf569d62b8272afdc425c5819566bdc583))
* **code_repository:** remove access block and ignore_changes from all providers ([#396](https://github.com/nullplatform/tofu-modules/issues/396)) ([4295a7f](https://github.com/nullplatform/tofu-modules/commit/4295a7f9a18b4082d7b4b4b4bc173c8f25f05888))
* **code-repository:** fix version ([c7a371b](https://github.com/nullplatform/tofu-modules/commit/c7a371bd2995eef9abbde98de9616edd32120a5a))
* **code-repository:** fix version ([eaa3117](https://github.com/nullplatform/tofu-modules/commit/eaa3117f6f4d467bbb298a3f0d056903f522ebd2))
* **commitlint:** disable body-max-line-length rule ([3ed3244](https://github.com/nullplatform/tofu-modules/commit/3ed32441e387090dcc08d00fbf5532a6a1b80e9a))
* **commons-external-dns:** add switch to namespaces create ([06852f7](https://github.com/nullplatform/tofu-modules/commit/06852f7077aa8c203f5a080d8780cc6a871a43e7))
* **commons-external-dns:** add switch to namespaces create ([19cd4a6](https://github.com/nullplatform/tofu-modules/commit/19cd4a62ced0ed218ccbed07f4a29629071e02b3))
* delete conflicting aws provider from backend module ([#240](https://github.com/nullplatform/tofu-modules/issues/240)) ([aa6cb87](https://github.com/nullplatform/tofu-modules/commit/aa6cb877e112590c1048bae712aa980236d513ba))
* disable readme version update temporarily ([#192](https://github.com/nullplatform/tofu-modules/issues/192)) ([58072e7](https://github.com/nullplatform/tofu-modules/commit/58072e7bf5c5da92c153a91290cf084704c056ce))
* **dns:** ignore vpc changes on private_zone for cross-account assoc ([#398](https://github.com/nullplatform/tofu-modules/issues/398)) ([772c201](https://github.com/nullplatform/tofu-modules/commit/772c20111c02dfb933755fa6aa0c9917d9b6b025))
* **ecr:** add cross-account pull and repository policy support ([#384](https://github.com/nullplatform/tofu-modules/issues/384)) ([cf6431f](https://github.com/nullplatform/tofu-modules/commit/cf6431f69c5ce3055c60ff3d659a23c12d9162f9))
* **ecr:** remove read section, cross-account role, and fix setup.policy drift ([#389](https://github.com/nullplatform/tofu-modules/issues/389)) ([8000c6b](https://github.com/nullplatform/tofu-modules/commit/8000c6b2fb4baebdbfa0b5c9927a073a23655ac5))
* **eks:** add aditional security gorup ([2c44375](https://github.com/nullplatform/tofu-modules/commit/2c44375a379383bc9a2f22a49eeb4086277e20e9))
* **eks:** auth mode validation and s3 secure transport policy ([#266](https://github.com/nullplatform/tofu-modules/issues/266)) ([3a96b54](https://github.com/nullplatform/tofu-modules/commit/3a96b549d1d771c9c289d96aaf039261695ab92f))
* **eks:** disable node security group to avoid ALB controller conflict ([#137](https://github.com/nullplatform/tofu-modules/issues/137)) ([8cbe80b](https://github.com/nullplatform/tofu-modules/commit/8cbe80b63d8edf2763d8bb1ed88e3b9b1b64a111))
* **eks:** resolve Auto Mode compatibility issues ([#167](https://github.com/nullplatform/tofu-modules/issues/167)) ([c58baea](https://github.com/nullplatform/tofu-modules/commit/c58baea3611b3e3c9e847e7b742f1975372eae69))
* **eks:** segretate logic of node groups ([0937b93](https://github.com/nullplatform/tofu-modules/commit/0937b93cc9c6e523c21c189d1c888ff80db384d0))
* **external_dns:** change default sources and policy ([#282](https://github.com/nullplatform/tofu-modules/issues/282)) ([50e8cde](https://github.com/nullplatform/tofu-modules/commit/50e8cded7ae466aebb8894c6efce656bb00667f5))
* **external_dns:** derive label_filter default from zone_type convention ([#375](https://github.com/nullplatform/tofu-modules/issues/375)) ([09ec15b](https://github.com/nullplatform/tofu-modules/commit/09ec15b37410dc0d940d19f26ee0724783f67049))
* **external_dns:** move cross-variable validations to terraform_data preconditions ([#310](https://github.com/nullplatform/tofu-modules/issues/310)) ([c4f010e](https://github.com/nullplatform/tofu-modules/commit/c4f010e118ac57f9a1c4247082f48d907de23f16))
* **external-dns-iam:** add trust policy ([4fc890f](https://github.com/nullplatform/tofu-modules/commit/4fc890f92d15a9e7fdbf00b9bc3cbb4a9b447f3a))
* **external-dns:** add action external dns policy ([4752701](https://github.com/nullplatform/tofu-modules/commit/4752701633dbbcf4242134001342310161a75a89))
* **external-dns:** add manage private zone ([e0fbfff](https://github.com/nullplatform/tofu-modules/commit/e0fbfff1b83c442a652aa228f89485ff513a8f24))
* **external-dns:** add rbac  ([#141](https://github.com/nullplatform/tofu-modules/issues/141)) ([ea5c5bb](https://github.com/nullplatform/tofu-modules/commit/ea5c5bbedb559b5d797185186204353a6d65186a))
* **external-dns:** add rbac to manage dns endpoints ([546876e](https://github.com/nullplatform/tofu-modules/commit/546876e59e2706d36c10c37c832f47bf3b377ee6))
* **external-dns:** add source httproute ([ba3b6fc](https://github.com/nullplatform/tofu-modules/commit/ba3b6fc3ea16925e92ebd14059b549e39d0672a4))
* **external-dns:** add source variable ([aed8c25](https://github.com/nullplatform/tofu-modules/commit/aed8c25fe5054b8e4f842dd24c264ed535f6a42e))
* **external-dns:** delete namespace manifest ([17b7495](https://github.com/nullplatform/tofu-modules/commit/17b7495fb1808c3aa740299bb9e22fd5a3297ba9))
* **external-dns:** fix external dns varaible type ([d44879c](https://github.com/nullplatform/tofu-modules/commit/d44879ceeae517c5dec097c7fa6d19e9b8bea06c))
* **external-dns:** fix external dns varaible type ([#128](https://github.com/nullplatform/tofu-modules/issues/128)) ([af26c59](https://github.com/nullplatform/tofu-modules/commit/af26c590b04089a7202d07a09ac6e6a30feaa06c))
* **external-dns:** fix name chart ([b0c4d05](https://github.com/nullplatform/tofu-modules/commit/b0c4d0595f5b4a3971a6187820a0be667cc0b042))
* **external-dns:** fix name chart ([01852d9](https://github.com/nullplatform/tofu-modules/commit/01852d9b10e0a72be589566ea43720531827b21a))
* **external-dns:** fix rbac to dnsendpoint ([1e26890](https://github.com/nullplatform/tofu-modules/commit/1e268909545969d3d41005bd40d701d1cd8b7906))
* **external-dns:** fix sources ([fe50c75](https://github.com/nullplatform/tofu-modules/commit/fe50c75187b5b60c2e7f4286adc651a3186f3e88))
* **external-dns:** move zone_type to variable ([bd3ac1b](https://github.com/nullplatform/tofu-modules/commit/bd3ac1baa98cd08a693aaeaafed53a51a19330a3))
* **external-dns:** remove regsitry ([73cf983](https://github.com/nullplatform/tofu-modules/commit/73cf983930e0dbbccc37cc94ddacaff5be0bae03))
* **external-dns:** resolve conflicts ([4c9a701](https://github.com/nullplatform/tofu-modules/commit/4c9a7015daeb1664a7c33f883686955b6416bc62))
* **external-dns:** rollback name dns provider ([16ecdd9](https://github.com/nullplatform/tofu-modules/commit/16ecdd9f98c38b8b74724edf51d7d0375eb14819))
* **external-dns:** sa name ([e0bdcb6](https://github.com/nullplatform/tofu-modules/commit/e0bdcb693ee5bf62706b0212bdec136e91ba2ba7))
* **external-dns:** set default value ([#126](https://github.com/nullplatform/tofu-modules/issues/126)) ([c652f64](https://github.com/nullplatform/tofu-modules/commit/c652f64adc2e04683c6495a2eaae8dd4a810e950))
* **external-dns:** single managed hosted zone ([8dd9c20](https://github.com/nullplatform/tofu-modules/commit/8dd9c20caba37fc513d53e77a8c3e05d0bc26f18))
* **gcp:** remove duplicate output and version files ([4004729](https://github.com/nullplatform/tofu-modules/commit/400472926ed4c90cbec89a29ff3ef5a032d4f081))
* **gke:** add protection destroy as false ([#102](https://github.com/nullplatform/tofu-modules/issues/102)) ([26f0788](https://github.com/nullplatform/tofu-modules/commit/26f07883fd2bf6d0f351755d0e730fecc281e49a))
* **helm:** add options to applies ([987403a](https://github.com/nullplatform/tofu-modules/commit/987403a9269659bfa8d008d9f80735675283f678))
* **helm:** add options to applies ([b64a340](https://github.com/nullplatform/tofu-modules/commit/b64a3406d23b79b8ea8388917d8661c8d214ac80))
* **iam-cert-manager:** arn role ([f9e27bd](https://github.com/nullplatform/tofu-modules/commit/f9e27bd092427636ef4e09e6ab3460bda61d2320))
* **iam-cert-manager:** arn role ([e0e112c](https://github.com/nullplatform/tofu-modules/commit/e0e112c45c48f89686cf09914a624541f2c45d43))
* **iam-cert-manager:** arn role ([65c5fb0](https://github.com/nullplatform/tofu-modules/commit/65c5fb0196413b06582cedf9df5c96f7e559049a))
* **iam-cert-manager:** arn role ([4ea5275](https://github.com/nullplatform/tofu-modules/commit/4ea52750bd23f08da11f5d9a744bafa7c5b22b33))
* **iam-cert-manager:** arn role ([63959ac](https://github.com/nullplatform/tofu-modules/commit/63959ac25ac14fe7134ec7bd1439caf1b728af63))
* improve vpc variable descriptions for clarity ([#194](https://github.com/nullplatform/tofu-modules/issues/194)) ([a165d43](https://github.com/nullplatform/tofu-modules/commit/a165d43eecb13d3677d847425947c826fda18bd4))
* **infra:** fix namespace name ([5f22a63](https://github.com/nullplatform/tofu-modules/commit/5f22a63e1a08099399feb9c67d093b62fe513b08))
* **infra:** security hardening, DNS test fixes, WI docs and AVP revert ([#295](https://github.com/nullplatform/tofu-modules/issues/295)) ([d5982fe](https://github.com/nullplatform/tofu-modules/commit/d5982fe6abe9cf687cb1abb0e778d9c53535ab8c))
* istio subnet annotation ([#327](https://github.com/nullplatform/tofu-modules/issues/327)) ([57c2495](https://github.com/nullplatform/tofu-modules/commit/57c2495fd180057d4484b368d25d34adeb2378da))
* **istio:** add OCI LoadBalancer subnet annotation support ([#317](https://github.com/nullplatform/tofu-modules/issues/317)) ([4427b61](https://github.com/nullplatform/tofu-modules/commit/4427b61229b4ca996c95d7dfb839a1fed9340e9d))
* **istio:** wait for condition ([8cbe4e1](https://github.com/nullplatform/tofu-modules/commit/8cbe4e1f3452ebf9c382613b489e613dc941a1a3))
* make virtual_network_links required without default ([329f5a5](https://github.com/nullplatform/tofu-modules/commit/329f5a5a3c44d97239eb6875aa6784881a603e41))
* **nullplatform-asset-ecr:** fix deprecated attribute name for region ([ed29e76](https://github.com/nullplatform/tofu-modules/commit/ed29e7687fec7799f26310e62fc118526ff75b0e))
* **nullplatform-base:** add security groups to gateways ([2b72d60](https://github.com/nullplatform/tofu-modules/commit/2b72d6023cd78242c773d8dbb2a1668963db07b9))
* **nullplatform/asset/ecr:** correct invalid provider version constraint operator ([#332](https://github.com/nullplatform/tofu-modules/issues/332)) ([8467496](https://github.com/nullplatform/tofu-modules/commit/8467496a52c2f20bbd1f715ce929fac32ff5874c))
* **nullplatform/asset/ecr:** remove unsupported dimensions variable ([#308](https://github.com/nullplatform/tofu-modules/issues/308)) ([6caa947](https://github.com/nullplatform/tofu-modules/commit/6caa947128a691aeb2d3ebb5e41467ec8322b13e))
* **nullplatform/scope_definition:** ignore_changes on action_specification icon ([#350](https://github.com/nullplatform/tofu-modules/issues/350)) ([b895608](https://github.com/nullplatform/tofu-modules/commit/b895608300e896d91506e5a299b2b520f49639ce))
* **nullplatform/scope_definition:** ignore_changes on scope_type provider_type and status ([#305](https://github.com/nullplatform/tofu-modules/issues/305)) ([895ced0](https://github.com/nullplatform/tofu-modules/commit/895ced0eb58fa7972cbc942e236f4e601d7d69fc))
* **nullplatform:** add dimensions variable and eks balancer improvements ([#290](https://github.com/nullplatform/tofu-modules/issues/290)) ([e38d07e](https://github.com/nullplatform/tofu-modules/commit/e38d07ef2515867747518d43a86af1550e91d5e9))
* **nullplatform:** rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([d23557a](https://github.com/nullplatform/tofu-modules/commit/d23557a6ee88e7fa3020b3f1d9d1ace9bc93d0a5))
* **pipeline:** fix reference ([#176](https://github.com/nullplatform/tofu-modules/issues/176)) ([ac897ab](https://github.com/nullplatform/tofu-modules/commit/ac897ab2669f3f2f4535e64d378de6e0c4addce0))
* **private_dns:** make virtual_network_links required and update example ([c75b08f](https://github.com/nullplatform/tofu-modules/commit/c75b08f1950fcff94db4a4a7a0d3c87809da72d7))
* **release:** fix commit message ([#131](https://github.com/nullplatform/tofu-modules/issues/131)) ([eb4e239](https://github.com/nullplatform/tofu-modules/commit/eb4e2395ce90ae9b2c08425ae99888c4b04cb02f))
* **release:** fix commit message ([#88](https://github.com/nullplatform/tofu-modules/issues/88)) ([5926b7b](https://github.com/nullplatform/tofu-modules/commit/5926b7b64b739e76c4d341db480dff86adb4088e))
* remove OCI configuration aliases and bump chart defaults ([#184](https://github.com/nullplatform/tofu-modules/issues/184)) ([2e65a28](https://github.com/nullplatform/tofu-modules/commit/2e65a28e721c0d40a34e340bd00a90c75faac9a1))
* remove provider ([#285](https://github.com/nullplatform/tofu-modules/issues/285)) ([65a31b1](https://github.com/nullplatform/tofu-modules/commit/65a31b14ace78620d52c89856f2b96e10ae36a02))
* remove provider ([#287](https://github.com/nullplatform/tofu-modules/issues/287)) ([6cd6ef0](https://github.com/nullplatform/tofu-modules/commit/6cd6ef0d5a60b6ec56d3561a51e803a37b4e8a1c))
* remove usedBy tag from api_key notification channels ([#183](https://github.com/nullplatform/tofu-modules/issues/183)) ([dbe2c9a](https://github.com/nullplatform/tofu-modules/commit/dbe2c9aeaec0c342564def3be6fba19b66d8d5e7))
* rename agent API key to AGENT-ASSOCIATION with minimal permissions ([#92](https://github.com/nullplatform/tofu-modules/issues/92)) ([1fb44b2](https://github.com/nullplatform/tofu-modules/commit/1fb44b2c7ead437e082142157baad98ee98d6a66))
* rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([#117](https://github.com/nullplatform/tofu-modules/issues/117)) ([1ed79ba](https://github.com/nullplatform/tofu-modules/commit/1ed79ba7773d7b1f9792215623d4a3b40a988443))
* replace agent helm release when API key rotates ([b0ea1c9](https://github.com/nullplatform/tofu-modules/commit/b0ea1c903477d25ba46cc656a85c0245511d2d4f))
* replace deprecated data.aws_region.current.name with .region ([5e90e4a](https://github.com/nullplatform/tofu-modules/commit/5e90e4a7e8eae1a99ba28cb9452b7bcbed106430))
* replace deprecated data.aws_region.current.name with .region ([#201](https://github.com/nullplatform/tofu-modules/issues/201)) ([0ba762b](https://github.com/nullplatform/tofu-modules/commit/0ba762b9daf66346d522ea8faeb7eee9b8e0e3ad))
* replace notification channels when API key rotates ([07d3e17](https://github.com/nullplatform/tofu-modules/commit/07d3e17f29087c64028aad6b61dfc37cb1443e32))
* **route53:** disable output acm ([1dc1601](https://github.com/nullplatform/tofu-modules/commit/1dc1601a08178f562c3f51a18d4cc54ac7bf4a47))
* **route53:** disabled ACM ([413144d](https://github.com/nullplatform/tofu-modules/commit/413144d7e921cf9c81a6977b68e98645d96d391c))
* **scope_configuration:** remove icon attribute (not in nullplatform_provider_config schema) ([#351](https://github.com/nullplatform/tofu-modules/issues/351)) ([35b3d93](https://github.com/nullplatform/tofu-modules/commit/35b3d93e161c6c02fdfaa2921b0bac6f7ded4b15))
* **scope_definition_agent_association:** add devops role to channel API key ([dc92016](https://github.com/nullplatform/tofu-modules/commit/dc9201607fa32be697b9f44bc022d2bee7789ee8))
* **scope_definition_agent_association:** use ops role instead of devops ([6012a4a](https://github.com/nullplatform/tofu-modules/commit/6012a4a0966511fc7ca3660aeb6821eed64fd6f6))
* **scope:** Add support for icon and annotations in service action spec definition ([#82](https://github.com/nullplatform/tofu-modules/issues/82)) ([5c7c1bb](https://github.com/nullplatform/tofu-modules/commit/5c7c1bbd677f3644c7e2df639e3cc25d336b30f0))
* **scope:** Fixing typo in annotation in scope definition module ([#85](https://github.com/nullplatform/tofu-modules/issues/85)) ([75a0d48](https://github.com/nullplatform/tofu-modules/commit/75a0d48a672152e3cf27c4ba907736d5fb75c634))
* **security,base:** add health check toggle, ALB-to-pod rules, and gateway fixes ([#230](https://github.com/nullplatform/tofu-modules/issues/230)) ([f60a1a5](https://github.com/nullplatform/tofu-modules/commit/f60a1a5bb3752693c15da880ba1b3c855a129299))
* **security:** align provider version constraints with repo conventions ([a47de86](https://github.com/nullplatform/tofu-modules/commit/a47de86ce69b6a2dcf699d519304c69bebea995d))
* **security:** change gateway_port default from 8443 to 443 ([#281](https://github.com/nullplatform/tofu-modules/issues/281)) ([6c5fc5c](https://github.com/nullplatform/tofu-modules/commit/6c5fc5c7a755ece4bb4befe040d33028ec761d3a))
* **security:** resolve cluster SG from data source instead of variable ([#284](https://github.com/nullplatform/tofu-modules/issues/284)) ([a816f55](https://github.com/nullplatform/tofu-modules/commit/a816f550620506e9b489ac1593e4de87a2a536f2))
* **security:** use static var.cluster_name in count to avoid unknown at plan time ([#338](https://github.com/nullplatform/tofu-modules/issues/338)) ([a2675f4](https://github.com/nullplatform/tofu-modules/commit/a2675f4548f8f3395517378825e2524485aea885))
* **service_definition_agent_association:** remove telemetry from channel_sources default ([#377](https://github.com/nullplatform/tofu-modules/issues/377)) ([876ad77](https://github.com/nullplatform/tofu-modules/commit/876ad775c13d4cef46177b47bce0ed108f9ddf57))
* **service_definition:** handle empty service_path for GitLab and cmdline ([#400](https://github.com/nullplatform/tofu-modules/issues/400)) ([826e016](https://github.com/nullplatform/tofu-modules/commit/826e0164c8c36035a93d7eabeed623443f5005e2))
* **service-definition:** simplify link specifications to use only links/ directory ([#149](https://github.com/nullplatform/tofu-modules/issues/149)) ([6db7d61](https://github.com/nullplatform/tofu-modules/commit/6db7d61765e8b08bafde28e3d682009b32f21fdd))
* **tofu-modules:** update varibles & readme ([8de37f1](https://github.com/nullplatform/tofu-modules/commit/8de37f1576b42935d114c57dc0686fbc33c2a186))
* **tofu:** fmt ([a9da839](https://github.com/nullplatform/tofu-modules/commit/a9da83956908a28fd9796a52768d0c8656d274f7))
* **tofu:** resolve conflicts ([57ef623](https://github.com/nullplatform/tofu-modules/commit/57ef623285f2515428877880f4d014ca125ea443))
* **tofu:** resolve conflicts ([013628f](https://github.com/nullplatform/tofu-modules/commit/013628f8e0530d20d0622f58008ea47b2970e54a))
* trigger release ([#150](https://github.com/nullplatform/tofu-modules/issues/150)) ([eaa6a66](https://github.com/nullplatform/tofu-modules/commit/eaa6a667032be9c330d84f70996f732d8444d812))
* update to v0.15.0 and replace resource_group_name for parent_id ([#53](https://github.com/nullplatform/tofu-modules/issues/53)) ([fe32430](https://github.com/nullplatform/tofu-modules/commit/fe3243067b684682be22661c993033cb2094f4fc))
* use configurable branch for notification channel template URL ([#224](https://github.com/nullplatform/tofu-modules/issues/224)) ([825343d](https://github.com/nullplatform/tofu-modules/commit/825343d9ad562cb2a48e6c207175d2ce7276112e))


### Reverts

* release 2.0.0 and feat eks-gateway-rules ([#318](https://github.com/nullplatform/tofu-modules/issues/318), [#314](https://github.com/nullplatform/tofu-modules/issues/314)) ([#319](https://github.com/nullplatform/tofu-modules/issues/319)) ([167304f](https://github.com/nullplatform/tofu-modules/commit/167304f6023dbfe886490743b019421c46707615))


### Miscellaneous Chores

* release 5.1.0 ([#410](https://github.com/nullplatform/tofu-modules/issues/410)) ([fc5ef69](https://github.com/nullplatform/tofu-modules/commit/fc5ef69851a7b21204a4e07ba04968728d47a6a1))


### Code Refactoring

* **nullplatform/dimension:** replace dimensions with parameterized single-dimension module ([#354](https://github.com/nullplatform/tofu-modules/issues/354)) ([319d962](https://github.com/nullplatform/tofu-modules/commit/319d9620335beee312d97256d6ecd483652d1c06))

## [5.1.0](https://github.com/nullplatform/tofu-modules/compare/v5.0.0...v5.1.0) (2026-06-25)


### ⚠ BREAKING CHANGES

* **iam/agent:** the IRSA token no longer has Route53/EKS/ELB/AVP permissions directly. The agent must assume the permissions role (exposed via the nullplatform_agent_permissions_role_arn output) to use them.

### Features

* **iam/agent:** split agent role into agent + permissions roles ([#397](https://github.com/nullplatform/tofu-modules/issues/397)) ([9df28f5](https://github.com/nullplatform/tofu-modules/commit/9df28f53ae726a251eb7ed937b88dd1057452672))


### Miscellaneous Chores

* release 5.1.0 ([#410](https://github.com/nullplatform/tofu-modules/issues/410)) ([fc5ef69](https://github.com/nullplatform/tofu-modules/commit/fc5ef69851a7b21204a4e07ba04968728d47a6a1))

## [5.0.0](https://github.com/nullplatform/tofu-modules/compare/v4.6.0...v5.0.0) (2026-06-25)


### ⚠ BREAKING CHANGES

* **iam:** infrastructure/aws/iam/ecr no longer creates the build workflow user, access key or group, and no longer outputs build_workflow_access_key_id / build_workflow_access_key_secret. Consumers must instantiate the new build-user module, pass its group_name to ecr (new required input build_workflow_group_name) and to s3-assets, take the build credentials from build-user outputs, and run a tofu state mv to preserve the existing user and access key (see infrastructure/aws/iam/build-user/README.md). The IAM group is renamed from ecr-managers to asset-publishers (recreated; does not rotate the user's keys).

### Features

* **iam:** separate build workflow user from asset repositories + add S3 asset support ([#402](https://github.com/nullplatform/tofu-modules/issues/402)) ([9ae9e09](https://github.com/nullplatform/tofu-modules/commit/9ae9e095e5090d08508b97e6ec4da1a1b7e2ab6a))

## [4.6.0](https://github.com/nullplatform/tofu-modules/compare/v4.5.2...v4.6.0) (2026-06-25)


### Features

* **base:** add gateway_public_azure_load_balancer_subnet ([#403](https://github.com/nullplatform/tofu-modules/issues/403)) ([b9b6f5e](https://github.com/nullplatform/tofu-modules/commit/b9b6f5e8b769623d981594064461bfaff963d30c))

## [4.5.2](https://github.com/nullplatform/tofu-modules/compare/v4.5.1...v4.5.2) (2026-06-22)


### Bug Fixes

* **service_definition:** handle empty service_path for GitLab and cmdline ([#400](https://github.com/nullplatform/tofu-modules/issues/400)) ([826e016](https://github.com/nullplatform/tofu-modules/commit/826e0164c8c36035a93d7eabeed623443f5005e2))

## [4.5.1](https://github.com/nullplatform/tofu-modules/compare/v4.5.0...v4.5.1) (2026-06-19)


### Bug Fixes

* **dns:** ignore vpc changes on private_zone for cross-account assoc ([#398](https://github.com/nullplatform/tofu-modules/issues/398)) ([772c201](https://github.com/nullplatform/tofu-modules/commit/772c20111c02dfb933755fa6aa0c9917d9b6b025))

## [4.5.0](https://github.com/nullplatform/tofu-modules/compare/v4.4.0...v4.5.0) (2026-06-16)


### Features

* **base:** add gateway_public_load_balancer_type and fix public gateway name ([#392](https://github.com/nullplatform/tofu-modules/issues/392)) ([116fc70](https://github.com/nullplatform/tofu-modules/commit/116fc708441a9c312ede558f5825f639db14caed))


### Bug Fixes

* **code_repository:** remove access block and ignore_changes from all providers ([#396](https://github.com/nullplatform/tofu-modules/issues/396)) ([4295a7f](https://github.com/nullplatform/tofu-modules/commit/4295a7f9a18b4082d7b4b4b4bc173c8f25f05888))

## [4.4.0](https://github.com/nullplatform/tofu-modules/compare/v4.3.0...v4.4.0) (2026-06-12)


### Features

* **cloud-dns:** DNSSEC enabled by default for public zones ([#393](https://github.com/nullplatform/tofu-modules/issues/393)) ([c2e606d](https://github.com/nullplatform/tofu-modules/commit/c2e606d4d52bb49d5c73de03fd32dfeffe16e5b9))

## [4.3.0](https://github.com/nullplatform/tofu-modules/compare/v4.2.0...v4.3.0) (2026-06-11)


### Features

* **agent:** IAM assume-role support + multi-instance parametrization ([#386](https://github.com/nullplatform/tofu-modules/issues/386)) ([b82df52](https://github.com/nullplatform/tofu-modules/commit/b82df529244fbf85aab52a23d748ea59c31fb11e))

## [4.2.0](https://github.com/nullplatform/tofu-modules/compare/v4.1.0...v4.2.0) (2026-06-10)


### Features

* **azure/cloud:** support passing authentication credentials as variables ([#381](https://github.com/nullplatform/tofu-modules/issues/381)) ([2313640](https://github.com/nullplatform/tofu-modules/commit/23136401e863b2d0cbad643a75a0ac6839de6dbc))


### Bug Fixes

* **ecr:** remove read section, cross-account role, and fix setup.policy drift ([#389](https://github.com/nullplatform/tofu-modules/issues/389)) ([8000c6b](https://github.com/nullplatform/tofu-modules/commit/8000c6b2fb4baebdbfa0b5c9927a073a23655ac5))

## [4.1.0](https://github.com/nullplatform/tofu-modules/compare/v4.0.1...v4.1.0) (2026-06-10)


### Features

* **identity-access-control:** add cloud-agnostic provider config module ([#387](https://github.com/nullplatform/tofu-modules/issues/387)) ([ddcc212](https://github.com/nullplatform/tofu-modules/commit/ddcc2124376dae7ebe11236f79eba74c505f5442))

## [4.0.1](https://github.com/nullplatform/tofu-modules/compare/v4.0.0...v4.0.1) (2026-06-09)


### Bug Fixes

* **ecr:** add cross-account pull and repository policy support ([#384](https://github.com/nullplatform/tofu-modules/issues/384)) ([cf6431f](https://github.com/nullplatform/tofu-modules/commit/cf6431f69c5ce3055c60ff3d659a23c12d9162f9))

## [4.0.0](https://github.com/nullplatform/tofu-modules/compare/v3.5.2...v4.0.0) (2026-06-02)


### ⚠ BREAKING CHANGES

* **dns,ingress,iam:** support disabling public-side resources ([#364](https://github.com/nullplatform/tofu-modules/issues/364))

### Features

* **dns,ingress,iam:** support disabling public-side resources ([#364](https://github.com/nullplatform/tofu-modules/issues/364)) ([872efa1](https://github.com/nullplatform/tofu-modules/commit/872efa17520793e6369c670d3f6cf1ea5de4cff7))

## [3.5.2](https://github.com/nullplatform/tofu-modules/compare/v3.5.1...v3.5.2) (2026-05-28)


### Bug Fixes

* **service_definition_agent_association:** remove telemetry from channel_sources default ([#377](https://github.com/nullplatform/tofu-modules/issues/377)) ([876ad77](https://github.com/nullplatform/tofu-modules/commit/876ad775c13d4cef46177b47bce0ed108f9ddf57))

## [3.5.1](https://github.com/nullplatform/tofu-modules/compare/v3.5.0...v3.5.1) (2026-05-28)


### Bug Fixes

* **external_dns:** derive label_filter default from zone_type convention ([#375](https://github.com/nullplatform/tofu-modules/issues/375)) ([09ec15b](https://github.com/nullplatform/tofu-modules/commit/09ec15b37410dc0d940d19f26ee0724783f67049))

## [3.5.0](https://github.com/nullplatform/tofu-modules/compare/v3.4.0...v3.5.0) (2026-05-28)


### Features

* **external_dns:** add label_filter support for Route53 provider ([#371](https://github.com/nullplatform/tofu-modules/issues/371)) ([0827191](https://github.com/nullplatform/tofu-modules/commit/082719174c164425d7063fc26edfba546724fdfd))

## [3.4.0](https://github.com/nullplatform/tofu-modules/compare/v3.3.0...v3.4.0) (2026-05-28)


### Features

* **ecr:** migrate IAM to infrastructure/aws/iam/ecr module ([#372](https://github.com/nullplatform/tofu-modules/issues/372)) ([faa35b8](https://github.com/nullplatform/tofu-modules/commit/faa35b8fb48aa32ca829e878be4bd0c21db4f1a2))

## [3.3.0](https://github.com/nullplatform/tofu-modules/compare/v3.2.0...v3.3.0) (2026-05-26)


### Features

* **external_dns:** support azure-private-dns provider ([#369](https://github.com/nullplatform/tofu-modules/issues/369)) ([3a0ebf5](https://github.com/nullplatform/tofu-modules/commit/3a0ebf5c13baf7efc6c800266073db88c9436ee0))

## [3.2.0](https://github.com/nullplatform/tofu-modules/compare/v3.1.0...v3.2.0) (2026-05-20)


### Features

* **commons/azure:** Workload Identity for cert-manager and external-dns, with Service Principal fallback ([#361](https://github.com/nullplatform/tofu-modules/issues/361)) ([f11896e](https://github.com/nullplatform/tofu-modules/commit/f11896e3314e4661134a89002e5caaa1b1ff248f))

## [3.1.0](https://github.com/nullplatform/tofu-modules/compare/v3.0.0...v3.1.0) (2026-05-20)


### Features

* **azure/aks:** enforce workload identity — hardcode oidc_issuer_enabled ([#358](https://github.com/nullplatform/tofu-modules/issues/358)) ([e542032](https://github.com/nullplatform/tofu-modules/commit/e5420325565a3099ebab6add83e3a0db508defb7))
* **azure:** AKS routing infra — aks_route_table module, vnet drift fix, security improvements ([#360](https://github.com/nullplatform/tofu-modules/issues/360)) ([15c2372](https://github.com/nullplatform/tofu-modules/commit/15c2372bb7b9820834e31ad1517d5e624d5a37dd))
* **nullplatform/base:** add per-provider log/metrics split and applicationLogs toggle ([#362](https://github.com/nullplatform/tofu-modules/issues/362)) ([b6fb844](https://github.com/nullplatform/tofu-modules/commit/b6fb84460882de589f6945bddc295b750e416397))


### Bug Fixes

* **aws/cloud:** allow to update attributes ([#363](https://github.com/nullplatform/tofu-modules/issues/363)) ([f99f9a1](https://github.com/nullplatform/tofu-modules/commit/f99f9a1d2471687ff7205c3b8f4ced833f612d8a))

## [3.0.0](https://github.com/nullplatform/tofu-modules/compare/v2.6.0...v3.0.0) (2026-05-15)


### ⚠ BREAKING CHANGES

* **nullplatform/dimension:** callers of `nullplatform/dimensions` must migrate to `nullplatform/dimension` and run a `terraform state mv` to preserve the existing dimension (resource labels changed from `environment` / `environment_value` to `this`). Migration steps are documented in the new module's README.

### Code Refactoring

* **nullplatform/dimension:** replace dimensions with parameterized single-dimension module ([#354](https://github.com/nullplatform/tofu-modules/issues/354)) ([319d962](https://github.com/nullplatform/tofu-modules/commit/319d9620335beee312d97256d6ecd483652d1c06))

## [2.6.0](https://github.com/nullplatform/tofu-modules/compare/v2.5.1...v2.6.0) (2026-05-15)


### Features

* **scope-definition-agent-association:** add extra_filters support ([#353](https://github.com/nullplatform/tofu-modules/issues/353)) ([0b0191f](https://github.com/nullplatform/tofu-modules/commit/0b0191f1c326049afec456d3741292f0d2aed51b))

## [2.5.1](https://github.com/nullplatform/tofu-modules/compare/v2.5.0...v2.5.1) (2026-05-13)


### Bug Fixes

* **nullplatform/scope_definition:** ignore_changes on action_specification icon ([#350](https://github.com/nullplatform/tofu-modules/issues/350)) ([b895608](https://github.com/nullplatform/tofu-modules/commit/b895608300e896d91506e5a299b2b520f49639ce))
* **scope_configuration:** remove icon attribute (not in nullplatform_provider_config schema) ([#351](https://github.com/nullplatform/tofu-modules/issues/351)) ([35b3d93](https://github.com/nullplatform/tofu-modules/commit/35b3d93e161c6c02fdfaa2921b0bac6f7ded4b15))

## [2.5.0](https://github.com/nullplatform/tofu-modules/compare/v2.4.3...v2.5.0) (2026-05-12)


### Features

* **scope_configuration:** support icon ([#348](https://github.com/nullplatform/tofu-modules/issues/348)) ([a4db9cf](https://github.com/nullplatform/tofu-modules/commit/a4db9cfa33c2dbe85d64dc2a3e77ddebaf9027a4))

## [2.4.3](https://github.com/nullplatform/tofu-modules/compare/v2.4.2...v2.4.3) (2026-05-11)


### Bug Fixes

* **api_key:** replace concat with merge to produce map(string) for tags ([#346](https://github.com/nullplatform/tofu-modules/issues/346)) ([9cf26ea](https://github.com/nullplatform/tofu-modules/commit/9cf26eae330365eaded55c98b62497bc9b2f9b7b))

## [2.4.2](https://github.com/nullplatform/tofu-modules/compare/v2.4.1...v2.4.2) (2026-05-11)


### Bug Fixes

* **api_key:** use tomap and map(string) to satisfy for_each type constraint ([#344](https://github.com/nullplatform/tofu-modules/issues/344)) ([bf02402](https://github.com/nullplatform/tofu-modules/commit/bf02402702f450c764eb73d5a8be0af591ef6949))

## [2.4.1](https://github.com/nullplatform/tofu-modules/compare/v2.4.0...v2.4.1) (2026-05-11)


### Bug Fixes

* **api_key:** convert tuple to map in dynamic block for_each ([#342](https://github.com/nullplatform/tofu-modules/issues/342)) ([1d38bba](https://github.com/nullplatform/tofu-modules/commit/1d38bba2637f8dbc768f17c0e03c683fa7a6b567))

## [2.4.0](https://github.com/nullplatform/tofu-modules/compare/v2.3.1...v2.4.0) (2026-05-11)


### Features

* **infrastructure/aws/eks:** expose encryption_config (backward-compatible) ([#324](https://github.com/nullplatform/tofu-modules/issues/324)) ([f3294d6](https://github.com/nullplatform/tofu-modules/commit/f3294d69eb202bc13e9ad2889f45166370c2d550))


### Bug Fixes

* **agent:** move cross-variable validations to lifecycle preconditions ([#341](https://github.com/nullplatform/tofu-modules/issues/341)) ([799f26c](https://github.com/nullplatform/tofu-modules/commit/799f26cd80c319468a08ce1675cf94736ff25511))

## [2.3.1](https://github.com/nullplatform/tofu-modules/compare/v2.3.0...v2.3.1) (2026-05-11)


### Bug Fixes

* **security:** use static var.cluster_name in count to avoid unknown at plan time ([#338](https://github.com/nullplatform/tofu-modules/issues/338)) ([a2675f4](https://github.com/nullplatform/tofu-modules/commit/a2675f4548f8f3395517378825e2524485aea885))

## [2.3.0](https://github.com/nullplatform/tofu-modules/compare/v2.2.1...v2.3.0) (2026-05-08)


### Features

* **eks:** expose ami_release_version and use_latest_ami_release_version ([#334](https://github.com/nullplatform/tofu-modules/issues/334)) ([1d88c1e](https://github.com/nullplatform/tofu-modules/commit/1d88c1e2b9197b1e893d2cc394ead7707b2ce3bf))
* **istio:** expose istiod_replicas to guarantee HA for node drains ([#292](https://github.com/nullplatform/tofu-modules/issues/292)) ([05a081f](https://github.com/nullplatform/tofu-modules/commit/05a081f7e175b42280ffe40aa108a90281482857))
* **nullplatform/scope_definition:** expose scope_configuration_name_override (backward-compatible) ([#328](https://github.com/nullplatform/tofu-modules/issues/328)) ([8ef0b0e](https://github.com/nullplatform/tofu-modules/commit/8ef0b0ef85a038fbf374d1ec959d7227b78e6c50))

## [2.2.1](https://github.com/nullplatform/tofu-modules/compare/v2.2.0...v2.2.1) (2026-05-07)


### Bug Fixes

* **nullplatform/asset/ecr:** correct invalid provider version constraint operator ([#332](https://github.com/nullplatform/tofu-modules/issues/332)) ([8467496](https://github.com/nullplatform/tofu-modules/commit/8467496a52c2f20bbd1f715ce929fac32ff5874c))

## [2.2.0](https://github.com/nullplatform/tofu-modules/compare/v2.1.1...v2.2.0) (2026-05-07)


### Features

* **nullplatform/asset/ecr:** add configurable cross-account pull policy ([#330](https://github.com/nullplatform/tofu-modules/issues/330)) ([6f4392f](https://github.com/nullplatform/tofu-modules/commit/6f4392f2761561567f6df5024b81815b110fe5ad))

## [2.1.1](https://github.com/nullplatform/tofu-modules/compare/v2.1.0...v2.1.1) (2026-05-07)


### Bug Fixes

* istio subnet annotation ([#327](https://github.com/nullplatform/tofu-modules/issues/327)) ([57c2495](https://github.com/nullplatform/tofu-modules/commit/57c2495fd180057d4484b368d25d34adeb2378da))

## [2.1.0](https://github.com/nullplatform/tofu-modules/compare/v2.0.2...v2.1.0) (2026-05-05)


### Features

* update nullplatform provider to &gt;= 0.0.86 across all modules ([#322](https://github.com/nullplatform/tofu-modules/issues/322)) ([6b5e5ce](https://github.com/nullplatform/tofu-modules/commit/6b5e5ce1649721eb7010903d2229004d0225f97f))

## [2.0.2](https://github.com/nullplatform/tofu-modules/compare/v2.0.1...v2.0.2) (2026-05-04)


### Bug Fixes

* **istio:** add OCI LoadBalancer subnet annotation support ([#317](https://github.com/nullplatform/tofu-modules/issues/317)) ([4427b61](https://github.com/nullplatform/tofu-modules/commit/4427b61229b4ca996c95d7dfb839a1fed9340e9d))

## [2.0.1](https://github.com/nullplatform/tofu-modules/compare/v2.0.0...v2.0.1) (2026-05-04)


### Reverts

* release 2.0.0 and feat eks-gateway-rules ([#318](https://github.com/nullplatform/tofu-modules/issues/318), [#314](https://github.com/nullplatform/tofu-modules/issues/314)) ([#319](https://github.com/nullplatform/tofu-modules/issues/319)) ([167304f](https://github.com/nullplatform/tofu-modules/commit/167304f6023dbfe886490743b019421c46707615))

## [1.56.2](https://github.com/nullplatform/tofu-modules/compare/v1.56.1...v1.56.2) (2026-04-30)


### Bug Fixes

* **cert_manager,external_dns:** move cross-variable validations to terraform_data preconditions ([#315](https://github.com/nullplatform/tofu-modules/issues/315)) ([a213e35](https://github.com/nullplatform/tofu-modules/commit/a213e357ddeef15d364e11e64ed5b4615efdd8f8))

## [1.56.1](https://github.com/nullplatform/tofu-modules/compare/v1.56.0...v1.56.1) (2026-04-29)


### Bug Fixes

* **external_dns:** move cross-variable validations to terraform_data preconditions ([#310](https://github.com/nullplatform/tofu-modules/issues/310)) ([c4f010e](https://github.com/nullplatform/tofu-modules/commit/c4f010e118ac57f9a1c4247082f48d907de23f16))

## [1.56.0](https://github.com/nullplatform/tofu-modules/compare/v1.55.0...v1.56.0) (2026-04-28)


### Features

* **nullplatform/asset/ecr:** add ecr:SetRepositoryPolicy to manager policy ([#307](https://github.com/nullplatform/tofu-modules/issues/307)) ([a0520b5](https://github.com/nullplatform/tofu-modules/commit/a0520b574b7fede83ea4bc98f067fa3db32b17d9))


### Bug Fixes

* **nullplatform/asset/ecr:** remove unsupported dimensions variable ([#308](https://github.com/nullplatform/tofu-modules/issues/308)) ([6caa947](https://github.com/nullplatform/tofu-modules/commit/6caa947128a691aeb2d3ebb5e41467ec8322b13e))

## [1.55.0](https://github.com/nullplatform/tofu-modules/compare/v1.54.1...v1.55.0) (2026-04-27)


### Features

* **nullplatform/scope_definition:** add extra_visible_to_nrns for org-wide sharing ([#304](https://github.com/nullplatform/tofu-modules/issues/304)) ([b52d0f0](https://github.com/nullplatform/tofu-modules/commit/b52d0f0139f8877262ea4fee3475239a93dd1bc3))


### Bug Fixes

* **nullplatform/scope_definition:** ignore_changes on scope_type provider_type and status ([#305](https://github.com/nullplatform/tofu-modules/issues/305)) ([895ced0](https://github.com/nullplatform/tofu-modules/commit/895ced0eb58fa7972cbc942e236f4e601d7d69fc))

## [1.54.1](https://github.com/nullplatform/tofu-modules/compare/v1.54.0...v1.54.1) (2026-04-23)


### Bug Fixes

* **base:** remove dangerous helm release options ([#302](https://github.com/nullplatform/tofu-modules/issues/302)) ([66cdd18](https://github.com/nullplatform/tofu-modules/commit/66cdd180c6f253990891c82aa2c675b2846072a0))

## [1.54.0](https://github.com/nullplatform/tofu-modules/compare/v1.53.1...v1.54.0) (2026-04-22)


### Features

* add ebs and storage class for eks ([#298](https://github.com/nullplatform/tofu-modules/issues/298)) ([8c00ba3](https://github.com/nullplatform/tofu-modules/commit/8c00ba3b67a6ca1960a70c04c9108c5df2edd3f3))


### Bug Fixes

* **ci:** skip branch validation and commitlint for release-please branches ([#300](https://github.com/nullplatform/tofu-modules/issues/300)) ([ce771a5](https://github.com/nullplatform/tofu-modules/commit/ce771a53de110a837d8c9fb47a671e172145a0cf))
* **ci:** skip deleted modules in readme generation ([#301](https://github.com/nullplatform/tofu-modules/issues/301)) ([5f74c38](https://github.com/nullplatform/tofu-modules/commit/5f74c382add33acc33b5e8d143d837f1ebd1e902))

## [1.53.1](https://github.com/nullplatform/tofu-modules/compare/v1.53.0...v1.53.1) (2026-04-21)


### Bug Fixes

* **infra:** security hardening, DNS test fixes, WI docs and AVP revert ([#295](https://github.com/nullplatform/tofu-modules/issues/295)) ([d5982fe](https://github.com/nullplatform/tofu-modules/commit/d5982fe6abe9cf687cb1abb0e778d9c53535ab8c))

## [1.53.0](https://github.com/nullplatform/tofu-modules/compare/v1.52.4...v1.53.0) (2026-04-20)


### Features

* add scope_configuration module ([#271](https://github.com/nullplatform/tofu-modules/issues/271)) ([a49e943](https://github.com/nullplatform/tofu-modules/commit/a49e943f0159e5b0808cd616f892252f32402183))

## [1.52.4](https://github.com/nullplatform/tofu-modules/compare/v1.52.3...v1.52.4) (2026-04-16)


### Bug Fixes

* **nullplatform:** add dimensions variable and eks balancer improvements ([#290](https://github.com/nullplatform/tofu-modules/issues/290)) ([e38d07e](https://github.com/nullplatform/tofu-modules/commit/e38d07ef2515867747518d43a86af1550e91d5e9))

## [1.52.3](https://github.com/nullplatform/tofu-modules/compare/v1.52.2...v1.52.3) (2026-04-10)


### Bug Fixes

* remove provider ([#287](https://github.com/nullplatform/tofu-modules/issues/287)) ([6cd6ef0](https://github.com/nullplatform/tofu-modules/commit/6cd6ef0d5a60b6ec56d3561a51e803a37b4e8a1c))

## [1.52.2](https://github.com/nullplatform/tofu-modules/compare/v1.52.1...v1.52.2) (2026-04-09)


### Bug Fixes

* remove provider ([#285](https://github.com/nullplatform/tofu-modules/issues/285)) ([65a31b1](https://github.com/nullplatform/tofu-modules/commit/65a31b14ace78620d52c89856f2b96e10ae36a02))

## [1.52.1](https://github.com/nullplatform/tofu-modules/compare/v1.52.0...v1.52.1) (2026-04-07)


### Bug Fixes

* **external_dns:** change default sources and policy ([#282](https://github.com/nullplatform/tofu-modules/issues/282)) ([50e8cde](https://github.com/nullplatform/tofu-modules/commit/50e8cded7ae466aebb8894c6efce656bb00667f5))
* **security:** resolve cluster SG from data source instead of variable ([#284](https://github.com/nullplatform/tofu-modules/issues/284)) ([a816f55](https://github.com/nullplatform/tofu-modules/commit/a816f550620506e9b489ac1593e4de87a2a536f2))

## [1.52.0](https://github.com/nullplatform/tofu-modules/compare/v1.51.0...v1.52.0) (2026-04-07)


### Features

* **cert-manager:** add Azure Workload Identity support ([#272](https://github.com/nullplatform/tofu-modules/issues/272)) ([800249c](https://github.com/nullplatform/tofu-modules/commit/800249caad39e4728d293cd70ecf612b3a1c8cc5))


### Bug Fixes

* **security:** change gateway_port default from 8443 to 443 ([#281](https://github.com/nullplatform/tofu-modules/issues/281)) ([6c5fc5c](https://github.com/nullplatform/tofu-modules/commit/6c5fc5c7a755ece4bb4befe040d33028ec761d3a))

## [1.51.0](https://github.com/nullplatform/tofu-modules/compare/v1.50.0...v1.51.0) (2026-04-05)


### Features

* **service-definition:** add local filesystem provider for spec loading ([#278](https://github.com/nullplatform/tofu-modules/issues/278)) ([f24d7c9](https://github.com/nullplatform/tofu-modules/commit/f24d7c93be4415d9fd38bb8975fed08fcf538ee0))

## [1.50.0](https://github.com/nullplatform/tofu-modules/compare/v1.49.0...v1.50.0) (2026-03-31)


### Features

* **api-key:** add custom_grants support for multi-NRN grants ([#276](https://github.com/nullplatform/tofu-modules/issues/276)) ([ce70c59](https://github.com/nullplatform/tofu-modules/commit/ce70c59cec7aaa3f072a6c54d1e82f238df00928))
* eks version ([#270](https://github.com/nullplatform/tofu-modules/issues/270)) ([8bf801e](https://github.com/nullplatform/tofu-modules/commit/8bf801e2edaee0e0c6b3ed70197342831b192623))

## [1.49.0](https://github.com/nullplatform/tofu-modules/compare/v1.48.3...v1.49.0) (2026-03-30)


### Features

* **scope-definition:** add description field to nullplatform_service_specification ([#273](https://github.com/nullplatform/tofu-modules/issues/273)) ([f9ee6ea](https://github.com/nullplatform/tofu-modules/commit/f9ee6ea670260874899aa0620eaf0ef19fb04389))

## [1.48.3](https://github.com/nullplatform/tofu-modules/compare/v1.48.2...v1.48.3) (2026-03-27)


### Bug Fixes

* add missing description and type fields to module variables ([#268](https://github.com/nullplatform/tofu-modules/issues/268)) ([36faf96](https://github.com/nullplatform/tofu-modules/commit/36faf96018e4ce5fc618761fc1b41e55f0537754))

## [1.48.2](https://github.com/nullplatform/tofu-modules/compare/v1.48.1...v1.48.2) (2026-03-27)


### Bug Fixes

* **eks:** auth mode validation and s3 secure transport policy ([#266](https://github.com/nullplatform/tofu-modules/issues/266)) ([3a96b54](https://github.com/nullplatform/tofu-modules/commit/3a96b549d1d771c9c289d96aaf039261695ab92f))

## [1.48.1](https://github.com/nullplatform/tofu-modules/compare/v1.48.0...v1.48.1) (2026-03-27)


### Bug Fixes

* **ci:** restore git permissions after secondary checkout ([#264](https://github.com/nullplatform/tofu-modules/issues/264)) ([a1d81a5](https://github.com/nullplatform/tofu-modules/commit/a1d81a5a8d4ece8f8082e0eb9f60c1617c926b9c))

## [1.48.0](https://github.com/nullplatform/tofu-modules/compare/v1.47.0...v1.48.0) (2026-03-26)


### Features

* do not require org nrn ([#261](https://github.com/nullplatform/tofu-modules/issues/261)) ([25d5a5b](https://github.com/nullplatform/tofu-modules/commit/25d5a5befe31ca27dcc86d2000281e339e44adbc))
* **scope-definition:** add optional scope configuration support ([#254](https://github.com/nullplatform/tofu-modules/issues/254)) ([b585706](https://github.com/nullplatform/tofu-modules/commit/b585706f43007d0467d9ab2f3fac7976283d6ca8))


### Bug Fixes

* add terraform-docs step to release PR generation flow ([#262](https://github.com/nullplatform/tofu-modules/issues/262)) ([5a35267](https://github.com/nullplatform/tofu-modules/commit/5a35267bf7c503b8a73c83ab1d3d2ac7904f1d6c))

## [1.47.0](https://github.com/nullplatform/tofu-modules/compare/v1.46.0...v1.47.0) (2026-03-26)


### Features

* **vpc:** export security group IDs as output ([#258](https://github.com/nullplatform/tofu-modules/issues/258)) ([7509399](https://github.com/nullplatform/tofu-modules/commit/750939944c9c13b2e4e6447587173e10a86d5f27))

## [1.46.0](https://github.com/nullplatform/tofu-modules/compare/v1.45.0...v1.46.0) (2026-03-20)


### Features

* **nullplatform/cloud/aws/vpc:** implement aws-networking-configuration provider config ([#255](https://github.com/nullplatform/tofu-modules/issues/255)) ([3c3439b](https://github.com/nullplatform/tofu-modules/commit/3c3439b5ddde154636b696404169d0a0117e3262))

## [1.45.0](https://github.com/nullplatform/tofu-modules/compare/v1.44.0...v1.45.0) (2026-03-19)


### Features

* **service:** add support to gitlab ([#249](https://github.com/nullplatform/tofu-modules/issues/249)) ([1d41de6](https://github.com/nullplatform/tofu-modules/commit/1d41de6c312008f82a77bc51b4d27962d9c825d0))

## [1.44.0](https://github.com/nullplatform/tofu-modules/compare/v1.43.0...v1.44.0) (2026-03-17)


### Features

* support to different cni of oke ([#250](https://github.com/nullplatform/tofu-modules/issues/250)) ([9905b57](https://github.com/nullplatform/tofu-modules/commit/9905b57ab87ba05dc8ba2f7980eea337d36885db))

## [1.43.0](https://github.com/nullplatform/tofu-modules/compare/v1.42.0...v1.43.0) (2026-03-09)


### Features

* **backend:** add optional KMS encryption and IAM bucket policy ([#246](https://github.com/nullplatform/tofu-modules/issues/246)) ([1af61bd](https://github.com/nullplatform/tofu-modules/commit/1af61bd8f2c47c70d0261184d91648c31d9103a8))

## [1.42.0](https://github.com/nullplatform/tofu-modules/compare/v1.41.1...v1.42.0) (2026-03-04)


### Features

* **eks:** expose control plane logging configuration ([#242](https://github.com/nullplatform/tofu-modules/issues/242)) ([322d3f6](https://github.com/nullplatform/tofu-modules/commit/322d3f626354bd285687141c43c8883b97fe4d49))

## [1.41.1](https://github.com/nullplatform/tofu-modules/compare/v1.41.0...v1.41.1) (2026-03-03)


### Bug Fixes

* delete conflicting aws provider from backend module ([#240](https://github.com/nullplatform/tofu-modules/issues/240)) ([aa6cb87](https://github.com/nullplatform/tofu-modules/commit/aa6cb877e112590c1048bae712aa980236d513ba))

## [1.41.0](https://github.com/nullplatform/tofu-modules/compare/v1.40.0...v1.41.0) (2026-02-27)


### Features

* **aws-backend:** make backend module compliant with OpenTofu S3 backend docs ([#238](https://github.com/nullplatform/tofu-modules/issues/238)) ([d494c20](https://github.com/nullplatform/tofu-modules/commit/d494c20153232076fbd7ad6978dd501938b18284))

## [1.40.0](https://github.com/nullplatform/tofu-modules/compare/v1.39.0...v1.40.0) (2026-02-27)


### Features

* add eks_cluster_primary_security_group_id output ([#236](https://github.com/nullplatform/tofu-modules/issues/236)) ([46412f8](https://github.com/nullplatform/tofu-modules/commit/46412f809fac72cceeb8fd918435ef029cb4852e))

## [1.39.0](https://github.com/nullplatform/tofu-modules/compare/v1.38.3...v1.39.0) (2026-02-27)


### Features

* add additional_policies variable to agent IAM module ([#233](https://github.com/nullplatform/tofu-modules/issues/233)) ([7762406](https://github.com/nullplatform/tofu-modules/commit/77624065a5686d00be0355db014a8dd738858a8c))
* add extra_envs variable to agent module ([#229](https://github.com/nullplatform/tofu-modules/issues/229)) ([996b24f](https://github.com/nullplatform/tofu-modules/commit/996b24fbdd044b5483387deff1b56ff0b7375520))

## [1.38.3](https://github.com/nullplatform/tofu-modules/compare/v1.38.2...v1.38.3) (2026-02-26)


### Bug Fixes

* **security,base:** add health check toggle, ALB-to-pod rules, and gateway fixes ([#230](https://github.com/nullplatform/tofu-modules/issues/230)) ([f60a1a5](https://github.com/nullplatform/tofu-modules/commit/f60a1a5bb3752693c15da880ba1b3c855a129299))

## [1.38.2](https://github.com/nullplatform/tofu-modules/compare/v1.38.1...v1.38.2) (2026-02-25)


### Bug Fixes

* actions ([#227](https://github.com/nullplatform/tofu-modules/issues/227)) ([1bff3ae](https://github.com/nullplatform/tofu-modules/commit/1bff3ae87930036fbbceee00a3918f362846ece1))

## [1.38.1](https://github.com/nullplatform/tofu-modules/compare/v1.38.0...v1.38.1) (2026-02-25)


### Bug Fixes

* add push release-please ([#225](https://github.com/nullplatform/tofu-modules/issues/225)) ([1803560](https://github.com/nullplatform/tofu-modules/commit/1803560f13001b309fe0a04e77a28da1cd8d0fbe))

## [1.38.0](https://github.com/nullplatform/tofu-modules/compare/v1.37.0...v1.38.0) (2026-02-25)


### Features

* edit readme ([#222](https://github.com/nullplatform/tofu-modules/issues/222)) ([4f94816](https://github.com/nullplatform/tofu-modules/commit/4f94816cb9bdbbe86b14ef8709e39f59ac34f8c2))


### Bug Fixes

* use configurable branch for notification channel template URL ([#224](https://github.com/nullplatform/tofu-modules/issues/224)) ([825343d](https://github.com/nullplatform/tofu-modules/commit/825343d9ad562cb2a48e6c207175d2ce7276112e))

## [1.37.0](https://github.com/nullplatform/tofu-modules/compare/v1.36.0...v1.37.0) (2026-02-24)


### Features

* rename route53 to dns and add diagnose actions to scope definition ([#215](https://github.com/nullplatform/tofu-modules/issues/215)) ([a40c98b](https://github.com/nullplatform/tofu-modules/commit/a40c98b9d3a092cc6eb132b770edf11c3f225118))

## [1.36.0](https://github.com/nullplatform/tofu-modules/compare/v1.35.0...v1.36.0) (2026-02-23)


### Features

* container orchestration ([#216](https://github.com/nullplatform/tofu-modules/issues/216)) ([1a87622](https://github.com/nullplatform/tofu-modules/commit/1a8762245f86762aec6fc300297170cf454e9190))

## [1.35.0](https://github.com/nullplatform/tofu-modules/compare/v1.34.0...v1.35.0) (2026-02-19)


### Features

* oci test ([#213](https://github.com/nullplatform/tofu-modules/issues/213)) ([33594c7](https://github.com/nullplatform/tofu-modules/commit/33594c7ffcb07f79ecc914bbbd482bedde9dae08))

## [1.34.0](https://github.com/nullplatform/tofu-modules/compare/v1.33.1...v1.34.0) (2026-02-13)


### Features

* **ci:** integrate AI readme generation into Release Please workflow ([#209](https://github.com/nullplatform/tofu-modules/issues/209)) ([5ea8de5](https://github.com/nullplatform/tofu-modules/commit/5ea8de5726e89330ac4141e94726740fc0f76224))


### Bug Fixes

* **ci:** update readme versions to release target and exclude root README ([#211](https://github.com/nullplatform/tofu-modules/issues/211)) ([2b70f1b](https://github.com/nullplatform/tofu-modules/commit/2b70f1bf569d62b8272afdc425c5819566bdc583))

## [1.33.1](https://github.com/nullplatform/tofu-modules/compare/v1.33.0...v1.33.1) (2026-02-13)


### Bug Fixes

* **ci:** pass secrets to readme-generator workflow ([#207](https://github.com/nullplatform/tofu-modules/issues/207)) ([a99fa51](https://github.com/nullplatform/tofu-modules/commit/a99fa5104bf79ed5bf1512e7d23befa126d93133))
* **ci:** remove push trigger from tofu-test workflow ([#205](https://github.com/nullplatform/tofu-modules/issues/205)) ([aef2384](https://github.com/nullplatform/tofu-modules/commit/aef23846f41fded075b0b54370032f1e5f24c317))

## [1.33.0](https://github.com/nullplatform/tofu-modules/compare/v1.32.1...v1.33.0) (2026-02-13)


### Features

* **ci:** enable AI readme generator workflow ([#203](https://github.com/nullplatform/tofu-modules/issues/203)) ([5ed8c84](https://github.com/nullplatform/tofu-modules/commit/5ed8c8492cc0825a4b8094b63f35e795da37f833))

## [1.32.1](https://github.com/nullplatform/tofu-modules/compare/v1.32.0...v1.32.1) (2026-02-10)


### Bug Fixes

* replace deprecated data.aws_region.current.name with .region ([5e90e4a](https://github.com/nullplatform/tofu-modules/commit/5e90e4a7e8eae1a99ba28cb9452b7bcbed106430))
* replace deprecated data.aws_region.current.name with .region ([#201](https://github.com/nullplatform/tofu-modules/issues/201)) ([0ba762b](https://github.com/nullplatform/tofu-modules/commit/0ba762b9daf66346d522ea8faeb7eee9b8e0e3ad))

## [1.32.0](https://github.com/nullplatform/tofu-modules/compare/v1.31.2...v1.32.0) (2026-02-04)


### Features

* OCI security list auto-management and namespace race condition fix ([#197](https://github.com/nullplatform/tofu-modules/issues/197)) ([3d2a723](https://github.com/nullplatform/tofu-modules/commit/3d2a723cce84718f9e23c140fbad8b26855f00e5))

## [1.31.2](https://github.com/nullplatform/tofu-modules/compare/v1.31.1...v1.31.2) (2026-02-03)


### Bug Fixes

* improve vpc variable descriptions for clarity ([#194](https://github.com/nullplatform/tofu-modules/issues/194)) ([a165d43](https://github.com/nullplatform/tofu-modules/commit/a165d43eecb13d3677d847425947c826fda18bd4))

## [1.31.1](https://github.com/nullplatform/tofu-modules/compare/v1.31.0...v1.31.1) (2026-02-03)


### Bug Fixes

* disable readme version update temporarily ([#192](https://github.com/nullplatform/tofu-modules/issues/192)) ([58072e7](https://github.com/nullplatform/tofu-modules/commit/58072e7bf5c5da92c153a91290cf084704c056ce))

## [1.31.0](https://github.com/nullplatform/tofu-modules/compare/v1.30.1...v1.31.0) (2026-02-03)


### Features

* add istio security groups ([#190](https://github.com/nullplatform/tofu-modules/issues/190)) ([5e06e8c](https://github.com/nullplatform/tofu-modules/commit/5e06e8c5c8737c89c3081e85c9445f123a3d3de3))

## [1.30.1](https://github.com/nullplatform/tofu-modules/compare/v1.30.0...v1.30.1) (2026-02-03)


### Bug Fixes

* **code-repository:** fix version ([c7a371b](https://github.com/nullplatform/tofu-modules/commit/c7a371bd2995eef9abbde98de9616edd32120a5a))
* **code-repository:** fix version ([eaa3117](https://github.com/nullplatform/tofu-modules/commit/eaa3117f6f4d467bbb298a3f0d056903f522ebd2))
* **tofu:** resolve conflicts ([57ef623](https://github.com/nullplatform/tofu-modules/commit/57ef623285f2515428877880f4d014ca125ea443))

## [1.30.0](https://github.com/nullplatform/tofu-modules/compare/v1.29.0...v1.30.0) (2026-02-03)


### Features

* **613:** add support cert manager for oci ([#152](https://github.com/nullplatform/tofu-modules/issues/152)) ([1282171](https://github.com/nullplatform/tofu-modules/commit/12821712e781ae1b976feeafa6f29b4be0abb4c4))
* add image_tag var ([87b8758](https://github.com/nullplatform/tofu-modules/commit/87b87588e38433f5cec4888e76303441fc36258d))
* add pre-configured api_key modules for agent, scope and service notifications ([d5d1d76](https://github.com/nullplatform/tofu-modules/commit/d5d1d7622cab8b8905ee6ddf89a39e25a3a103b5))
* add support for aro ingress controller ([6fe2813](https://github.com/nullplatform/tofu-modules/commit/6fe2813070cd1a91f3e5221497bcbada4a390868))
* add support to prometheus operator ([5e85aa1](https://github.com/nullplatform/tofu-modules/commit/5e85aa1bc1c49c926d1747ddd670d046b4d7e5d6))
* add validatation cloud provider ([f1880ad](https://github.com/nullplatform/tofu-modules/commit/f1880ad1d05199dd7e19d37eef5468e5c2148e14))
* **aent:** add init_scripts ([4b91906](https://github.com/nullplatform/tofu-modules/commit/4b919060f52551a775fa4681c4e0a138be7b59a4))
* **aent:** add init_scripts ([e806f3f](https://github.com/nullplatform/tofu-modules/commit/e806f3fa026a26659d70a3ecbd9940b215e4527b))
* **aent:** delete unknow args ([8f3bffc](https://github.com/nullplatform/tofu-modules/commit/8f3bffc2e393049095c480747b20ff41c41e3f91))
* **agent:** add azure config to agent ([c27d6a5](https://github.com/nullplatform/tofu-modules/commit/c27d6a5c8c506296a114268070191e558f69fa1c))
* **agent:** add azure to agent ([0bde56c](https://github.com/nullplatform/tofu-modules/commit/0bde56cf16e18934d419d8185ef40007fc4cad61))
* **agent:** add config external-dns to aws config ([3d69436](https://github.com/nullplatform/tofu-modules/commit/3d694365764e92a23a0c1f2c2a076c644801d2d0))
* **agent:** add config external-dns to aws config ([#105](https://github.com/nullplatform/tofu-modules/issues/105)) ([1a828f9](https://github.com/nullplatform/tofu-modules/commit/1a828f97f671ea4dfcdf34bb49ee7e21ec5dac43))
* **agent:** add config for azure ([23da9fd](https://github.com/nullplatform/tofu-modules/commit/23da9fdb8aaa136781d7841c935f5dbb6f2f2577))
* **agent:** add multi cloud ([adbaa97](https://github.com/nullplatform/tofu-modules/commit/adbaa976964f8531cdf372985378e82ff225375a))
* **agent:** fix cert-manager name templates ([a3913db](https://github.com/nullplatform/tofu-modules/commit/a3913dbe5e2737e724a1c7c561c33ab4dd558a8c))
* **agent:** fix image tag variable ([667da65](https://github.com/nullplatform/tofu-modules/commit/667da65400dc18b5758679dd724c0de6b3586ab5))
* **agent:** fix readme ([96faf72](https://github.com/nullplatform/tofu-modules/commit/96faf7202f3d61b276a80744db80f538f4fa2369))
* **agent:** fix template default ([dc225b5](https://github.com/nullplatform/tofu-modules/commit/dc225b5a1c16a7f6fc1e29537ad4dc74df76dca1))
* **agent:** fix template default ([9ac324c](https://github.com/nullplatform/tofu-modules/commit/9ac324c114baa4be482d06779f067b9c10dff051))
* **agent:** move identical variables to global configuration ([2b78254](https://github.com/nullplatform/tofu-modules/commit/2b78254ab4d16251ac3d1c4504189b5ce3201841))
* **agent:** move image-tag variable ([f9ac77b](https://github.com/nullplatform/tofu-modules/commit/f9ac77b09422040b97b25609032afc56373b572d))
* **agent:** move image-tag variable ([8c0c483](https://github.com/nullplatform/tofu-modules/commit/8c0c483592acd44ada02c81ea4346f2716c8696f))
* **agent:** reactor cert-manager ([36026dd](https://github.com/nullplatform/tofu-modules/commit/36026ddf51b2859de480a9882a9caffa6ada6bda))
* **agent:** tofu fmt ([e5aa787](https://github.com/nullplatform/tofu-modules/commit/e5aa787583afb204ce32e4b22873bcfa1297d997))
* aks acr integration ([#120](https://github.com/nullplatform/tofu-modules/issues/120)) ([e2237b6](https://github.com/nullplatform/tofu-modules/commit/e2237b608ee9ccfabb40582582ab0e664640e13a))
* **aro:** added google and cloudflare ns for txt record validation ([6714185](https://github.com/nullplatform/tofu-modules/commit/67141853de441661f6a025d6ced308364334afd7))
* **auth:** add output authorization module ([b3f616c](https://github.com/nullplatform/tofu-modules/commit/b3f616c086f4994546ed9526a319910e6f305f28))
* **aws-eks:** add private access to k8s API ([7d971ad](https://github.com/nullplatform/tofu-modules/commit/7d971adae341ae920b93d0d71a01705de364be90))
* **aws-iam:** add aws iam module ([8f53196](https://github.com/nullplatform/tofu-modules/commit/8f53196411950664824cd1a4baece7fa8c986df4))
* **aws-vpc:** disable public ip to EC2 ([973f1bc](https://github.com/nullplatform/tofu-modules/commit/973f1bc600fba7b2aac7450604c3b48086674fe2))
* **aws:** fix cloud aws domain_name ([60eabd3](https://github.com/nullplatform/tofu-modules/commit/60eabd39746c762b63709af2e825b0c92e1ea43f))
* **azure:** Add private DNS zone module ([813cad3](https://github.com/nullplatform/tofu-modules/commit/813cad3709d212cc3d78bab5000261f8afec2aa4))
* **azure:** Add private DNS zone module ([#90](https://github.com/nullplatform/tofu-modules/issues/90)) ([5d4399e](https://github.com/nullplatform/tofu-modules/commit/5d4399ea5f1823cc5d96c1075083b74d426b4ff1))
* **azure:** unify variable names and update module conventions ([41d4f3b](https://github.com/nullplatform/tofu-modules/commit/41d4f3b36ef6d6e072358321b41884139c0ed82b))
* **azure:** unify variable names and update module conventions ([#162](https://github.com/nullplatform/tofu-modules/issues/162)) ([d8bccf1](https://github.com/nullplatform/tofu-modules/commit/d8bccf17878008538978d2127e678364f988ff34))
* **base:** security and nrn tags ([#160](https://github.com/nullplatform/tofu-modules/issues/160)) ([2ad4b2f](https://github.com/nullplatform/tofu-modules/commit/2ad4b2f9227b89032d5a2259a513a3a75a14014f))
* **cert manager:** add support namespace name for cert manager ([d44f7c7](https://github.com/nullplatform/tofu-modules/commit/d44f7c76e56021c7a1153b15058e984062b2c3fd))
* **cert-manager:** add aws support ([858e346](https://github.com/nullplatform/tofu-modules/commit/858e3464fa74de5f64e67fcfe60bf5c6199cb177))
* **cert-manager:** fix version helm cert manage ([79796a8](https://github.com/nullplatform/tofu-modules/commit/79796a897ac3ea82da053a8c3aeaf888a751e7a6))
* **cert-manager:** normalize naming to helm ([b8e9e7b](https://github.com/nullplatform/tofu-modules/commit/b8e9e7b3fbebc5d3a18f078aa5a6162f3ba46758))
* **cert-manager:** separate providier ([9e8bc7b](https://github.com/nullplatform/tofu-modules/commit/9e8bc7b9f5d1b2833bc2e5ea6ae6e652b5316f2b))
* **cert-manager:** separate providier ([0888dbe](https://github.com/nullplatform/tofu-modules/commit/0888dbe387d95f575d413e209b46d2729c440330))
* **cert-manager:** separate providier ([cd7e81e](https://github.com/nullplatform/tofu-modules/commit/cd7e81e19e4af189de60e8f6616a98b89afbf743))
* **cert-manager:** separate providier ([f39fa84](https://github.com/nullplatform/tofu-modules/commit/f39fa84282b43c90fd87d9f92c3521e34b21e5ec))
* **cert-manager:** separate providier ([a2dfadb](https://github.com/nullplatform/tofu-modules/commit/a2dfadbdeacde84783ea9cbd0d1563fbaae6c1ba))
* **cert-manager:** separate providier ([882933b](https://github.com/nullplatform/tofu-modules/commit/882933b73b6dd60cc83396611d7b79fce8bd1e01))
* **cert-manager:** separate providier ([3bd79db](https://github.com/nullplatform/tofu-modules/commit/3bd79dbd7361014d475da29812972a057ecce508))
* **cert-manager:** separate providier ([b51fec9](https://github.com/nullplatform/tofu-modules/commit/b51fec9cf71f0d628de177ead342b86765b422f7))
* **cert-manager:** update varsion cert manager ([46b388e](https://github.com/nullplatform/tofu-modules/commit/46b388e4b0f891bdbbc5e97c3445afb225175d71))
* **chart:** new version of charts ([#122](https://github.com/nullplatform/tofu-modules/issues/122)) ([83a8b39](https://github.com/nullplatform/tofu-modules/commit/83a8b399b836ca053fe8fc7b8689d1c198cd4e32))
* **customers-aws-image:** update readme ([f367a8f](https://github.com/nullplatform/tofu-modules/commit/f367a8f4e6cc303958e02d76c6ff1197b05d919e))
* edit readme ([#63](https://github.com/nullplatform/tofu-modules/issues/63)) ([12cb339](https://github.com/nullplatform/tofu-modules/commit/12cb339e7bf54de460251abb328da95de54e5d39))
* **esternal-dns:** resolve conflicts ([4f71b63](https://github.com/nullplatform/tofu-modules/commit/4f71b6359456c3c4e201deec7aed30c6b72092bd))
* **external-dns:** add config to aws ([0b492b8](https://github.com/nullplatform/tofu-modules/commit/0b492b8f5d84e170fff52a856e63bd199bc7d7ee))
* **external-dns:** add validation to variables ([c4c3e36](https://github.com/nullplatform/tofu-modules/commit/c4c3e364923802d118ab7557ce545f356bb59275))
* **external-dns:** add validation to variables ([d091739](https://github.com/nullplatform/tofu-modules/commit/d0917390351562ac3449e4f562661295f3ce58fc))
* **external-dns:** delete google provider ([94cf414](https://github.com/nullplatform/tofu-modules/commit/94cf41421a233876cbc133e2ff855dee39c0520f))
* **external-dns:** fix init script ([a2c35fd](https://github.com/nullplatform/tofu-modules/commit/a2c35fd598cc57e212cf6e9b18e52ad6d5387224))
* **externaldns:** support multi external dns ([#97](https://github.com/nullplatform/tofu-modules/issues/97)) ([3ddbd8e](https://github.com/nullplatform/tofu-modules/commit/3ddbd8ebf152722be693539493229a6f6098a27c))
* **gcp:** unify variable names and rename modules for consistency ([3a619f8](https://github.com/nullplatform/tofu-modules/commit/3a619f8a096e01f295b83d63bed3294b07c04fc8))
* I'm adding support for Prometheus Operator ([f1c6e08](https://github.com/nullplatform/tofu-modules/commit/f1c6e080b1be49f575e625202c72a6aa03011ea9))
* I'm adding support for Prometheus Operator ([9e1db19](https://github.com/nullplatform/tofu-modules/commit/9e1db198732650b24e06e76592765c647b0d35b5))
* I'm adding support for Prometheus Operator ([11557ea](https://github.com/nullplatform/tofu-modules/commit/11557eabc0950e07b216e7c4eb7fb78a8b48dd8c))
* **infra:** add v1 to namespace external dns ([ae35596](https://github.com/nullplatform/tofu-modules/commit/ae3559643f72bd3f8f188dfc215e449fae70d813))
* introduce api_key module for unified API key management  ([#155](https://github.com/nullplatform/tofu-modules/issues/155)) ([aded8a6](https://github.com/nullplatform/tofu-modules/commit/aded8a6b048590d2427f8072e419edd91af83064))
* **main:** add PR to execute linter& docs ([81ebff6](https://github.com/nullplatform/tofu-modules/commit/81ebff67c08200b31b55ba6974d31f4b6a245b57))
* **main:** rollback ([1681548](https://github.com/nullplatform/tofu-modules/commit/16815482cd040b4e4ba4259b4342c7bafb3be98a))
* **nullplatform-base:** update version ([a872b6f](https://github.com/nullplatform/tofu-modules/commit/a872b6f5e3875b6988b2b432065b7ce819644555))
* **oci:** add support for oci ([#146](https://github.com/nullplatform/tofu-modules/issues/146)) ([ffaa72d](https://github.com/nullplatform/tofu-modules/commit/ffaa72d6d529ef168a422b7a4242a80a56920104))
* **oci:** cloud provider ([#175](https://github.com/nullplatform/tofu-modules/issues/175)) ([bcdc2b5](https://github.com/nullplatform/tofu-modules/commit/bcdc2b55818859d660c5694a4bc20c051b9e6563))
* **pre-commit:** add conventional commits validation ([8612274](https://github.com/nullplatform/tofu-modules/commit/8612274595c33c6e14f8d55b33b38c907503962d))
* **promnetheus:** edit variables ([#56](https://github.com/nullplatform/tofu-modules/issues/56)) ([45ddc88](https://github.com/nullplatform/tofu-modules/commit/45ddc880afc48a4f93de6f132603ad3a4e73dfb1))
* **provider:** add support for azure devops ([#133](https://github.com/nullplatform/tofu-modules/issues/133)) ([e0125d9](https://github.com/nullplatform/tofu-modules/commit/e0125d921a288f866623661caf30d95be592e77d))
* **release:** edit yaml release ([#58](https://github.com/nullplatform/tofu-modules/issues/58)) ([b50b97e](https://github.com/nullplatform/tofu-modules/commit/b50b97ed0212e6cded7596ed5c91d2f7d75ea218))
* **scope definition:** edit lifecycle ([96d482a](https://github.com/nullplatform/tofu-modules/commit/96d482a1ac1e3c75598ed43c65835add866b23d5))
* **scope-definition-agent:** fix data http templates ([f89a4ef](https://github.com/nullplatform/tofu-modules/commit/f89a4ef56d5c281b8f3a2e993f1c14fbf3b59a4c))
* **scope-definition:** fix agent telemetry config ([#50](https://github.com/nullplatform/tofu-modules/issues/50)) ([cd59a81](https://github.com/nullplatform/tofu-modules/commit/cd59a81e4479d8761be1f4988e7d137dd7f126bf))
* **scope:** parameterize repository values ([#110](https://github.com/nullplatform/tofu-modules/issues/110)) ([297c1a3](https://github.com/nullplatform/tofu-modules/commit/297c1a3ed788faf13cc9ef76c9480ad2227db9dc))
* service definition and service association channel ([#121](https://github.com/nullplatform/tofu-modules/issues/121)) ([44e6a8e](https://github.com/nullplatform/tofu-modules/commit/44e6a8e35bf3ed9cf42b0cd090eae215e62ff71a))
* **tofu:** apply tofu fmt ([d2c4f80](https://github.com/nullplatform/tofu-modules/commit/d2c4f80a82d4e442ed5a7bdecdf94704e2447d3b))
* **tofu:** resolve conflicts ([61692e3](https://github.com/nullplatform/tofu-modules/commit/61692e3ec78365d96f9cec2eae419768731cf12b))
* **tofu:** run fmt ([371342b](https://github.com/nullplatform/tofu-modules/commit/371342bf77151e4f5c70e4e3a3a27c605af16454))


### Bug Fixes

* **acm:** fix logic ([cafffea](https://github.com/nullplatform/tofu-modules/commit/cafffea8c62d26716da2ad70564ccffc01c2f428))
* add disclaimer for registration_enabled usage ([ac1fd0a](https://github.com/nullplatform/tofu-modules/commit/ac1fd0a60b373656a922e5836a8f38fb5986e807))
* add validation for virtual_network_links ([76438d0](https://github.com/nullplatform/tofu-modules/commit/76438d08e1160f3d18e292f5bfa2c35ac7a3283e))
* added AZ private DNS variables ([8b2b714](https://github.com/nullplatform/tofu-modules/commit/8b2b7144d4a57f5a1ffaa5dbba3c851f769a92f9))
* **agent:** add extra-config variable ([1ef4815](https://github.com/nullplatform/tofu-modules/commit/1ef4815aff0c4a6ee10759de2ff4262e2955cfac))
* **agent:** add permission to verifiedpermissions ([7d2c50c](https://github.com/nullplatform/tofu-modules/commit/7d2c50cbf2afcbd16724723e3cb12e235af7ea11))
* **agent:** add permission to verifiedpermissions ([#145](https://github.com/nullplatform/tofu-modules/issues/145)) ([369012e](https://github.com/nullplatform/tofu-modules/commit/369012e79199a5f70d696a5f2dc082ed76d208b4))
* **agent:** fix repos extra variable ([dbda999](https://github.com/nullplatform/tofu-modules/commit/dbda999d04e6c5d2657653925f13b22ed952ec79))
* **agent:** fix values tmpl ([b1044bc](https://github.com/nullplatform/tofu-modules/commit/b1044bc4ce0ecb89c931cf12ef7520e55ca5633a))
* **agent:** fix values tmpl ([26721ab](https://github.com/nullplatform/tofu-modules/commit/26721ab656ec068f52b3d9945c1a15ab0c1acf4a))
* **agent:** fix values tmpl ([3640da2](https://github.com/nullplatform/tofu-modules/commit/3640da2316ed55630cda4b3f2700ba91bae0db0f))
* **agent:** fix var repo extra ([bf989fa](https://github.com/nullplatform/tofu-modules/commit/bf989faa6817e7c25407c93543a44a81633b8288))
* **agent:** refactor values agent ([46023a8](https://github.com/nullplatform/tofu-modules/commit/46023a8b68174e547695d7c3678d15b41fefffb3))
* **agent:** upgrade helm chart version ([596e05f](https://github.com/nullplatform/tofu-modules/commit/596e05f961ecd32fa8f00796f5f4cf4592cfd43b))
* **aks:** add network contributor ([0305ade](https://github.com/nullplatform/tofu-modules/commit/0305ade8dda6389a57e47cb4999abeb9e2362f5c))
* **aks:** add network contributor ([#114](https://github.com/nullplatform/tofu-modules/issues/114)) ([1542270](https://github.com/nullplatform/tofu-modules/commit/1542270b0f8a34ff52918bbdcbca42a75936f5e8))
* **alb-controller:** add perdiod sync variable ([f96191b](https://github.com/nullplatform/tofu-modules/commit/f96191bc4b7c4c7b1d15a55924dbc2128f2620a5))
* **alb-controller:** add policy to alb controller ([63596f3](https://github.com/nullplatform/tofu-modules/commit/63596f30cf3da80fbdf2a07b22dfaa3411c02d82))
* **alb-controller:** fix sa to v1 ([ab6f557](https://github.com/nullplatform/tofu-modules/commit/ab6f5574e047112dd5b5ea4a6067e6cd99f58c5f))
* **alb-controller:** fix sa to v1 ([8a9d1d3](https://github.com/nullplatform/tofu-modules/commit/8a9d1d3b083041d53fa3001c1ab51f549459fe4a))
* api key lifecycle ([#163](https://github.com/nullplatform/tofu-modules/issues/163)) ([beaa60f](https://github.com/nullplatform/tofu-modules/commit/beaa60fdcc527122acac669f78a8ccf10a687042))
* api key lifecycle ([#165](https://github.com/nullplatform/tofu-modules/issues/165)) ([86fd93e](https://github.com/nullplatform/tofu-modules/commit/86fd93e8be4569b41b43b791585260f3168425c7))
* **api_key:** add create_before_destroy to prevent service disruption ([7efc3ed](https://github.com/nullplatform/tofu-modules/commit/7efc3edb82945e50d39734eb1a1b0de6b29d58fc))
* **api_key:** rename backend.tf to providers.tf and add version constraint ([543b174](https://github.com/nullplatform/tofu-modules/commit/543b17409f56b8be9336fc67bef8f69475448d9c))
* **asset:** fix naming policies ([743e5ba](https://github.com/nullplatform/tofu-modules/commit/743e5ba5ea99b7fe5938b6a9a412d92cd8d840d4))
* **asset:** fix naming policies ([6ecff04](https://github.com/nullplatform/tofu-modules/commit/6ecff04b4825a93bb2b9e83d53c8e41e07f9691c))
* **aws-eks:** fix name varible ([2b178e1](https://github.com/nullplatform/tofu-modules/commit/2b178e11321408c165465c8b345d1acb36a26f63))
* **aws-region:** use .name instead of .region attribute in aws_region data source ([0d0912e](https://github.com/nullplatform/tofu-modules/commit/0d0912eab1a91b3d22cdf6e6f6b5116a1872c839))
* **aws-region:** use .name instead of .region attribute in aws_region data source ([#154](https://github.com/nullplatform/tofu-modules/issues/154)) ([7094878](https://github.com/nullplatform/tofu-modules/commit/7094878a5eabcd8838c9e2be967450e0028cb415))
* **azure-aks:** add role to vnet ([b40d33d](https://github.com/nullplatform/tofu-modules/commit/b40d33d4f80cbed3c552a5b4f7ac593c145ff5f3))
* **azure-aks:** principal_id variable ([6e3d54c](https://github.com/nullplatform/tofu-modules/commit/6e3d54c4bc00833161a03d4c65d0b9db8aba9b9f))
* **azure-aks:** principal_id variable ([6232bf0](https://github.com/nullplatform/tofu-modules/commit/6232bf0f44c7c99377b220f28895bd7a52039b35))
* **azure/vnet:** relax azurerm provider constraint to ~&gt; 4.0 ([a4985ec](https://github.com/nullplatform/tofu-modules/commit/a4985ec66da8a792cf31b443761caf117b3d88c4))
* **base-gateways:** add annottaion to LB use subnet private ([8e3b09e](https://github.com/nullplatform/tofu-modules/commit/8e3b09e0a57f0a86e0494145b69d8da0540123d7))
* **base-iam:** fix naming policies to multiple cluster ([c1d5701](https://github.com/nullplatform/tofu-modules/commit/c1d5701301797eb163c2cdbb05d194ba84201c85))
* **base:** adding gateway name parameter ([#139](https://github.com/nullplatform/tofu-modules/issues/139)) ([a47a299](https://github.com/nullplatform/tofu-modules/commit/a47a299a890570a2960b90195247de9b45d0921a))
* **base:** disabled webhook option ([2496ba4](https://github.com/nullplatform/tofu-modules/commit/2496ba4bd091f7bc8f6f2e19de18a2ff003ceee8))
* **base:** fix naming k8s-provider ([d89fe19](https://github.com/nullplatform/tofu-modules/commit/d89fe1942e4f6127718d8430d98674fd9da044f3))
* **base:** remove provider nullplarform ([#69](https://github.com/nullplatform/tofu-modules/issues/69)) ([bb376e9](https://github.com/nullplatform/tofu-modules/commit/bb376e9aa0128f5e3f485294700a212380e219eb))
* **base:** update outputs to use input vars instead of removed modules ([ac34128](https://github.com/nullplatform/tofu-modules/commit/ac34128a98a1758f827e00b4a4bc34a6c6b07e85))
* **base:** update version chart ([0bc1fbd](https://github.com/nullplatform/tofu-modules/commit/0bc1fbdd45ae873a42c13c7a8618bd5f54f140ca))
* **base:** update version chart ([#116](https://github.com/nullplatform/tofu-modules/issues/116)) ([26a1034](https://github.com/nullplatform/tofu-modules/commit/26a1034eec4285cb3fca8f8904c0a4d2da76524f))
* **base:** update version heml chart ([b8bec08](https://github.com/nullplatform/tofu-modules/commit/b8bec0826d820583f5cbbb2e1b065554e967fa15))
* **base:** upgrade version helm ([87c1aae](https://github.com/nullplatform/tofu-modules/commit/87c1aae7e7235a75f3572cad276db1c00a14aa52))
* **cert manager:** fix linter ([#95](https://github.com/nullplatform/tofu-modules/issues/95)) ([260d4c2](https://github.com/nullplatform/tofu-modules/commit/260d4c246c25f924fe49ead3801562cf188b25f4))
* **cert-manager-iam:** fix allow hosted zone ([e819f79](https://github.com/nullplatform/tofu-modules/commit/e819f79b97656a75832242d2f6be13218583baff))
* **cert-manager-iam:** fix sa name & add private zone managed ([5142697](https://github.com/nullplatform/tofu-modules/commit/51426976d172439c55700e8df560027e10be904a))
* **cert-manager:** add helm options ([7bd7b2c](https://github.com/nullplatform/tofu-modules/commit/7bd7b2cbd36dba868805f11cabaaab7966bc1d5a))
* **cert-manager:** fix namespace error and improve configuration ([7d2e296](https://github.com/nullplatform/tofu-modules/commit/7d2e29617574f887b758dd2bfc2f6d1a91a29669))
* **cert-manager:** fix namespace error and improve configuration ([4af6c98](https://github.com/nullplatform/tofu-modules/commit/4af6c98918e309b94e5e03a499316c473ed37821))
* **cert-manager:** remove deafult to mandatory variables ([351a7f9](https://github.com/nullplatform/tofu-modules/commit/351a7f98c1de121640bd9b8a29bcb8b09069114d))
* **cert-manager:** remove IRSA ([6383227](https://github.com/nullplatform/tofu-modules/commit/63832273477c7bb8220633444d28158e8554b929))
* **cert-manager:** resolve conflicts ([c6a3cb7](https://github.com/nullplatform/tofu-modules/commit/c6a3cb7e2a864038fed59334302ca2803cffb2a5))
* **chart-base:** add istio gateway security groups ([#143](https://github.com/nullplatform/tofu-modules/issues/143)) ([03fa7be](https://github.com/nullplatform/tofu-modules/commit/03fa7be2d3c9970b41935e683b5b58df71de27a1))
* **ci:** correct workflow reference path in tofu-test pipeline ([0c97f44](https://github.com/nullplatform/tofu-modules/commit/0c97f44f4d38198056391e89e579ca739a82e439))
* **commitlint:** disable body-max-line-length rule ([3ed3244](https://github.com/nullplatform/tofu-modules/commit/3ed32441e387090dcc08d00fbf5532a6a1b80e9a))
* commons changes readme ([ee79884](https://github.com/nullplatform/tofu-modules/commit/ee79884f8db1336642e4f8d53c3f93582b72df92))
* commons changes readme ([3207ce2](https://github.com/nullplatform/tofu-modules/commit/3207ce234f7f0e20f02748ab7026a6b1841bdb7a))
* **commons-external-dns:** add switch to namespaces create ([06852f7](https://github.com/nullplatform/tofu-modules/commit/06852f7077aa8c203f5a080d8780cc6a871a43e7))
* **commons-external-dns:** add switch to namespaces create ([19cd4a6](https://github.com/nullplatform/tofu-modules/commit/19cd4a62ced0ed218ccbed07f4a29629071e02b3))
* correct typo in private_dns_resource_group_name description ([d528e53](https://github.com/nullplatform/tofu-modules/commit/d528e530763c023610302b3501a58e5d5867540c))
* correct YAML indentation in agent template ([0503606](https://github.com/nullplatform/tofu-modules/commit/0503606d322f87dacca8c8d32789c3c900397a43))
* **eks:** add aditional security gorup ([2c44375](https://github.com/nullplatform/tofu-modules/commit/2c44375a379383bc9a2f22a49eeb4086277e20e9))
* **eks:** disable node security group to avoid ALB controller conflict ([#137](https://github.com/nullplatform/tofu-modules/issues/137)) ([8cbe80b](https://github.com/nullplatform/tofu-modules/commit/8cbe80b63d8edf2763d8bb1ed88e3b9b1b64a111))
* **eks:** resolve Auto Mode compatibility issues ([#167](https://github.com/nullplatform/tofu-modules/issues/167)) ([c58baea](https://github.com/nullplatform/tofu-modules/commit/c58baea3611b3e3c9e847e7b742f1975372eae69))
* **eks:** segretate logic of node groups ([0937b93](https://github.com/nullplatform/tofu-modules/commit/0937b93cc9c6e523c21c189d1c888ff80db384d0))
* external-dns secret and namespace depends ([fc4da0b](https://github.com/nullplatform/tofu-modules/commit/fc4da0b084006efa2964d2e35ee9d306aa1d74ce))
* external-dns secret and namespace depends ([4ee0bbd](https://github.com/nullplatform/tofu-modules/commit/4ee0bbd3b56872b85b9589c177d1e26e868506eb))
* **external-dns-iam:** add trust policy ([4fc890f](https://github.com/nullplatform/tofu-modules/commit/4fc890f92d15a9e7fdbf00b9bc3cbb4a9b447f3a))
* **external-dns:** add action external dns policy ([4752701](https://github.com/nullplatform/tofu-modules/commit/4752701633dbbcf4242134001342310161a75a89))
* **external-dns:** add manage private zone ([e0fbfff](https://github.com/nullplatform/tofu-modules/commit/e0fbfff1b83c442a652aa228f89485ff513a8f24))
* **external-dns:** add rbac  ([#141](https://github.com/nullplatform/tofu-modules/issues/141)) ([ea5c5bb](https://github.com/nullplatform/tofu-modules/commit/ea5c5bbedb559b5d797185186204353a6d65186a))
* **external-dns:** add rbac to manage dns endpoints ([546876e](https://github.com/nullplatform/tofu-modules/commit/546876e59e2706d36c10c37c832f47bf3b377ee6))
* **external-dns:** add source httproute ([ba3b6fc](https://github.com/nullplatform/tofu-modules/commit/ba3b6fc3ea16925e92ebd14059b549e39d0672a4))
* **external-dns:** add source variable ([aed8c25](https://github.com/nullplatform/tofu-modules/commit/aed8c25fe5054b8e4f842dd24c264ed535f6a42e))
* **external-dns:** change policy to variable ([#73](https://github.com/nullplatform/tofu-modules/issues/73)) ([739ae02](https://github.com/nullplatform/tofu-modules/commit/739ae02d4d8cab9bf37a1b4e020fcde62c9df18c))
* **external-dns:** delete namespace manifest ([17b7495](https://github.com/nullplatform/tofu-modules/commit/17b7495fb1808c3aa740299bb9e22fd5a3297ba9))
* **external-dns:** fix external dns varaible type ([d44879c](https://github.com/nullplatform/tofu-modules/commit/d44879ceeae517c5dec097c7fa6d19e9b8bea06c))
* **external-dns:** fix external dns varaible type ([#128](https://github.com/nullplatform/tofu-modules/issues/128)) ([af26c59](https://github.com/nullplatform/tofu-modules/commit/af26c590b04089a7202d07a09ac6e6a30feaa06c))
* **external-dns:** fix gsa_email variable ([d0e20fe](https://github.com/nullplatform/tofu-modules/commit/d0e20fec9c8bd60a57431009b9d3f6993f37c8af))
* **external-dns:** fix name chart ([b0c4d05](https://github.com/nullplatform/tofu-modules/commit/b0c4d0595f5b4a3971a6187820a0be667cc0b042))
* **external-dns:** fix name chart ([01852d9](https://github.com/nullplatform/tofu-modules/commit/01852d9b10e0a72be589566ea43720531827b21a))
* **external-dns:** fix rbac to dnsendpoint ([1e26890](https://github.com/nullplatform/tofu-modules/commit/1e268909545969d3d41005bd40d701d1cd8b7906))
* **external-dns:** fix sources ([fe50c75](https://github.com/nullplatform/tofu-modules/commit/fe50c75187b5b60c2e7f4286adc651a3186f3e88))
* **external-dns:** move zone_type to variable ([bd3ac1b](https://github.com/nullplatform/tofu-modules/commit/bd3ac1baa98cd08a693aaeaafed53a51a19330a3))
* **external-dns:** remove regsitry ([73cf983](https://github.com/nullplatform/tofu-modules/commit/73cf983930e0dbbccc37cc94ddacaff5be0bae03))
* **external-dns:** resolve conflicts ([4c9a701](https://github.com/nullplatform/tofu-modules/commit/4c9a7015daeb1664a7c33f883686955b6416bc62))
* **external-dns:** rollback name dns provider ([16ecdd9](https://github.com/nullplatform/tofu-modules/commit/16ecdd9f98c38b8b74724edf51d7d0375eb14819))
* **external-dns:** sa name ([e0bdcb6](https://github.com/nullplatform/tofu-modules/commit/e0bdcb693ee5bf62706b0212bdec136e91ba2ba7))
* **external-dns:** set default value ([#126](https://github.com/nullplatform/tofu-modules/issues/126)) ([c652f64](https://github.com/nullplatform/tofu-modules/commit/c652f64adc2e04683c6495a2eaae8dd4a810e950))
* **external-dns:** single managed hosted zone ([8dd9c20](https://github.com/nullplatform/tofu-modules/commit/8dd9c20caba37fc513d53e77a8c3e05d0bc26f18))
* **gcp:** remove duplicate output and version files ([4004729](https://github.com/nullplatform/tofu-modules/commit/400472926ed4c90cbec89a29ff3ef5a032d4f081))
* **gke:** add protection destroy as false ([#102](https://github.com/nullplatform/tofu-modules/issues/102)) ([26f0788](https://github.com/nullplatform/tofu-modules/commit/26f07883fd2bf6d0f351755d0e730fecc281e49a))
* **helm:** add options to applies ([987403a](https://github.com/nullplatform/tofu-modules/commit/987403a9269659bfa8d008d9f80735675283f678))
* **helm:** add options to applies ([b64a340](https://github.com/nullplatform/tofu-modules/commit/b64a3406d23b79b8ea8388917d8661c8d214ac80))
* **iam-cert-manager:** arn role ([f9e27bd](https://github.com/nullplatform/tofu-modules/commit/f9e27bd092427636ef4e09e6ab3460bda61d2320))
* **iam-cert-manager:** arn role ([e0e112c](https://github.com/nullplatform/tofu-modules/commit/e0e112c45c48f89686cf09914a624541f2c45d43))
* **iam-cert-manager:** arn role ([65c5fb0](https://github.com/nullplatform/tofu-modules/commit/65c5fb0196413b06582cedf9df5c96f7e559049a))
* **iam-cert-manager:** arn role ([4ea5275](https://github.com/nullplatform/tofu-modules/commit/4ea52750bd23f08da11f5d9a744bafa7c5b22b33))
* **iam-cert-manager:** arn role ([63959ac](https://github.com/nullplatform/tofu-modules/commit/63959ac25ac14fe7134ec7bd1439caf1b728af63))
* **infra:** fix namespace name ([5f22a63](https://github.com/nullplatform/tofu-modules/commit/5f22a63e1a08099399feb9c67d093b62fe513b08))
* **istio:** wait for condition ([8cbe4e1](https://github.com/nullplatform/tofu-modules/commit/8cbe4e1f3452ebf9c382613b489e613dc941a1a3))
* make virtual_network_links required without default ([329f5a5](https://github.com/nullplatform/tofu-modules/commit/329f5a5a3c44d97239eb6875aa6784881a603e41))
* **nullplatform-asset-ecr:** fix deprecated attribute name for region ([ed29e76](https://github.com/nullplatform/tofu-modules/commit/ed29e7687fec7799f26310e62fc118526ff75b0e))
* **nullplatform-base:** add security groups to gateways ([2b72d60](https://github.com/nullplatform/tofu-modules/commit/2b72d6023cd78242c773d8dbb2a1668963db07b9))
* **nullplatform:** rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([d23557a](https://github.com/nullplatform/tofu-modules/commit/d23557a6ee88e7fa3020b3f1d9d1ace9bc93d0a5))
* only azure, no gcp ([b30004c](https://github.com/nullplatform/tofu-modules/commit/b30004ca346f93a34394aa5e88626d9f911b9d4e))
* only azure, no gcp ([4556484](https://github.com/nullplatform/tofu-modules/commit/455648472f21d30c573cc4816d4d86526ff73e10))
* Parameterize ingress controller configuration ([da89217](https://github.com/nullplatform/tofu-modules/commit/da892177af9f9da1510b93a8861409fc68153f89))
* **pipeline:** fix reference ([#176](https://github.com/nullplatform/tofu-modules/issues/176)) ([ac897ab](https://github.com/nullplatform/tofu-modules/commit/ac897ab2669f3f2f4535e64d378de6e0c4addce0))
* **private_dns:** make virtual_network_links required and update example ([c75b08f](https://github.com/nullplatform/tofu-modules/commit/c75b08f1950fcff94db4a4a7a0d3c87809da72d7))
* **prometheus:** fix variable  ([#60](https://github.com/nullplatform/tofu-modules/issues/60)) ([aa177c0](https://github.com/nullplatform/tofu-modules/commit/aa177c0a321233198501558d907c97f2f9d2f731))
* **release:** fix commit message ([#131](https://github.com/nullplatform/tofu-modules/issues/131)) ([eb4e239](https://github.com/nullplatform/tofu-modules/commit/eb4e2395ce90ae9b2c08425ae99888c4b04cb02f))
* **release:** fix commit message ([#88](https://github.com/nullplatform/tofu-modules/issues/88)) ([5926b7b](https://github.com/nullplatform/tofu-modules/commit/5926b7b64b739e76c4d341db480dff86adb4088e))
* remove cross-variable validations ([8d4f5cd](https://github.com/nullplatform/tofu-modules/commit/8d4f5cdb3f5d0660b846b3e13c31b5b73d77ec80))
* remove cross-variable validations from agent and external_dns ([64f34c5](https://github.com/nullplatform/tofu-modules/commit/64f34c5156cc19b751ff2c985e2c8149c4a0adfc))
* remove unnecessary information from the readme ([ead4e24](https://github.com/nullplatform/tofu-modules/commit/ead4e242ffd4032e75311ea02bced16037006abe))
* remove usedBy tag from api_key notification channels ([#183](https://github.com/nullplatform/tofu-modules/issues/183)) ([dbe2c9a](https://github.com/nullplatform/tofu-modules/commit/dbe2c9aeaec0c342564def3be6fba19b66d8d5e7))
* remove version argument from git source module ([ed82438](https://github.com/nullplatform/tofu-modules/commit/ed82438851aa4188bf4d2c5b38c727d7e72f15ec))
* remove version argument from git source module ([041f1ba](https://github.com/nullplatform/tofu-modules/commit/041f1ba9aa6e0fa2425f53a60170338d55ff6fa4))
* rename agent API key to AGENT-ASSOCIATION with minimal permissions ([#92](https://github.com/nullplatform/tofu-modules/issues/92)) ([1fb44b2](https://github.com/nullplatform/tofu-modules/commit/1fb44b2c7ead437e082142157baad98ee98d6a66))
* rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([#117](https://github.com/nullplatform/tofu-modules/issues/117)) ([1ed79ba](https://github.com/nullplatform/tofu-modules/commit/1ed79ba7773d7b1f9792215623d4a3b40a988443))
* replace agent helm release when API key rotates ([b0ea1c9](https://github.com/nullplatform/tofu-modules/commit/b0ea1c903477d25ba46cc656a85c0245511d2d4f))
* replace notification channels when API key rotates ([07d3e17](https://github.com/nullplatform/tofu-modules/commit/07d3e17f29087c64028aad6b61dfc37cb1443e32))
* **route53:** disable output acm ([1dc1601](https://github.com/nullplatform/tofu-modules/commit/1dc1601a08178f562c3f51a18d4cc54ac7bf4a47))
* **route53:** disabled ACM ([413144d](https://github.com/nullplatform/tofu-modules/commit/413144d7e921cf9c81a6977b68e98645d96d391c))
* **scope_definition_agent_association:** add devops role to channel API key ([dc92016](https://github.com/nullplatform/tofu-modules/commit/dc9201607fa32be697b9f44bc022d2bee7789ee8))
* **scope_definition_agent_association:** use ops role instead of devops ([6012a4a](https://github.com/nullplatform/tofu-modules/commit/6012a4a0966511fc7ca3660aeb6821eed64fd6f6))
* **scope:** Add support for icon and annotations in service action spec definition ([#82](https://github.com/nullplatform/tofu-modules/issues/82)) ([5c7c1bb](https://github.com/nullplatform/tofu-modules/commit/5c7c1bbd677f3644c7e2df639e3cc25d336b30f0))
* **scope:** delete wrong file ([e0f3da8](https://github.com/nullplatform/tofu-modules/commit/e0f3da883d7ad24cbebd8de7fa2fc6bb4d1ee169))
* **scope:** fix naming reference scope association ([4f7059e](https://github.com/nullplatform/tofu-modules/commit/4f7059e067cf82c36d91467933f53406f2359e04))
* **scope:** fix naming reference scope association ([#75](https://github.com/nullplatform/tofu-modules/issues/75)) ([fec4c30](https://github.com/nullplatform/tofu-modules/commit/fec4c309122d02f3986f9bad171e04efaa08b729))
* **scope:** Fixing typo in annotation in scope definition module ([#85](https://github.com/nullplatform/tofu-modules/issues/85)) ([75a0d48](https://github.com/nullplatform/tofu-modules/commit/75a0d48a672152e3cf27c4ba907736d5fb75c634))
* secret ([6360c94](https://github.com/nullplatform/tofu-modules/commit/6360c94ceee3fcefec831f9cfeb12402e8857f2f))
* secret ([5f0885c](https://github.com/nullplatform/tofu-modules/commit/5f0885cade1428a7b0bf40c71cae7db76c474395))
* **security:** align provider version constraints with repo conventions ([a47de86](https://github.com/nullplatform/tofu-modules/commit/a47de86ce69b6a2dcf699d519304c69bebea995d))
* **service-definition:** simplify link specifications to use only links/ directory ([#149](https://github.com/nullplatform/tofu-modules/issues/149)) ([6db7d61](https://github.com/nullplatform/tofu-modules/commit/6db7d61765e8b08bafde28e3d682009b32f21fdd))
* standardize module variables and documentation ([9740af8](https://github.com/nullplatform/tofu-modules/commit/9740af81941c4add31dd1dfde3a000fe2ac44e5f))
* standardize module variables and documentation ([df30a24](https://github.com/nullplatform/tofu-modules/commit/df30a245c73b8a777d85c94200cdceefd1dcb521))
* **tofu-modules:** update varibles & readme ([8de37f1](https://github.com/nullplatform/tofu-modules/commit/8de37f1576b42935d114c57dc0686fbc33c2a186))
* **tofu:** fmt ([a9da839](https://github.com/nullplatform/tofu-modules/commit/a9da83956908a28fd9796a52768d0c8656d274f7))
* **tofu:** resolve conflicts ([013628f](https://github.com/nullplatform/tofu-modules/commit/013628f8e0530d20d0622f58008ea47b2970e54a))
* trigger release ([#150](https://github.com/nullplatform/tofu-modules/issues/150)) ([eaa6a66](https://github.com/nullplatform/tofu-modules/commit/eaa6a667032be9c330d84f70996f732d8444d812))
* unify cert-manager templates to handle all cloud providers ([e38db55](https://github.com/nullplatform/tofu-modules/commit/e38db55a01572d033ff8934e3e22a72b24f531f5))
* update cert-manager webhook config and improve README ([945f9a7](https://github.com/nullplatform/tofu-modules/commit/945f9a7b273408603fdbb01a11db5b7f6dc2a73f))
* update cert-manager webhook config and improve README ([cd36b2b](https://github.com/nullplatform/tofu-modules/commit/cd36b2bdf793224b3ba469b913cf525055319a18))
* update to v0.15.0 and replace resource_group_name for parent_id ([535b4e8](https://github.com/nullplatform/tofu-modules/commit/535b4e8d677b3186066ab1c06fd8f6c7f8a653e4))
* update to v0.15.0 and replace resource_group_name for parent_id ([#53](https://github.com/nullplatform/tofu-modules/issues/53)) ([fe32430](https://github.com/nullplatform/tofu-modules/commit/fe3243067b684682be22661c993033cb2094f4fc))
* use ternary operator instead of coalesce for null ([53ec48f](https://github.com/nullplatform/tofu-modules/commit/53ec48f2a4c990d2ca8b4159c11113a5057f708f))

## [1.29.0](https://github.com/nullplatform/tofu-modules/compare/v1.28.1...v1.29.0) (2026-02-03)


### Features

* **aws-eks:** add private access to k8s API ([7d971ad](https://github.com/nullplatform/tofu-modules/commit/7d971adae341ae920b93d0d71a01705de364be90))
* **aws-vpc:** disable public ip to EC2 ([973f1bc](https://github.com/nullplatform/tofu-modules/commit/973f1bc600fba7b2aac7450604c3b48086674fe2))
* **customers-aws-image:** update readme ([f367a8f](https://github.com/nullplatform/tofu-modules/commit/f367a8f4e6cc303958e02d76c6ff1197b05d919e))
* **nullplatform-base:** update version ([a872b6f](https://github.com/nullplatform/tofu-modules/commit/a872b6f5e3875b6988b2b432065b7ce819644555))


### Bug Fixes

* **aws-eks:** fix name varible ([2b178e1](https://github.com/nullplatform/tofu-modules/commit/2b178e11321408c165465c8b345d1acb36a26f63))
* **commitlint:** disable body-max-line-length rule ([3ed3244](https://github.com/nullplatform/tofu-modules/commit/3ed32441e387090dcc08d00fbf5532a6a1b80e9a))
* **commons-external-dns:** add switch to namespaces create ([06852f7](https://github.com/nullplatform/tofu-modules/commit/06852f7077aa8c203f5a080d8780cc6a871a43e7))
* **commons-external-dns:** add switch to namespaces create ([19cd4a6](https://github.com/nullplatform/tofu-modules/commit/19cd4a62ced0ed218ccbed07f4a29629071e02b3))
* **nullplatform-asset-ecr:** fix deprecated attribute name for region ([ed29e76](https://github.com/nullplatform/tofu-modules/commit/ed29e7687fec7799f26310e62fc118526ff75b0e))

## [1.29.0](https://github.com/nullplatform/tofu-modules/compare/v1.28.1...v1.29.0) (2026-02-03)


### Features

* **customers-aws-image:** update readme ([66532ba](https://github.com/nullplatform/tofu-modules/commit/66532ba80c1a305bf16be1970f74ea1f8df2dda9))
* **nullplatform-base:** update version ([13b459d](https://github.com/nullplatform/tofu-modules/commit/13b459df47525039f7e4637d2fa9436ffd2580f8))


### Bug Fixes

* **aws-eks:** fix name varible ([8c27b14](https://github.com/nullplatform/tofu-modules/commit/8c27b142a002ff488f83725c2e4ea1f80a7210de))
* **commons-external-dns:** add switch to namespaces create ([38bff59](https://github.com/nullplatform/tofu-modules/commit/38bff59d27fb2177f862dec10d6a061ab19bc891))
* **commons-external-dns:** add switch to namespaces create ([68de519](https://github.com/nullplatform/tofu-modules/commit/68de5196d00f7af291902ef0944ab4a649cbef27))

## [1.29.0](https://github.com/nullplatform/tofu-modules/compare/v1.28.1...v1.29.0) (2026-02-03)


### Features

* **customers-aws-image:** update readme ([66532ba](https://github.com/nullplatform/tofu-modules/commit/66532ba80c1a305bf16be1970f74ea1f8df2dda9))
* **nullplatform-base:** update version ([13b459d](https://github.com/nullplatform/tofu-modules/commit/13b459df47525039f7e4637d2fa9436ffd2580f8))


### Bug Fixes

* **aws-eks:** fix name varible ([8c27b14](https://github.com/nullplatform/tofu-modules/commit/8c27b142a002ff488f83725c2e4ea1f80a7210de))
* **commons-external-dns:** add switch to namespaces create ([38bff59](https://github.com/nullplatform/tofu-modules/commit/38bff59d27fb2177f862dec10d6a061ab19bc891))
* **commons-external-dns:** add switch to namespaces create ([68de519](https://github.com/nullplatform/tofu-modules/commit/68de5196d00f7af291902ef0944ab4a649cbef27))

## [1.28.1](https://github.com/nullplatform/tofu-modules/compare/v1.28.0...v1.28.1) (2026-02-02)


### Bug Fixes

* **api_key:** rename backend.tf to providers.tf and add version constraint ([543b174](https://github.com/nullplatform/tofu-modules/commit/543b17409f56b8be9336fc67bef8f69475448d9c))

## [1.28.0](https://github.com/nullplatform/tofu-modules/compare/v1.27.0...v1.28.0) (2026-02-02)


### Features

* add pre-configured api_key modules for agent, scope and service notifications ([d5d1d76](https://github.com/nullplatform/tofu-modules/commit/d5d1d7622cab8b8905ee6ddf89a39e25a3a103b5))


### Bug Fixes

* **ci:** correct workflow reference path in tofu-test pipeline ([0c97f44](https://github.com/nullplatform/tofu-modules/commit/0c97f44f4d38198056391e89e579ca739a82e439))

## [1.27.0](https://github.com/nullplatform/tofu-modules/compare/v1.26.1...v1.27.0) (2026-01-30)


### Features

* **oci:** cloud provider ([#175](https://github.com/nullplatform/tofu-modules/issues/175)) ([bcdc2b5](https://github.com/nullplatform/tofu-modules/commit/bcdc2b55818859d660c5694a4bc20c051b9e6563))


### Bug Fixes

* **pipeline:** fix reference ([#176](https://github.com/nullplatform/tofu-modules/issues/176)) ([ac897ab](https://github.com/nullplatform/tofu-modules/commit/ac897ab2669f3f2f4535e64d378de6e0c4addce0))

## [1.26.1](https://github.com/nullplatform/tofu-modules/compare/v1.26.0...v1.26.1) (2026-01-29)


### Bug Fixes

* **base:** update outputs to use input vars instead of removed modules ([ac34128](https://github.com/nullplatform/tofu-modules/commit/ac34128a98a1758f827e00b4a4bc34a6c6b07e85))
* **gcp:** remove duplicate output and version files ([4004729](https://github.com/nullplatform/tofu-modules/commit/400472926ed4c90cbec89a29ff3ef5a032d4f081))
* **security:** align provider version constraints with repo conventions ([a47de86](https://github.com/nullplatform/tofu-modules/commit/a47de86ce69b6a2dcf699d519304c69bebea995d))

## [1.26.0](https://github.com/nullplatform/tofu-modules/compare/v1.25.0...v1.26.0) (2026-01-29)


### Features

* **azure:** unify variable names and update module conventions ([#162](https://github.com/nullplatform/tofu-modules/issues/162)) ([d8bccf1](https://github.com/nullplatform/tofu-modules/commit/d8bccf17878008538978d2127e678364f988ff34))
* **base:** security and nrn tags ([#160](https://github.com/nullplatform/tofu-modules/issues/160)) ([2ad4b2f](https://github.com/nullplatform/tofu-modules/commit/2ad4b2f9227b89032d5a2259a513a3a75a14014f))

## [1.25.0](https://github.com/nullplatform/tofu-modules/compare/v1.24.3...v1.25.0) (2026-01-29)


### Features

* **613:** add support cert manager for oci ([#152](https://github.com/nullplatform/tofu-modules/issues/152)) ([1282171](https://github.com/nullplatform/tofu-modules/commit/12821712e781ae1b976feeafa6f29b4be0abb4c4))

## [1.24.3](https://github.com/nullplatform/tofu-modules/compare/v1.24.2...v1.24.3) (2026-01-28)


### Bug Fixes

* **eks:** resolve Auto Mode compatibility issues ([#167](https://github.com/nullplatform/tofu-modules/issues/167)) ([c58baea](https://github.com/nullplatform/tofu-modules/commit/c58baea3611b3e3c9e847e7b742f1975372eae69))

## [1.24.2](https://github.com/nullplatform/tofu-modules/compare/v1.24.1...v1.24.2) (2026-01-28)


### Bug Fixes

* api key lifecycle ([#165](https://github.com/nullplatform/tofu-modules/issues/165)) ([86fd93e](https://github.com/nullplatform/tofu-modules/commit/86fd93e8be4569b41b43b791585260f3168425c7))

## [1.24.1](https://github.com/nullplatform/tofu-modules/compare/v1.24.0...v1.24.1) (2026-01-27)


### Bug Fixes

* api key lifecycle ([#163](https://github.com/nullplatform/tofu-modules/issues/163)) ([beaa60f](https://github.com/nullplatform/tofu-modules/commit/beaa60fdcc527122acac669f78a8ccf10a687042))
* **api_key:** add create_before_destroy to prevent service disruption ([7efc3ed](https://github.com/nullplatform/tofu-modules/commit/7efc3edb82945e50d39734eb1a1b0de6b29d58fc))
* replace agent helm release when API key rotates ([b0ea1c9](https://github.com/nullplatform/tofu-modules/commit/b0ea1c903477d25ba46cc656a85c0245511d2d4f))
* replace notification channels when API key rotates ([07d3e17](https://github.com/nullplatform/tofu-modules/commit/07d3e17f29087c64028aad6b61dfc37cb1443e32))

## [1.24.0](https://github.com/nullplatform/tofu-modules/compare/v1.23.0...v1.24.0) (2026-01-26)


### Features

* introduce api_key module for unified API key management  ([#155](https://github.com/nullplatform/tofu-modules/issues/155)) ([aded8a6](https://github.com/nullplatform/tofu-modules/commit/aded8a6b048590d2427f8072e419edd91af83064))

## [1.23.0](https://github.com/nullplatform/tofu-modules/compare/v1.22.1...v1.23.0) (2026-01-26)


### Features

* add action of release ([cbee19a](https://github.com/nullplatform/tofu-modules/commit/cbee19a5409a914f6468313f650b0b797f29d82e))
* add action of release ([8f695ed](https://github.com/nullplatform/tofu-modules/commit/8f695edf0805a35fbc430c23db60fbadce2da3ec))
* add action of release ([9421b67](https://github.com/nullplatform/tofu-modules/commit/9421b678a8b627b414de068d8ab6a466e4b13a12))
* add agent, scope and scope association ([f508cca](https://github.com/nullplatform/tofu-modules/commit/f508ccaf263835b7fc53263bbce4d142976d1cb4))
* add agnostic agent ([1d1d5e3](https://github.com/nullplatform/tofu-modules/commit/1d1d5e35720864e035f3995237365392b453f83e))
* add aks module ([ef313d9](https://github.com/nullplatform/tofu-modules/commit/ef313d9077f3d69e207fcff5d3f4aabd64b539d0))
* add data tenent id ([993dd15](https://github.com/nullplatform/tofu-modules/commit/993dd15bfd9320f753bf26fd43d5da972bec6331))
* add image_tag var ([87b8758](https://github.com/nullplatform/tofu-modules/commit/87b87588e38433f5cec4888e76303441fc36258d))
* add output vnet ([d20b871](https://github.com/nullplatform/tofu-modules/commit/d20b871bc710eee36700b2a1e3784384820f1a9e))
* add scope definion agent association ([416526d](https://github.com/nullplatform/tofu-modules/commit/416526d72150a2a1adba90263c1d67955e623ce3))
* add scope definition modules ([eba0ba3](https://github.com/nullplatform/tofu-modules/commit/eba0ba36e80fdd8245523e78fc376e24930039f3))
* add sku input ([01450ac](https://github.com/nullplatform/tofu-modules/commit/01450ac176e4f0f96621038e5f7158ed5b6dc5f2))
* add sku input ([78107a9](https://github.com/nullplatform/tofu-modules/commit/78107a9b62188bc4bda3cc1fe29f4c26de114b40))
* add sku input ([faa4700](https://github.com/nullplatform/tofu-modules/commit/faa470032de8b8b8ba7b9b4ee47c79ef0229b558))
* add support for aro ingress controller ([6fe2813](https://github.com/nullplatform/tofu-modules/commit/6fe2813070cd1a91f3e5221497bcbada4a390868))
* add support to prometheus operator ([5e85aa1](https://github.com/nullplatform/tofu-modules/commit/5e85aa1bc1c49c926d1747ddd670d046b4d7e5d6))
* add validatation cloud provider ([f1880ad](https://github.com/nullplatform/tofu-modules/commit/f1880ad1d05199dd7e19d37eef5468e5c2148e14))
* **aent:** add init_scripts ([4b91906](https://github.com/nullplatform/tofu-modules/commit/4b919060f52551a775fa4681c4e0a138be7b59a4))
* **aent:** add init_scripts ([e806f3f](https://github.com/nullplatform/tofu-modules/commit/e806f3fa026a26659d70a3ecbd9940b215e4527b))
* **aent:** delete unknow args ([8f3bffc](https://github.com/nullplatform/tofu-modules/commit/8f3bffc2e393049095c480747b20ff41c41e3f91))
* **agent:** add azure config to agent ([c27d6a5](https://github.com/nullplatform/tofu-modules/commit/c27d6a5c8c506296a114268070191e558f69fa1c))
* **agent:** add azure to agent ([0bde56c](https://github.com/nullplatform/tofu-modules/commit/0bde56cf16e18934d419d8185ef40007fc4cad61))
* **agent:** add config external-dns to aws config ([3d69436](https://github.com/nullplatform/tofu-modules/commit/3d694365764e92a23a0c1f2c2a076c644801d2d0))
* **agent:** add config external-dns to aws config ([#105](https://github.com/nullplatform/tofu-modules/issues/105)) ([1a828f9](https://github.com/nullplatform/tofu-modules/commit/1a828f97f671ea4dfcdf34bb49ee7e21ec5dac43))
* **agent:** add config for azure ([23da9fd](https://github.com/nullplatform/tofu-modules/commit/23da9fdb8aaa136781d7841c935f5dbb6f2f2577))
* **agent:** add multi cloud ([adbaa97](https://github.com/nullplatform/tofu-modules/commit/adbaa976964f8531cdf372985378e82ff225375a))
* **agent:** fix cert-manager name templates ([a3913db](https://github.com/nullplatform/tofu-modules/commit/a3913dbe5e2737e724a1c7c561c33ab4dd558a8c))
* **agent:** fix image tag variable ([667da65](https://github.com/nullplatform/tofu-modules/commit/667da65400dc18b5758679dd724c0de6b3586ab5))
* **agent:** fix readme ([96faf72](https://github.com/nullplatform/tofu-modules/commit/96faf7202f3d61b276a80744db80f538f4fa2369))
* **agent:** fix template default ([dc225b5](https://github.com/nullplatform/tofu-modules/commit/dc225b5a1c16a7f6fc1e29537ad4dc74df76dca1))
* **agent:** fix template default ([9ac324c](https://github.com/nullplatform/tofu-modules/commit/9ac324c114baa4be482d06779f067b9c10dff051))
* **agent:** move identical variables to global configuration ([2b78254](https://github.com/nullplatform/tofu-modules/commit/2b78254ab4d16251ac3d1c4504189b5ce3201841))
* **agent:** move image-tag variable ([f9ac77b](https://github.com/nullplatform/tofu-modules/commit/f9ac77b09422040b97b25609032afc56373b572d))
* **agent:** move image-tag variable ([8c0c483](https://github.com/nullplatform/tofu-modules/commit/8c0c483592acd44ada02c81ea4346f2716c8696f))
* **agent:** reactor cert-manager ([36026dd](https://github.com/nullplatform/tofu-modules/commit/36026ddf51b2859de480a9882a9caffa6ada6bda))
* **agent:** tofu fmt ([e5aa787](https://github.com/nullplatform/tofu-modules/commit/e5aa787583afb204ce32e4b22873bcfa1297d997))
* aks acr integration ([#120](https://github.com/nullplatform/tofu-modules/issues/120)) ([e2237b6](https://github.com/nullplatform/tofu-modules/commit/e2237b608ee9ccfabb40582582ab0e664640e13a))
* aks module release ([51ff70d](https://github.com/nullplatform/tofu-modules/commit/51ff70d0c557dcd6a9f3001d4186564a6ea3d545))
* **aro:** added google and cloudflare ns for txt record validation ([6714185](https://github.com/nullplatform/tofu-modules/commit/67141853de441661f6a025d6ced308364334afd7))
* **auth:** add output authorization module ([b3f616c](https://github.com/nullplatform/tofu-modules/commit/b3f616c086f4994546ed9526a319910e6f305f28))
* **aws-iam:** add aws iam module ([8f53196](https://github.com/nullplatform/tofu-modules/commit/8f53196411950664824cd1a4baece7fa8c986df4))
* **aws-iam:** add aws iam module ([f728ef3](https://github.com/nullplatform/tofu-modules/commit/f728ef3aed084baffb5e639768041a821601b52a))
* **aws-iam:** add output to rol arn ([ac7676d](https://github.com/nullplatform/tofu-modules/commit/ac7676d9ce5f652ed3c9b46450bcae2149fffcc8))
* **aws:** fix cloud aws domain_name ([60eabd3](https://github.com/nullplatform/tofu-modules/commit/60eabd39746c762b63709af2e825b0c92e1ea43f))
* **azure:** Add private DNS zone module ([813cad3](https://github.com/nullplatform/tofu-modules/commit/813cad3709d212cc3d78bab5000261f8afec2aa4))
* **azure:** Add private DNS zone module ([#90](https://github.com/nullplatform/tofu-modules/issues/90)) ([5d4399e](https://github.com/nullplatform/tofu-modules/commit/5d4399ea5f1823cc5d96c1075083b74d426b4ff1))
* **cert manager:** add support namespace name for cert manager ([d44f7c7](https://github.com/nullplatform/tofu-modules/commit/d44f7c76e56021c7a1153b15058e984062b2c3fd))
* **cert-manager:** add aws support ([858e346](https://github.com/nullplatform/tofu-modules/commit/858e3464fa74de5f64e67fcfe60bf5c6199cb177))
* **cert-manager:** fix version helm cert manage ([79796a8](https://github.com/nullplatform/tofu-modules/commit/79796a897ac3ea82da053a8c3aeaf888a751e7a6))
* **cert-manager:** normalize naming to helm ([b8e9e7b](https://github.com/nullplatform/tofu-modules/commit/b8e9e7b3fbebc5d3a18f078aa5a6162f3ba46758))
* **cert-manager:** separate providier ([9e8bc7b](https://github.com/nullplatform/tofu-modules/commit/9e8bc7b9f5d1b2833bc2e5ea6ae6e652b5316f2b))
* **cert-manager:** separate providier ([0888dbe](https://github.com/nullplatform/tofu-modules/commit/0888dbe387d95f575d413e209b46d2729c440330))
* **cert-manager:** separate providier ([cd7e81e](https://github.com/nullplatform/tofu-modules/commit/cd7e81e19e4af189de60e8f6616a98b89afbf743))
* **cert-manager:** separate providier ([f39fa84](https://github.com/nullplatform/tofu-modules/commit/f39fa84282b43c90fd87d9f92c3521e34b21e5ec))
* **cert-manager:** separate providier ([a2dfadb](https://github.com/nullplatform/tofu-modules/commit/a2dfadbdeacde84783ea9cbd0d1563fbaae6c1ba))
* **cert-manager:** separate providier ([882933b](https://github.com/nullplatform/tofu-modules/commit/882933b73b6dd60cc83396611d7b79fce8bd1e01))
* **cert-manager:** separate providier ([3bd79db](https://github.com/nullplatform/tofu-modules/commit/3bd79dbd7361014d475da29812972a057ecce508))
* **cert-manager:** separate providier ([b51fec9](https://github.com/nullplatform/tofu-modules/commit/b51fec9cf71f0d628de177ead342b86765b422f7))
* **cert-manager:** update varsion cert manager ([46b388e](https://github.com/nullplatform/tofu-modules/commit/46b388e4b0f891bdbbc5e97c3445afb225175d71))
* **chart:** new version of charts ([#122](https://github.com/nullplatform/tofu-modules/issues/122)) ([83a8b39](https://github.com/nullplatform/tofu-modules/commit/83a8b399b836ca053fe8fc7b8689d1c198cd4e32))
* edit acr georeplication ([1448c56](https://github.com/nullplatform/tofu-modules/commit/1448c567d3fa4a4472fdba7eb5e9226fe280a72c))
* edit count of nodes ([bd46b4c](https://github.com/nullplatform/tofu-modules/commit/bd46b4ce4b069e994d67dbe9b00fcd984a51d846))
* edit node agents_pool_max_surge ([bca13bd](https://github.com/nullplatform/tofu-modules/commit/bca13bdc5fd9d76375dbb915c907b0ea61cee54a))
* edit node agents_pool_max_surge ([3a5bec1](https://github.com/nullplatform/tofu-modules/commit/3a5bec153844bfc1f20e462a589c03f255316eab))
* edit provider aks ([c6817f2](https://github.com/nullplatform/tofu-modules/commit/c6817f21bbc0c67273468c9bad2b0ef177142b8c))
* edit readme ([#63](https://github.com/nullplatform/tofu-modules/issues/63)) ([12cb339](https://github.com/nullplatform/tofu-modules/commit/12cb339e7bf54de460251abb328da95de54e5d39))
* edit var ([b4e869f](https://github.com/nullplatform/tofu-modules/commit/b4e869f9f87b92e835a4316446c471c8262f5669))
* edit var ([57da603](https://github.com/nullplatform/tofu-modules/commit/57da603063c845fdac5db2cf4f06adc75381b9c1))
* edit variables ([44c9674](https://github.com/nullplatform/tofu-modules/commit/44c967493a9c98dcd2c03bb8d6a9b74d5d6d9460))
* edit variables ([60f47ed](https://github.com/nullplatform/tofu-modules/commit/60f47edcfdb5e45738e8928ce87ff2e6bbfc2861))
* edit variables ([cc370e5](https://github.com/nullplatform/tofu-modules/commit/cc370e5a8d18cfbe0a77c4ea804449a684c747dc))
* edit variables ([3002fcc](https://github.com/nullplatform/tofu-modules/commit/3002fccdfdb33a90657d74b469d7664c423a15b5))
* edit variables ([99cf67a](https://github.com/nullplatform/tofu-modules/commit/99cf67a6236e279537eabfbfda884c7146a9187e))
* **esternal-dns:** resolve conflicts ([4f71b63](https://github.com/nullplatform/tofu-modules/commit/4f71b6359456c3c4e201deec7aed30c6b72092bd))
* **external-dns:** add config to aws ([0b492b8](https://github.com/nullplatform/tofu-modules/commit/0b492b8f5d84e170fff52a856e63bd199bc7d7ee))
* **external-dns:** add validation to variables ([c4c3e36](https://github.com/nullplatform/tofu-modules/commit/c4c3e364923802d118ab7557ce545f356bb59275))
* **external-dns:** add validation to variables ([d091739](https://github.com/nullplatform/tofu-modules/commit/d0917390351562ac3449e4f562661295f3ce58fc))
* **external-dns:** delete google provider ([94cf414](https://github.com/nullplatform/tofu-modules/commit/94cf41421a233876cbc133e2ff855dee39c0520f))
* **external-dns:** fix init script ([a2c35fd](https://github.com/nullplatform/tofu-modules/commit/a2c35fd598cc57e212cf6e9b18e52ad6d5387224))
* **externaldns:** support multi external dns ([#97](https://github.com/nullplatform/tofu-modules/issues/97)) ([3ddbd8e](https://github.com/nullplatform/tofu-modules/commit/3ddbd8ebf152722be693539493229a6f6098a27c))
* false redundacy ([199d908](https://github.com/nullplatform/tofu-modules/commit/199d908e8bc7bdaf40ecceb3e28f539a124c892a))
* false redundacy ([8c5b585](https://github.com/nullplatform/tofu-modules/commit/8c5b5855fba5826d3052523fa1534907dbf09fbe))
* false redundacy ([7040143](https://github.com/nullplatform/tofu-modules/commit/7040143f3b0519ec4b70b325d403f75e10821f82))
* I'm adding support for Prometheus Operator ([f1c6e08](https://github.com/nullplatform/tofu-modules/commit/f1c6e080b1be49f575e625202c72a6aa03011ea9))
* I'm adding support for Prometheus Operator ([9e1db19](https://github.com/nullplatform/tofu-modules/commit/9e1db198732650b24e06e76592765c647b0d35b5))
* I'm adding support for Prometheus Operator ([11557ea](https://github.com/nullplatform/tofu-modules/commit/11557eabc0950e07b216e7c4eb7fb78a8b48dd8c))
* **infra:** add v1 to namespace external dns ([ae35596](https://github.com/nullplatform/tofu-modules/commit/ae3559643f72bd3f8f188dfc215e449fae70d813))
* **main:** add PR to execute linter& docs ([81ebff6](https://github.com/nullplatform/tofu-modules/commit/81ebff67c08200b31b55ba6974d31f4b6a245b57))
* **main:** rollback ([1681548](https://github.com/nullplatform/tofu-modules/commit/16815482cd040b4e4ba4259b4342c7bafb3be98a))
* **oci:** add support for oci ([#146](https://github.com/nullplatform/tofu-modules/issues/146)) ([ffaa72d](https://github.com/nullplatform/tofu-modules/commit/ffaa72d6d529ef168a422b7a4242a80a56920104))
* oid enabled ([0f48c61](https://github.com/nullplatform/tofu-modules/commit/0f48c61374a18d62c99b5c5c1ed332d2da490fd2))
* pipeline ([25c0a28](https://github.com/nullplatform/tofu-modules/commit/25c0a288cdfe4384d888935159ce7d1de126706b))
* **pre-commit:** add conventional commits validation ([8612274](https://github.com/nullplatform/tofu-modules/commit/8612274595c33c6e14f8d55b33b38c907503962d))
* **promnetheus:** edit variables ([#56](https://github.com/nullplatform/tofu-modules/issues/56)) ([45ddc88](https://github.com/nullplatform/tofu-modules/commit/45ddc880afc48a4f93de6f132603ad3a4e73dfb1))
* **provider:** add support for azure devops ([#133](https://github.com/nullplatform/tofu-modules/issues/133)) ([e0125d9](https://github.com/nullplatform/tofu-modules/commit/e0125d921a288f866623661caf30d95be592e77d))
* **release:** edit yaml release ([#58](https://github.com/nullplatform/tofu-modules/issues/58)) ([b50b97e](https://github.com/nullplatform/tofu-modules/commit/b50b97ed0212e6cded7596ed5c91d2f7d75ea218))
* **scope definition:** edit lifecycle ([96d482a](https://github.com/nullplatform/tofu-modules/commit/96d482a1ac1e3c75598ed43c65835add866b23d5))
* **scope-definition-agent:** fix data http templates ([f89a4ef](https://github.com/nullplatform/tofu-modules/commit/f89a4ef56d5c281b8f3a2e993f1c14fbf3b59a4c))
* **scope-definition:** fix agent telemetry config ([#50](https://github.com/nullplatform/tofu-modules/issues/50)) ([cd59a81](https://github.com/nullplatform/tofu-modules/commit/cd59a81e4479d8761be1f4988e7d137dd7f126bf))
* **scope:** parameterize repository values ([#110](https://github.com/nullplatform/tofu-modules/issues/110)) ([297c1a3](https://github.com/nullplatform/tofu-modules/commit/297c1a3ed788faf13cc9ef76c9480ad2227db9dc))
* service definition and service association channel ([#121](https://github.com/nullplatform/tofu-modules/issues/121)) ([44e6a8e](https://github.com/nullplatform/tofu-modules/commit/44e6a8e35bf3ed9cf42b0cd090eae215e62ff71a))
* **tofu:** apply tofu fmt ([d2c4f80](https://github.com/nullplatform/tofu-modules/commit/d2c4f80a82d4e442ed5a7bdecdf94704e2447d3b))
* **tofu:** resolve conflicts ([61692e3](https://github.com/nullplatform/tofu-modules/commit/61692e3ec78365d96f9cec2eae419768731cf12b))
* **tofu:** run fmt ([371342b](https://github.com/nullplatform/tofu-modules/commit/371342bf77151e4f5c70e4e3a3a27c605af16454))


### Bug Fixes

* **acm:** fix logic ([cafffea](https://github.com/nullplatform/tofu-modules/commit/cafffea8c62d26716da2ad70564ccffc01c2f428))
* add disclaimer for registration_enabled usage ([ac1fd0a](https://github.com/nullplatform/tofu-modules/commit/ac1fd0a60b373656a922e5836a8f38fb5986e807))
* add validation for virtual_network_links ([76438d0](https://github.com/nullplatform/tofu-modules/commit/76438d08e1160f3d18e292f5bfa2c35ac7a3283e))
* added AZ private DNS variables ([8b2b714](https://github.com/nullplatform/tofu-modules/commit/8b2b7144d4a57f5a1ffaa5dbba3c851f769a92f9))
* **agent:** add extra-config variable ([1ef4815](https://github.com/nullplatform/tofu-modules/commit/1ef4815aff0c4a6ee10759de2ff4262e2955cfac))
* **agent:** add permission to verifiedpermissions ([7d2c50c](https://github.com/nullplatform/tofu-modules/commit/7d2c50cbf2afcbd16724723e3cb12e235af7ea11))
* **agent:** add permission to verifiedpermissions ([#145](https://github.com/nullplatform/tofu-modules/issues/145)) ([369012e](https://github.com/nullplatform/tofu-modules/commit/369012e79199a5f70d696a5f2dc082ed76d208b4))
* **agent:** fix repos extra variable ([dbda999](https://github.com/nullplatform/tofu-modules/commit/dbda999d04e6c5d2657653925f13b22ed952ec79))
* **agent:** fix values tmpl ([b1044bc](https://github.com/nullplatform/tofu-modules/commit/b1044bc4ce0ecb89c931cf12ef7520e55ca5633a))
* **agent:** fix values tmpl ([26721ab](https://github.com/nullplatform/tofu-modules/commit/26721ab656ec068f52b3d9945c1a15ab0c1acf4a))
* **agent:** fix values tmpl ([3640da2](https://github.com/nullplatform/tofu-modules/commit/3640da2316ed55630cda4b3f2700ba91bae0db0f))
* **agent:** fix var repo extra ([bf989fa](https://github.com/nullplatform/tofu-modules/commit/bf989faa6817e7c25407c93543a44a81633b8288))
* **agent:** refactor values agent ([46023a8](https://github.com/nullplatform/tofu-modules/commit/46023a8b68174e547695d7c3678d15b41fefffb3))
* **agent:** upgrade helm chart version ([596e05f](https://github.com/nullplatform/tofu-modules/commit/596e05f961ecd32fa8f00796f5f4cf4592cfd43b))
* **aks:** add network contributor ([0305ade](https://github.com/nullplatform/tofu-modules/commit/0305ade8dda6389a57e47cb4999abeb9e2362f5c))
* **aks:** add network contributor ([#114](https://github.com/nullplatform/tofu-modules/issues/114)) ([1542270](https://github.com/nullplatform/tofu-modules/commit/1542270b0f8a34ff52918bbdcbca42a75936f5e8))
* **alb-controller:** add perdiod sync variable ([f96191b](https://github.com/nullplatform/tofu-modules/commit/f96191bc4b7c4c7b1d15a55924dbc2128f2620a5))
* **alb-controller:** add policy to alb controller ([63596f3](https://github.com/nullplatform/tofu-modules/commit/63596f30cf3da80fbdf2a07b22dfaa3411c02d82))
* **alb-controller:** fix sa to v1 ([ab6f557](https://github.com/nullplatform/tofu-modules/commit/ab6f5574e047112dd5b5ea4a6067e6cd99f58c5f))
* **alb-controller:** fix sa to v1 ([8a9d1d3](https://github.com/nullplatform/tofu-modules/commit/8a9d1d3b083041d53fa3001c1ab51f549459fe4a))
* **asset:** fix naming policies ([743e5ba](https://github.com/nullplatform/tofu-modules/commit/743e5ba5ea99b7fe5938b6a9a412d92cd8d840d4))
* **asset:** fix naming policies ([6ecff04](https://github.com/nullplatform/tofu-modules/commit/6ecff04b4825a93bb2b9e83d53c8e41e07f9691c))
* **aws-region:** use .name instead of .region attribute in aws_region data source ([0d0912e](https://github.com/nullplatform/tofu-modules/commit/0d0912eab1a91b3d22cdf6e6f6b5116a1872c839))
* **aws-region:** use .name instead of .region attribute in aws_region data source ([#154](https://github.com/nullplatform/tofu-modules/issues/154)) ([7094878](https://github.com/nullplatform/tofu-modules/commit/7094878a5eabcd8838c9e2be967450e0028cb415))
* **azure-aks:** add role to vnet ([b40d33d](https://github.com/nullplatform/tofu-modules/commit/b40d33d4f80cbed3c552a5b4f7ac593c145ff5f3))
* **azure-aks:** principal_id variable ([6e3d54c](https://github.com/nullplatform/tofu-modules/commit/6e3d54c4bc00833161a03d4c65d0b9db8aba9b9f))
* **azure-aks:** principal_id variable ([6232bf0](https://github.com/nullplatform/tofu-modules/commit/6232bf0f44c7c99377b220f28895bd7a52039b35))
* **base-gateways:** add annottaion to LB use subnet private ([8e3b09e](https://github.com/nullplatform/tofu-modules/commit/8e3b09e0a57f0a86e0494145b69d8da0540123d7))
* **base-iam:** fix naming policies to multiple cluster ([c1d5701](https://github.com/nullplatform/tofu-modules/commit/c1d5701301797eb163c2cdbb05d194ba84201c85))
* **base:** adding gateway name parameter ([#139](https://github.com/nullplatform/tofu-modules/issues/139)) ([a47a299](https://github.com/nullplatform/tofu-modules/commit/a47a299a890570a2960b90195247de9b45d0921a))
* **base:** disabled webhook option ([2496ba4](https://github.com/nullplatform/tofu-modules/commit/2496ba4bd091f7bc8f6f2e19de18a2ff003ceee8))
* **base:** fix naming k8s-provider ([d89fe19](https://github.com/nullplatform/tofu-modules/commit/d89fe1942e4f6127718d8430d98674fd9da044f3))
* **base:** remove provider nullplarform ([#69](https://github.com/nullplatform/tofu-modules/issues/69)) ([bb376e9](https://github.com/nullplatform/tofu-modules/commit/bb376e9aa0128f5e3f485294700a212380e219eb))
* **base:** update version chart ([0bc1fbd](https://github.com/nullplatform/tofu-modules/commit/0bc1fbdd45ae873a42c13c7a8618bd5f54f140ca))
* **base:** update version chart ([#116](https://github.com/nullplatform/tofu-modules/issues/116)) ([26a1034](https://github.com/nullplatform/tofu-modules/commit/26a1034eec4285cb3fca8f8904c0a4d2da76524f))
* **base:** update version heml chart ([b8bec08](https://github.com/nullplatform/tofu-modules/commit/b8bec0826d820583f5cbbb2e1b065554e967fa15))
* **base:** upgrade version helm ([87c1aae](https://github.com/nullplatform/tofu-modules/commit/87c1aae7e7235a75f3572cad276db1c00a14aa52))
* **cert manager:** fix linter ([#95](https://github.com/nullplatform/tofu-modules/issues/95)) ([260d4c2](https://github.com/nullplatform/tofu-modules/commit/260d4c246c25f924fe49ead3801562cf188b25f4))
* **cert-manager-iam:** fix allow hosted zone ([e819f79](https://github.com/nullplatform/tofu-modules/commit/e819f79b97656a75832242d2f6be13218583baff))
* **cert-manager-iam:** fix sa name & add private zone managed ([5142697](https://github.com/nullplatform/tofu-modules/commit/51426976d172439c55700e8df560027e10be904a))
* **cert-manager:** add helm options ([7bd7b2c](https://github.com/nullplatform/tofu-modules/commit/7bd7b2cbd36dba868805f11cabaaab7966bc1d5a))
* **cert-manager:** fix namespace error and improve configuration ([7d2e296](https://github.com/nullplatform/tofu-modules/commit/7d2e29617574f887b758dd2bfc2f6d1a91a29669))
* **cert-manager:** fix namespace error and improve configuration ([4af6c98](https://github.com/nullplatform/tofu-modules/commit/4af6c98918e309b94e5e03a499316c473ed37821))
* **cert-manager:** remove deafult to mandatory variables ([351a7f9](https://github.com/nullplatform/tofu-modules/commit/351a7f98c1de121640bd9b8a29bcb8b09069114d))
* **cert-manager:** remove IRSA ([6383227](https://github.com/nullplatform/tofu-modules/commit/63832273477c7bb8220633444d28158e8554b929))
* **cert-manager:** resolve conflicts ([c6a3cb7](https://github.com/nullplatform/tofu-modules/commit/c6a3cb7e2a864038fed59334302ca2803cffb2a5))
* **chart-base:** add istio gateway security groups ([#143](https://github.com/nullplatform/tofu-modules/issues/143)) ([03fa7be](https://github.com/nullplatform/tofu-modules/commit/03fa7be2d3c9970b41935e683b5b58df71de27a1))
* commons changes readme ([ee79884](https://github.com/nullplatform/tofu-modules/commit/ee79884f8db1336642e4f8d53c3f93582b72df92))
* commons changes readme ([3207ce2](https://github.com/nullplatform/tofu-modules/commit/3207ce234f7f0e20f02748ab7026a6b1841bdb7a))
* correct typo in private_dns_resource_group_name description ([d528e53](https://github.com/nullplatform/tofu-modules/commit/d528e530763c023610302b3501a58e5d5867540c))
* correct YAML indentation in agent template ([0503606](https://github.com/nullplatform/tofu-modules/commit/0503606d322f87dacca8c8d32789c3c900397a43))
* **eks:** add aditional security gorup ([2c44375](https://github.com/nullplatform/tofu-modules/commit/2c44375a379383bc9a2f22a49eeb4086277e20e9))
* **eks:** disable node security group to avoid ALB controller conflict ([#137](https://github.com/nullplatform/tofu-modules/issues/137)) ([8cbe80b](https://github.com/nullplatform/tofu-modules/commit/8cbe80b63d8edf2763d8bb1ed88e3b9b1b64a111))
* **eks:** segretate logic of node groups ([0937b93](https://github.com/nullplatform/tofu-modules/commit/0937b93cc9c6e523c21c189d1c888ff80db384d0))
* external-dns secret and namespace depends ([fc4da0b](https://github.com/nullplatform/tofu-modules/commit/fc4da0b084006efa2964d2e35ee9d306aa1d74ce))
* external-dns secret and namespace depends ([4ee0bbd](https://github.com/nullplatform/tofu-modules/commit/4ee0bbd3b56872b85b9589c177d1e26e868506eb))
* **external-dns-iam:** add trust policy ([4fc890f](https://github.com/nullplatform/tofu-modules/commit/4fc890f92d15a9e7fdbf00b9bc3cbb4a9b447f3a))
* **external-dns:** add action external dns policy ([4752701](https://github.com/nullplatform/tofu-modules/commit/4752701633dbbcf4242134001342310161a75a89))
* **external-dns:** add manage private zone ([e0fbfff](https://github.com/nullplatform/tofu-modules/commit/e0fbfff1b83c442a652aa228f89485ff513a8f24))
* **external-dns:** add rbac  ([#141](https://github.com/nullplatform/tofu-modules/issues/141)) ([ea5c5bb](https://github.com/nullplatform/tofu-modules/commit/ea5c5bbedb559b5d797185186204353a6d65186a))
* **external-dns:** add rbac to manage dns endpoints ([546876e](https://github.com/nullplatform/tofu-modules/commit/546876e59e2706d36c10c37c832f47bf3b377ee6))
* **external-dns:** add source httproute ([ba3b6fc](https://github.com/nullplatform/tofu-modules/commit/ba3b6fc3ea16925e92ebd14059b549e39d0672a4))
* **external-dns:** add source variable ([aed8c25](https://github.com/nullplatform/tofu-modules/commit/aed8c25fe5054b8e4f842dd24c264ed535f6a42e))
* **external-dns:** change policy to variable ([#73](https://github.com/nullplatform/tofu-modules/issues/73)) ([739ae02](https://github.com/nullplatform/tofu-modules/commit/739ae02d4d8cab9bf37a1b4e020fcde62c9df18c))
* **external-dns:** delete namespace manifest ([17b7495](https://github.com/nullplatform/tofu-modules/commit/17b7495fb1808c3aa740299bb9e22fd5a3297ba9))
* **external-dns:** fix external dns varaible type ([d44879c](https://github.com/nullplatform/tofu-modules/commit/d44879ceeae517c5dec097c7fa6d19e9b8bea06c))
* **external-dns:** fix external dns varaible type ([#128](https://github.com/nullplatform/tofu-modules/issues/128)) ([af26c59](https://github.com/nullplatform/tofu-modules/commit/af26c590b04089a7202d07a09ac6e6a30feaa06c))
* **external-dns:** fix gsa_email variable ([d0e20fe](https://github.com/nullplatform/tofu-modules/commit/d0e20fec9c8bd60a57431009b9d3f6993f37c8af))
* **external-dns:** fix name chart ([b0c4d05](https://github.com/nullplatform/tofu-modules/commit/b0c4d0595f5b4a3971a6187820a0be667cc0b042))
* **external-dns:** fix name chart ([01852d9](https://github.com/nullplatform/tofu-modules/commit/01852d9b10e0a72be589566ea43720531827b21a))
* **external-dns:** fix rbac to dnsendpoint ([1e26890](https://github.com/nullplatform/tofu-modules/commit/1e268909545969d3d41005bd40d701d1cd8b7906))
* **external-dns:** fix sources ([fe50c75](https://github.com/nullplatform/tofu-modules/commit/fe50c75187b5b60c2e7f4286adc651a3186f3e88))
* **external-dns:** move zone_type to variable ([bd3ac1b](https://github.com/nullplatform/tofu-modules/commit/bd3ac1baa98cd08a693aaeaafed53a51a19330a3))
* **external-dns:** remove regsitry ([73cf983](https://github.com/nullplatform/tofu-modules/commit/73cf983930e0dbbccc37cc94ddacaff5be0bae03))
* **external-dns:** resolve conflicts ([4c9a701](https://github.com/nullplatform/tofu-modules/commit/4c9a7015daeb1664a7c33f883686955b6416bc62))
* **external-dns:** rollback name dns provider ([16ecdd9](https://github.com/nullplatform/tofu-modules/commit/16ecdd9f98c38b8b74724edf51d7d0375eb14819))
* **external-dns:** sa name ([e0bdcb6](https://github.com/nullplatform/tofu-modules/commit/e0bdcb693ee5bf62706b0212bdec136e91ba2ba7))
* **external-dns:** set default value ([#126](https://github.com/nullplatform/tofu-modules/issues/126)) ([c652f64](https://github.com/nullplatform/tofu-modules/commit/c652f64adc2e04683c6495a2eaae8dd4a810e950))
* **external-dns:** single managed hosted zone ([8dd9c20](https://github.com/nullplatform/tofu-modules/commit/8dd9c20caba37fc513d53e77a8c3e05d0bc26f18))
* **gke:** add protection destroy as false ([#102](https://github.com/nullplatform/tofu-modules/issues/102)) ([26f0788](https://github.com/nullplatform/tofu-modules/commit/26f07883fd2bf6d0f351755d0e730fecc281e49a))
* **helm:** add options to applies ([987403a](https://github.com/nullplatform/tofu-modules/commit/987403a9269659bfa8d008d9f80735675283f678))
* **helm:** add options to applies ([b64a340](https://github.com/nullplatform/tofu-modules/commit/b64a3406d23b79b8ea8388917d8661c8d214ac80))
* **iam-cert-manager:** arn role ([f9e27bd](https://github.com/nullplatform/tofu-modules/commit/f9e27bd092427636ef4e09e6ab3460bda61d2320))
* **iam-cert-manager:** arn role ([e0e112c](https://github.com/nullplatform/tofu-modules/commit/e0e112c45c48f89686cf09914a624541f2c45d43))
* **iam-cert-manager:** arn role ([65c5fb0](https://github.com/nullplatform/tofu-modules/commit/65c5fb0196413b06582cedf9df5c96f7e559049a))
* **iam-cert-manager:** arn role ([4ea5275](https://github.com/nullplatform/tofu-modules/commit/4ea52750bd23f08da11f5d9a744bafa7c5b22b33))
* **iam-cert-manager:** arn role ([63959ac](https://github.com/nullplatform/tofu-modules/commit/63959ac25ac14fe7134ec7bd1439caf1b728af63))
* **infra:** fix namespace name ([5f22a63](https://github.com/nullplatform/tofu-modules/commit/5f22a63e1a08099399feb9c67d093b62fe513b08))
* **istio:** wait for condition ([8cbe4e1](https://github.com/nullplatform/tofu-modules/commit/8cbe4e1f3452ebf9c382613b489e613dc941a1a3))
* make virtual_network_links required without default ([329f5a5](https://github.com/nullplatform/tofu-modules/commit/329f5a5a3c44d97239eb6875aa6784881a603e41))
* **null-code_reposotory:** update readme.md ([c478123](https://github.com/nullplatform/tofu-modules/commit/c4781236edf44c89c9947963a5ff685ea187637d))
* **nullplatform-base:** add security groups to gateways ([2b72d60](https://github.com/nullplatform/tofu-modules/commit/2b72d6023cd78242c773d8dbb2a1668963db07b9))
* **nullplatform:** rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([d23557a](https://github.com/nullplatform/tofu-modules/commit/d23557a6ee88e7fa3020b3f1d9d1ace9bc93d0a5))
* only azure, no gcp ([b30004c](https://github.com/nullplatform/tofu-modules/commit/b30004ca346f93a34394aa5e88626d9f911b9d4e))
* only azure, no gcp ([4556484](https://github.com/nullplatform/tofu-modules/commit/455648472f21d30c573cc4816d4d86526ff73e10))
* Parameterize ingress controller configuration ([da89217](https://github.com/nullplatform/tofu-modules/commit/da892177af9f9da1510b93a8861409fc68153f89))
* **private_dns:** make virtual_network_links required and update example ([c75b08f](https://github.com/nullplatform/tofu-modules/commit/c75b08f1950fcff94db4a4a7a0d3c87809da72d7))
* **prometheus:** fix variable  ([#60](https://github.com/nullplatform/tofu-modules/issues/60)) ([aa177c0](https://github.com/nullplatform/tofu-modules/commit/aa177c0a321233198501558d907c97f2f9d2f731))
* **release:** fix commit message ([#131](https://github.com/nullplatform/tofu-modules/issues/131)) ([eb4e239](https://github.com/nullplatform/tofu-modules/commit/eb4e2395ce90ae9b2c08425ae99888c4b04cb02f))
* **release:** fix commit message ([#88](https://github.com/nullplatform/tofu-modules/issues/88)) ([5926b7b](https://github.com/nullplatform/tofu-modules/commit/5926b7b64b739e76c4d341db480dff86adb4088e))
* remove cross-variable validations ([8d4f5cd](https://github.com/nullplatform/tofu-modules/commit/8d4f5cdb3f5d0660b846b3e13c31b5b73d77ec80))
* remove cross-variable validations from agent and external_dns ([64f34c5](https://github.com/nullplatform/tofu-modules/commit/64f34c5156cc19b751ff2c985e2c8149c4a0adfc))
* remove unnecessary information from the readme ([ead4e24](https://github.com/nullplatform/tofu-modules/commit/ead4e242ffd4032e75311ea02bced16037006abe))
* remove version argument from git source module ([ed82438](https://github.com/nullplatform/tofu-modules/commit/ed82438851aa4188bf4d2c5b38c727d7e72f15ec))
* remove version argument from git source module ([041f1ba](https://github.com/nullplatform/tofu-modules/commit/041f1ba9aa6e0fa2425f53a60170338d55ff6fa4))
* rename agent API key to AGENT-ASSOCIATION with minimal permissions ([#92](https://github.com/nullplatform/tofu-modules/issues/92)) ([1fb44b2](https://github.com/nullplatform/tofu-modules/commit/1fb44b2c7ead437e082142157baad98ee98d6a66))
* rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([#117](https://github.com/nullplatform/tofu-modules/issues/117)) ([1ed79ba](https://github.com/nullplatform/tofu-modules/commit/1ed79ba7773d7b1f9792215623d4a3b40a988443))
* **route53:** disable output acm ([1dc1601](https://github.com/nullplatform/tofu-modules/commit/1dc1601a08178f562c3f51a18d4cc54ac7bf4a47))
* **route53:** disabled ACM ([413144d](https://github.com/nullplatform/tofu-modules/commit/413144d7e921cf9c81a6977b68e98645d96d391c))
* **scope_definition_agent_association:** add devops role to channel API key ([dc92016](https://github.com/nullplatform/tofu-modules/commit/dc9201607fa32be697b9f44bc022d2bee7789ee8))
* **scope_definition_agent_association:** use ops role instead of devops ([6012a4a](https://github.com/nullplatform/tofu-modules/commit/6012a4a0966511fc7ca3660aeb6821eed64fd6f6))
* **scope:** Add support for icon and annotations in service action spec definition ([#82](https://github.com/nullplatform/tofu-modules/issues/82)) ([5c7c1bb](https://github.com/nullplatform/tofu-modules/commit/5c7c1bbd677f3644c7e2df639e3cc25d336b30f0))
* **scope:** delete wrong file ([e0f3da8](https://github.com/nullplatform/tofu-modules/commit/e0f3da883d7ad24cbebd8de7fa2fc6bb4d1ee169))
* **scope:** fix naming reference scope association ([4f7059e](https://github.com/nullplatform/tofu-modules/commit/4f7059e067cf82c36d91467933f53406f2359e04))
* **scope:** fix naming reference scope association ([#75](https://github.com/nullplatform/tofu-modules/issues/75)) ([fec4c30](https://github.com/nullplatform/tofu-modules/commit/fec4c309122d02f3986f9bad171e04efaa08b729))
* **scope:** Fixing typo in annotation in scope definition module ([#85](https://github.com/nullplatform/tofu-modules/issues/85)) ([75a0d48](https://github.com/nullplatform/tofu-modules/commit/75a0d48a672152e3cf27c4ba907736d5fb75c634))
* secret ([6360c94](https://github.com/nullplatform/tofu-modules/commit/6360c94ceee3fcefec831f9cfeb12402e8857f2f))
* secret ([5f0885c](https://github.com/nullplatform/tofu-modules/commit/5f0885cade1428a7b0bf40c71cae7db76c474395))
* **service-definition:** simplify link specifications to use only links/ directory ([#149](https://github.com/nullplatform/tofu-modules/issues/149)) ([6db7d61](https://github.com/nullplatform/tofu-modules/commit/6db7d61765e8b08bafde28e3d682009b32f21fdd))
* standardize module variables and documentation ([9740af8](https://github.com/nullplatform/tofu-modules/commit/9740af81941c4add31dd1dfde3a000fe2ac44e5f))
* standardize module variables and documentation ([df30a24](https://github.com/nullplatform/tofu-modules/commit/df30a245c73b8a777d85c94200cdceefd1dcb521))
* **tofu-modules:** update varibles & readme ([8de37f1](https://github.com/nullplatform/tofu-modules/commit/8de37f1576b42935d114c57dc0686fbc33c2a186))
* **tofu:** fmt ([a9da839](https://github.com/nullplatform/tofu-modules/commit/a9da83956908a28fd9796a52768d0c8656d274f7))
* **tofu:** resolve conflicts ([013628f](https://github.com/nullplatform/tofu-modules/commit/013628f8e0530d20d0622f58008ea47b2970e54a))
* trigger release ([#150](https://github.com/nullplatform/tofu-modules/issues/150)) ([eaa6a66](https://github.com/nullplatform/tofu-modules/commit/eaa6a667032be9c330d84f70996f732d8444d812))
* unify cert-manager templates to handle all cloud providers ([e38db55](https://github.com/nullplatform/tofu-modules/commit/e38db55a01572d033ff8934e3e22a72b24f531f5))
* update cert-manager webhook config and improve README ([945f9a7](https://github.com/nullplatform/tofu-modules/commit/945f9a7b273408603fdbb01a11db5b7f6dc2a73f))
* update cert-manager webhook config and improve README ([cd36b2b](https://github.com/nullplatform/tofu-modules/commit/cd36b2bdf793224b3ba469b913cf525055319a18))
* update to v0.15.0 and replace resource_group_name for parent_id ([535b4e8](https://github.com/nullplatform/tofu-modules/commit/535b4e8d677b3186066ab1c06fd8f6c7f8a653e4))
* update to v0.15.0 and replace resource_group_name for parent_id ([#53](https://github.com/nullplatform/tofu-modules/issues/53)) ([fe32430](https://github.com/nullplatform/tofu-modules/commit/fe3243067b684682be22661c993033cb2094f4fc))
* use ternary operator instead of coalesce for null ([53ec48f](https://github.com/nullplatform/tofu-modules/commit/53ec48f2a4c990d2ca8b4159c11113a5057f708f))
* **workflows:** add condition branch release ([cc4b976](https://github.com/nullplatform/tofu-modules/commit/cc4b976b70fc72025ecd50e384c8c9a714f57cef))
* **workflows:** add condition branch release ([855d6f6](https://github.com/nullplatform/tofu-modules/commit/855d6f6d99a7847704b3a461e096a741d739e252))

## [1.22.1](https://github.com/nullplatform/tofu-modules/compare/v1.22.0...v1.22.1) (2026-01-23)


### Bug Fixes

* **agent:** add permission to verifiedpermissions ([#145](https://github.com/nullplatform/tofu-modules/issues/145)) ([369012e](https://github.com/nullplatform/tofu-modules/commit/369012e79199a5f70d696a5f2dc082ed76d208b4))
* **service-definition:** simplify link specifications to use only links/ directory ([#149](https://github.com/nullplatform/tofu-modules/issues/149)) ([6db7d61](https://github.com/nullplatform/tofu-modules/commit/6db7d61765e8b08bafde28e3d682009b32f21fdd))
* **tofu:** fmt ([a9da839](https://github.com/nullplatform/tofu-modules/commit/a9da83956908a28fd9796a52768d0c8656d274f7))
* **tofu:** resolve conflicts ([013628f](https://github.com/nullplatform/tofu-modules/commit/013628f8e0530d20d0622f58008ea47b2970e54a))
* trigger release ([#150](https://github.com/nullplatform/tofu-modules/issues/150)) ([eaa6a66](https://github.com/nullplatform/tofu-modules/commit/eaa6a667032be9c330d84f70996f732d8444d812))

## [1.22.2](https://github.com/nullplatform/tofu-modules/compare/v1.22.1...v1.22.2) (2026-01-22)


### Bug Fixes

* trigger release ([#150](https://github.com/nullplatform/tofu-modules/issues/150)) ([466546a](https://github.com/nullplatform/tofu-modules/commit/466546a9ca80d39037a02bcdb7acb8e41c9d6923))

## [1.22.1](https://github.com/nullplatform/tofu-modules/compare/v1.22.0...v1.22.1) (2026-01-22)


### Bug Fixes

* **agent:** add permission to verifiedpermissions ([#145](https://github.com/nullplatform/tofu-modules/issues/145)) ([369012e](https://github.com/nullplatform/tofu-modules/commit/369012e79199a5f70d696a5f2dc082ed76d208b4))
* **tofu:** fmt ([a9da839](https://github.com/nullplatform/tofu-modules/commit/a9da83956908a28fd9796a52768d0c8656d274f7))
* **tofu:** resolve conflicts ([013628f](https://github.com/nullplatform/tofu-modules/commit/013628f8e0530d20d0622f58008ea47b2970e54a))

## [1.22.0](https://github.com/nullplatform/tofu-modules/compare/v1.21.4...v1.22.0) (2026-01-21)


### Features

* **oci:** add support for oci ([#146](https://github.com/nullplatform/tofu-modules/issues/146)) ([ffaa72d](https://github.com/nullplatform/tofu-modules/commit/ffaa72d6d529ef168a422b7a4242a80a56920104))

## [1.21.4](https://github.com/nullplatform/tofu-modules/compare/v1.21.3...v1.21.4) (2026-01-21)


### Bug Fixes

* **chart-base:** add istio gateway security groups ([#143](https://github.com/nullplatform/tofu-modules/issues/143)) ([03fa7be](https://github.com/nullplatform/tofu-modules/commit/03fa7be2d3c9970b41935e683b5b58df71de27a1))

## [1.21.3](https://github.com/nullplatform/tofu-modules/compare/v1.21.2...v1.21.3) (2026-01-20)


### Bug Fixes

* **external-dns:** add rbac  ([#141](https://github.com/nullplatform/tofu-modules/issues/141)) ([ea5c5bb](https://github.com/nullplatform/tofu-modules/commit/ea5c5bbedb559b5d797185186204353a6d65186a))

## [1.21.2](https://github.com/nullplatform/tofu-modules/compare/v1.21.1...v1.21.2) (2026-01-19)


### Bug Fixes

* **base:** adding gateway name parameter ([#139](https://github.com/nullplatform/tofu-modules/issues/139)) ([a47a299](https://github.com/nullplatform/tofu-modules/commit/a47a299a890570a2960b90195247de9b45d0921a))

## [1.21.1](https://github.com/nullplatform/tofu-modules/compare/v1.21.0...v1.21.1) (2026-01-19)


### Bug Fixes

* **eks:** disable node security group to avoid ALB controller conflict ([#137](https://github.com/nullplatform/tofu-modules/issues/137)) ([8cbe80b](https://github.com/nullplatform/tofu-modules/commit/8cbe80b63d8edf2763d8bb1ed88e3b9b1b64a111))

## [1.21.0](https://github.com/nullplatform/tofu-modules/compare/v1.20.3...v1.21.0) (2026-01-15)


### Features

* **provider:** add support for azure devops ([#133](https://github.com/nullplatform/tofu-modules/issues/133)) ([e0125d9](https://github.com/nullplatform/tofu-modules/commit/e0125d921a288f866623661caf30d95be592e77d))

## [1.20.3](https://github.com/nullplatform/tofu-modules/compare/v1.20.2...v1.20.3) (2026-01-13)


### Bug Fixes

* **release:** fix commit message ([#131](https://github.com/nullplatform/tofu-modules/issues/131)) ([eb4e239](https://github.com/nullplatform/tofu-modules/commit/eb4e2395ce90ae9b2c08425ae99888c4b04cb02f))

## [1.20.2](https://github.com/nullplatform/tofu-modules/compare/v1.20.1...v1.20.2) (2026-01-12)


### Bug Fixes

* **external-dns:** fix external dns varaible type ([d44879c](https://github.com/nullplatform/tofu-modules/commit/d44879ceeae517c5dec097c7fa6d19e9b8bea06c))
* **external-dns:** fix external dns varaible type ([#128](https://github.com/nullplatform/tofu-modules/issues/128)) ([af26c59](https://github.com/nullplatform/tofu-modules/commit/af26c590b04089a7202d07a09ac6e6a30feaa06c))

## [1.20.1](https://github.com/nullplatform/tofu-modules/compare/v1.20.0...v1.20.1) (2026-01-12)


### Bug Fixes

* **external-dns:** set default value ([#126](https://github.com/nullplatform/tofu-modules/issues/126)) ([c652f64](https://github.com/nullplatform/tofu-modules/commit/c652f64adc2e04683c6495a2eaae8dd4a810e950))

## [1.20.0](https://github.com/nullplatform/tofu-modules/compare/v1.19.0...v1.20.0) (2026-01-12)


### Features

* service definition and service association channel ([#121](https://github.com/nullplatform/tofu-modules/issues/121)) ([44e6a8e](https://github.com/nullplatform/tofu-modules/commit/44e6a8e35bf3ed9cf42b0cd090eae215e62ff71a))

## [1.19.0](https://github.com/nullplatform/tofu-modules/compare/v1.18.0...v1.19.0) (2026-01-12)


### Features

* aks acr integration ([#120](https://github.com/nullplatform/tofu-modules/issues/120)) ([e2237b6](https://github.com/nullplatform/tofu-modules/commit/e2237b608ee9ccfabb40582582ab0e664640e13a))

## [1.18.0](https://github.com/nullplatform/tofu-modules/compare/v1.17.2...v1.18.0) (2026-01-12)


### Features

* **chart:** new version of charts ([#122](https://github.com/nullplatform/tofu-modules/issues/122)) ([83a8b39](https://github.com/nullplatform/tofu-modules/commit/83a8b399b836ca053fe8fc7b8689d1c198cd4e32))

## [1.17.2](https://github.com/nullplatform/tofu-modules/compare/v1.17.1...v1.17.2) (2026-01-12)


### Bug Fixes

* add disclaimer for registration_enabled usage ([ac1fd0a](https://github.com/nullplatform/tofu-modules/commit/ac1fd0a60b373656a922e5836a8f38fb5986e807))
* add validation for virtual_network_links ([76438d0](https://github.com/nullplatform/tofu-modules/commit/76438d08e1160f3d18e292f5bfa2c35ac7a3283e))
* make virtual_network_links required without default ([329f5a5](https://github.com/nullplatform/tofu-modules/commit/329f5a5a3c44d97239eb6875aa6784881a603e41))
* **private_dns:** make virtual_network_links required and update example ([c75b08f](https://github.com/nullplatform/tofu-modules/commit/c75b08f1950fcff94db4a4a7a0d3c87809da72d7))
* rename api key to SCOPE_DEFINITION_AGENT_ASSOCIATION ([#117](https://github.com/nullplatform/tofu-modules/issues/117)) ([1ed79ba](https://github.com/nullplatform/tofu-modules/commit/1ed79ba7773d7b1f9792215623d4a3b40a988443))

## [1.17.1](https://github.com/nullplatform/tofu-modules/compare/v1.17.0...v1.17.1) (2026-01-09)


### Bug Fixes

* **aks:** add network contributor ([0305ade](https://github.com/nullplatform/tofu-modules/commit/0305ade8dda6389a57e47cb4999abeb9e2362f5c))
* **aks:** add network contributor ([#114](https://github.com/nullplatform/tofu-modules/issues/114)) ([1542270](https://github.com/nullplatform/tofu-modules/commit/1542270b0f8a34ff52918bbdcbca42a75936f5e8))
* **azure-aks:** add role to vnet ([b40d33d](https://github.com/nullplatform/tofu-modules/commit/b40d33d4f80cbed3c552a5b4f7ac593c145ff5f3))
* **azure-aks:** principal_id variable ([6e3d54c](https://github.com/nullplatform/tofu-modules/commit/6e3d54c4bc00833161a03d4c65d0b9db8aba9b9f))
* **azure-aks:** principal_id variable ([6232bf0](https://github.com/nullplatform/tofu-modules/commit/6232bf0f44c7c99377b220f28895bd7a52039b35))
* **base-gateways:** add annottaion to LB use subnet private ([8e3b09e](https://github.com/nullplatform/tofu-modules/commit/8e3b09e0a57f0a86e0494145b69d8da0540123d7))
* **base:** update version chart ([0bc1fbd](https://github.com/nullplatform/tofu-modules/commit/0bc1fbdd45ae873a42c13c7a8618bd5f54f140ca))
* **base:** update version chart ([#116](https://github.com/nullplatform/tofu-modules/issues/116)) ([26a1034](https://github.com/nullplatform/tofu-modules/commit/26a1034eec4285cb3fca8f8904c0a4d2da76524f))

## [1.17.0](https://github.com/nullplatform/tofu-modules/compare/v1.16.0...v1.17.0) (2026-01-07)


### Features

* **scope:** parameterize repository values ([#110](https://github.com/nullplatform/tofu-modules/issues/110)) ([297c1a3](https://github.com/nullplatform/tofu-modules/commit/297c1a3ed788faf13cc9ef76c9480ad2227db9dc))

## [1.16.0](https://github.com/nullplatform/tofu-modules/compare/v1.15.1...v1.16.0) (2026-01-05)


### Features

* **agent:** add config external-dns to aws config ([3d69436](https://github.com/nullplatform/tofu-modules/commit/3d694365764e92a23a0c1f2c2a076c644801d2d0))
* **agent:** add config external-dns to aws config ([#105](https://github.com/nullplatform/tofu-modules/issues/105)) ([1a828f9](https://github.com/nullplatform/tofu-modules/commit/1a828f97f671ea4dfcdf34bb49ee7e21ec5dac43))
* **agent:** move identical variables to global configuration ([2b78254](https://github.com/nullplatform/tofu-modules/commit/2b78254ab4d16251ac3d1c4504189b5ce3201841))

## [1.15.1](https://github.com/nullplatform/tofu-modules/compare/v1.15.0...v1.15.1) (2025-12-30)


### Bug Fixes

* **gke:** add protection destroy as false ([#102](https://github.com/nullplatform/tofu-modules/issues/102)) ([26f0788](https://github.com/nullplatform/tofu-modules/commit/26f07883fd2bf6d0f351755d0e730fecc281e49a))

## [1.15.0](https://github.com/nullplatform/tofu-modules/compare/v1.14.0...v1.15.0) (2025-12-30)


### Features

* **external-dns:** resolve conflicts ([4f71b63](https://github.com/nullplatform/tofu-modules/commit/4f71b6359456c3c4e201deec7aed30c6b72092bd))
* **tofu:** run fmt ([371342b](https://github.com/nullplatform/tofu-modules/commit/371342bf77151e4f5c70e4e3a3a27c605af16454))

## [1.14.0](https://github.com/nullplatform/tofu-modules/compare/v1.13.0...v1.14.0) (2025-12-29)


### Features

* **azure:** Add private DNS zone module ([#90](https://github.com/nullplatform/tofu-modules/issues/90)) ([5d4399e](https://github.com/nullplatform/tofu-modules/commit/5d4399ea5f1823cc5d96c1075083b74d426b4ff1))


### Bug Fixes

* rename agent API key to AGENT-ASSOCIATION with minimal permissions ([#92](https://github.com/nullplatform/tofu-modules/issues/92)) ([1fb44b2](https://github.com/nullplatform/tofu-modules/commit/1fb44b2c7ead437e082142157baad98ee98d6a66))

## [1.13.0](https://github.com/nullplatform/tofu-modules/compare/v1.12.10...v1.13.0) (2025-12-29)


### Features

* **external-dns:** support multi external dns ([#97](https://github.com/nullplatform/tofu-modules/issues/97)) ([3ddbd8e](https://github.com/nullplatform/tofu-modules/commit/3ddbd8ebf152722be693539493229a6f6098a27c))

## [1.12.10](https://github.com/nullplatform/tofu-modules/compare/v1.12.9...v1.12.10) (2025-12-23)


### Bug Fixes

* **cert manager:** fix linter ([#95](https://github.com/nullplatform/tofu-modules/issues/95)) ([260d4c2](https://github.com/nullplatform/tofu-modules/commit/260d4c246c25f924fe49ead3801562cf188b25f4))

## [1.12.9](https://github.com/nullplatform/tofu-modules/compare/v1.12.8...v1.12.9) (2025-12-23)


### Bug Fixes

* update to v0.15.0 and replace resource_group_name with parent_id ([#53](https://github.com/nullplatform/tofu-modules/issues/53)) ([fe32430](https://github.com/nullplatform/tofu-modules/commit/fe3243067b684682be22661c993033cb2094f4fc))

## [1.12.8](https://github.com/nullplatform/tofu-modules/compare/v1.12.7...v1.12.8) (2025-12-22)


### Bug Fixes

* **release:** fix commit message ([#88](https://github.com/nullplatform/tofu-modules/issues/88)) ([5926b7b](https://github.com/nullplatform/tofu-modules/commit/5926b7b64b739e76c4d341db480dff86adb4088e))

## [1.12.7](https://github.com/nullplatform/tofu-modules/compare/v1.12.6...v1.12.7) (2025-12-18)


### Bug Fixes

* **scope:** Fixing typo in annotation in scope definition module ([#85](https://github.com/nullplatform/tofu-modules/issues/85)) ([75a0d48](https://github.com/nullplatform/tofu-modules/commit/75a0d48a672152e3cf27c4ba907736d5fb75c634))

## [1.12.6](https://github.com/nullplatform/tofu-modules/compare/v1.12.5...v1.12.6) (2025-12-18)


### Bug Fixes

* **scope:** Add support for icon and annotations in service action spec definition ([#82](https://github.com/nullplatform/tofu-modules/issues/82)) ([5c7c1bb](https://github.com/nullplatform/tofu-modules/commit/5c7c1bbd677f3644c7e2df639e3cc25d336b30f0))

## [1.12.5](https://github.com/nullplatform/tofu-modules/compare/v1.12.4...v1.12.5) (2025-12-15)


### Bug Fixes

* **external-dns:** fix gsa_email variable ([d0e20fe](https://github.com/nullplatform/tofu-modules/commit/d0e20fec9c8bd60a57431009b9d3f6993f37c8af))

## [1.12.4](https://github.com/nullplatform/tofu-modules/compare/v1.12.3...v1.12.4) (2025-12-12)


### Bug Fixes

* **agent:** add extra-config variable ([1ef4815](https://github.com/nullplatform/tofu-modules/commit/1ef4815aff0c4a6ee10759de2ff4262e2955cfac))
* **agent:** fix repos extra variable ([dbda999](https://github.com/nullplatform/tofu-modules/commit/dbda999d04e6c5d2657653925f13b22ed952ec79))
* **agent:** fix values tmpl ([b1044bc](https://github.com/nullplatform/tofu-modules/commit/b1044bc4ce0ecb89c931cf12ef7520e55ca5633a))
* **agent:** fix values tmpl ([26721ab](https://github.com/nullplatform/tofu-modules/commit/26721ab656ec068f52b3d9945c1a15ab0c1acf4a))
* **agent:** fix values tmpl ([3640da2](https://github.com/nullplatform/tofu-modules/commit/3640da2316ed55630cda4b3f2700ba91bae0db0f))
* **agent:** fix var repo extra ([bf989fa](https://github.com/nullplatform/tofu-modules/commit/bf989faa6817e7c25407c93543a44a81633b8288))
* **agent:** refactor values agent ([46023a8](https://github.com/nullplatform/tofu-modules/commit/46023a8b68174e547695d7c3678d15b41fefffb3))
* **agent:** upgrade helm chart version ([596e05f](https://github.com/nullplatform/tofu-modules/commit/596e05f961ecd32fa8f00796f5f4cf4592cfd43b))
* **alb-controller:** add perdiod sync variable ([f96191b](https://github.com/nullplatform/tofu-modules/commit/f96191bc4b7c4c7b1d15a55924dbc2128f2620a5))
* **alb-controller:** add policy to alb controller ([63596f3](https://github.com/nullplatform/tofu-modules/commit/63596f30cf3da80fbdf2a07b22dfaa3411c02d82))
* **asset:** fix naming policies ([743e5ba](https://github.com/nullplatform/tofu-modules/commit/743e5ba5ea99b7fe5938b6a9a412d92cd8d840d4))
* **asset:** fix naming policies ([6ecff04](https://github.com/nullplatform/tofu-modules/commit/6ecff04b4825a93bb2b9e83d53c8e41e07f9691c))
* **base-iam:** fix naming policies to multiple cluster ([c1d5701](https://github.com/nullplatform/tofu-modules/commit/c1d5701301797eb163c2cdbb05d194ba84201c85))
* **base:** fix naming k8s-provider ([d89fe19](https://github.com/nullplatform/tofu-modules/commit/d89fe1942e4f6127718d8430d98674fd9da044f3))
* **base:** upgrade version helm ([87c1aae](https://github.com/nullplatform/tofu-modules/commit/87c1aae7e7235a75f3572cad276db1c00a14aa52))

## [1.12.3](https://github.com/nullplatform/tofu-modules/compare/v1.12.2...v1.12.3) (2025-12-06)


### Bug Fixes

* **scope:** delete wrong file ([e0f3da8](https://github.com/nullplatform/tofu-modules/commit/e0f3da883d7ad24cbebd8de7fa2fc6bb4d1ee169))
* **scope:** fix naming reference scope association ([4f7059e](https://github.com/nullplatform/tofu-modules/commit/4f7059e067cf82c36d91467933f53406f2359e04))
* **scope:** fix naming reference scope association ([#75](https://github.com/nullplatform/tofu-modules/issues/75)) ([fec4c30](https://github.com/nullplatform/tofu-modules/commit/fec4c309122d02f3986f9bad171e04efaa08b729))

## [1.12.2](https://github.com/nullplatform/tofu-modules/compare/v1.12.1...v1.12.2) (2025-11-26)


### Bug Fixes

* **external-dns:** change policy to variable ([#73](https://github.com/nullplatform/tofu-modules/issues/73)) ([739ae02](https://github.com/nullplatform/tofu-modules/commit/739ae02d4d8cab9bf37a1b4e020fcde62c9df18c))

## [1.12.1](https://github.com/nullplatform/tofu-modules/compare/v1.12.0...v1.12.1) (2025-11-26)


### Bug Fixes

* **base:** remove provider nullplatform ([#69](https://github.com/nullplatform/tofu-modules/issues/69)) ([bb376e9](https://github.com/nullplatform/tofu-modules/commit/bb376e9aa0128f5e3f485294700a212380e219eb))

## [1.12.0](https://github.com/nullplatform/tofu-modules/compare/v1.11.0...v1.12.0) (2025-11-25)


### Features

* **main:** add PR to execute linter & docs ([81ebff6](https://github.com/nullplatform/tofu-modules/commit/81ebff67c08200b31b55ba6974d31f4b6a245b57))
* **main:** rollback ([1681548](https://github.com/nullplatform/tofu-modules/commit/16815482cd040b4e4ba4259b4342c7bafb3be98a))
* **scope-definition-agent:** fix data http templates ([f89a4ef](https://github.com/nullplatform/tofu-modules/commit/f89a4ef56d5c281b8f3a2e993f1c14fbf3b59a4c))

## [1.11.0](https://github.com/nullplatform/tofu-modules/compare/v1.10.1...v1.11.0) (2025-11-19)


### Features

* edit readme ([#63](https://github.com/nullplatform/tofu-modules/issues/63)) ([12cb339](https://github.com/nullplatform/tofu-modules/commit/12cb339e7bf54de460251abb328da95de54e5d39))

## [1.10.1](https://github.com/nullplatform/tofu-modules/compare/v1.10.0...v1.10.1) (2025-11-19)


### Bug Fixes

* **prometheus:** fix variable  ([#60](https://github.com/nullplatform/tofu-modules/issues/60)) ([aa177c0](https://github.com/nullplatform/tofu-modules/commit/aa177c0a321233198501558d907c97f2f9d2f731))

## [1.10.0](https://github.com/nullplatform/tofu-modules/compare/v1.9.0...v1.10.0) (2025-11-17)


### Features

* **release:** edit yaml release ([#58](https://github.com/nullplatform/tofu-modules/issues/58)) ([b50b97e](https://github.com/nullplatform/tofu-modules/commit/b50b97ed0212e6cded7596ed5c91d2f7d75ea218))

## [1.9.0](https://github.com/nullplatform/tofu-modules/compare/v1.8.0...v1.9.0) (2025-11-17)


### Features

* **prometheus:** edit variables ([#56](https://github.com/nullplatform/tofu-modules/issues/56)) ([45ddc88](https://github.com/nullplatform/tofu-modules/commit/45ddc880afc48a4f93de6f132603ad3a4e73dfb1))

## [1.8.0](https://github.com/nullplatform/tofu-modules/compare/v1.7.0...v1.8.0) (2025-11-12)


### Features

* **scope-definition:** fix agent telemetry config ([#50](https://github.com/nullplatform/tofu-modules/issues/50)) ([cd59a81](https://github.com/nullplatform/tofu-modules/commit/cd59a81e4479d8761be1f4988e7d137dd7f126bf))

## [1.7.0](https://github.com/nullplatform/tofu-modules/compare/v1.6.0...v1.7.0) (2025-11-12)


### Features

* **agent:** add azure to agent ([0bde56c](https://github.com/nullplatform/tofu-modules/commit/0bde56cf16e18934d419d8185ef40007fc4cad61))
* **agent:** fix cert-manager name templates ([a3913db](https://github.com/nullplatform/tofu-modules/commit/a3913dbe5e2737e724a1c7c561c33ab4dd558a8c))
* **external-dns:** add validation to variables ([c4c3e36](https://github.com/nullplatform/tofu-modules/commit/c4c3e364923802d118ab7557ce545f356bb59275))
* **external-dns:** add validation to variables ([d091739](https://github.com/nullplatform/tofu-modules/commit/d0917390351562ac3449e4f562661295f3ce58fc))
* **external-dns:** fix init script ([a2c35fd](https://github.com/nullplatform/tofu-modules/commit/a2c35fd598cc57e212cf6e9b18e52ad6d5387224))
* **tofu:** resolve conflicts ([61692e3](https://github.com/nullplatform/tofu-modules/commit/61692e3ec78365d96f9cec2eae419768731cf12b))

## [1.6.0](https://github.com/nullplatform/tofu-modules/compare/v1.5.3...v1.6.0) (2025-11-11)


### Features

* add support for prometheus operator ([5e85aa1](https://github.com/nullplatform/tofu-modules/commit/5e85aa1bc1c49c926d1747ddd670d046b4d7e5d6))
* add support for Prometheus Operator ([f1c6e08](https://github.com/nullplatform/tofu-modules/commit/f1c6e080b1be49f575e625202c72a6aa03011ea9))
* add support for Prometheus Operator ([9e1db19](https://github.com/nullplatform/tofu-modules/commit/9e1db198732650b24e06e76592765c647b0d35b5))
* add support for Prometheus Operator ([11557ea](https://github.com/nullplatform/tofu-modules/commit/11557eabc0950e07b216e7c4eb7fb78a8b48dd8c))

## [1.5.3](https://github.com/nullplatform/tofu-modules/compare/v1.5.2...v1.5.3) (2025-11-07)


### Bug Fixes

* update cert-manager webhook config and improve README ([945f9a7](https://github.com/nullplatform/tofu-modules/commit/945f9a7b273408603fdbb01a11db5b7f6dc2a73f))
* update cert-manager webhook config and improve README ([cd36b2b](https://github.com/nullplatform/tofu-modules/commit/cd36b2bdf793224b3ba469b913cf525055319a18))

## [1.5.2](https://github.com/nullplatform/tofu-modules/compare/v1.5.1...v1.5.2) (2025-11-06)


### Bug Fixes

* **cert-manager:** fix namespace error and improve configuration ([4af6c98](https://github.com/nullplatform/tofu-modules/commit/4af6c98918e309b94e5e03a499316c473ed37821))
* common changes readme ([3207ce2](https://github.com/nullplatform/tofu-modules/commit/3207ce234f7f0e20f02748ab7026a6b1841bdb7a))
* external-dns secret and namespace depends ([4ee0bbd](https://github.com/nullplatform/tofu-modules/commit/4ee0bbd3b56872b85b9589c177d1e26e868506eb))
* only azure, no gcp ([4556484](https://github.com/nullplatform/tofu-modules/commit/455648472f21d30c573cc4816d4d86526ff73e10))
* remove version argument from git source module ([ed82438](https://github.com/nullplatform/tofu-modules/commit/ed82438851aa4188bf4d2c5b38c727d7e72f15ec))
* remove version argument from git source module ([041f1ba](https://github.com/nullplatform/tofu-modules/commit/041f1ba9aa6e0fa2425f53a60170338d55ff6fa4))
* secret ([5f0885c](https://github.com/nullplatform/tofu-modules/commit/5f0885cade1428a7b0bf40c71cae7db76c474395))

## [1.5.1](https://github.com/nullplatform/tofu-modules/compare/v1.5.0...v1.5.1) (2025-11-05)


### Bug Fixes

* remove unnecessary information from the readme ([ead4e24](https://github.com/nullplatform/tofu-modules/commit/ead4e242ffd4032e75311ea02bced16037006abe))
* standardize module variables and documentation ([9740af8](https://github.com/nullplatform/tofu-modules/commit/9740af81941c4add31dd1dfde3a000fe2ac44e5f))
* standardize module variables and documentation ([df30a24](https://github.com/nullplatform/tofu-modules/commit/df30a245c73b8a777d85c94200cdceefd1dcb521))

## [1.5.0](https://github.com/nullplatform/tofu-modules/compare/v1.4.0...v1.5.0) (2025-11-04)


### Features

* **agent:** add multi cloud ([adbaa97](https://github.com/nullplatform/tofu-modules/commit/adbaa976964f8531cdf372985378e82ff225375a))
* **agent:** fix image tag variable ([667da65](https://github.com/nullplatform/tofu-modules/commit/667da65400dc18b5758679dd724c0de6b3586ab5))
* **agent:** fix readme ([96faf72](https://github.com/nullplatform/tofu-modules/commit/96faf7202f3d61b276a80744db80f538f4fa2369))
* **agent:** fix template default ([dc225b5](https://github.com/nullplatform/tofu-modules/commit/dc225b5a1c16a7f6fc1e29537ad4dc74df76dca1))
* **agent:** fix template default ([9ac324c](https://github.com/nullplatform/tofu-modules/commit/9ac324c114baa4be482d06779f067b9c10dff051))
* **agent:** move image-tag variable ([f9ac77b](https://github.com/nullplatform/tofu-modules/commit/f9ac77b09422040b97b25609032afc56373b572d))
* **agent:** move image-tag variable ([8c0c483](https://github.com/nullplatform/tofu-modules/commit/8c0c483592acd44ada02c81ea4346f2716c8696f))
* **agent:** tofu fmt ([e5aa787](https://github.com/nullplatform/tofu-modules/commit/e5aa787583afb204ce32e4b22873bcfa1297d997))
* **aws-iam:** add aws iam module ([8f53196](https://github.com/nullplatform/tofu-modules/commit/8f53196411950664824cd1a4baece7fa8c986df4))
* **aws-iam:** add aws iam module ([f728ef3](https://github.com/nullplatform/tofu-modules/commit/f728ef3aed084baffb5e639768041a821601b52a))
* **aws-iam:** add output to role arn ([ac7676d](https://github.com/nullplatform/tofu-modules/commit/ac7676d9ce5f652ed3c9b46450bcae2149fffcc8))

## [1.4.0](https://github.com/nullplatform/tofu-modules/compare/v1.3.1...v1.4.0) (2025-10-30)


### Features

* add agent, scope, and scope association ([f508cca](https://github.com/nullplatform/tofu-modules/commit/f508ccaf263835b7fc53263bbce4d142976d1cb4))
* add agnostic agent ([1d1d5e3](https://github.com/nullplatform/tofu-modules/commit/1d1d5e35720864e035f3995237365392b453f83e))
* add scope definition agent association ([416526d](https://github.com/nullplatform/tofu-modules/commit/416526d72150a2a1adba90263c1d67955e623ce3))
* add scope definition modules ([eba0ba3](https://github.com/nullplatform/tofu-modules/commit/eba0ba36e80fdd8245523e78fc376e24930039f3))
* pipeline ([25c0a28](https://github.com/nullplatform/tofu-modules/commit/25c0a288cdfe4384d888935159ce7d1de126706b))

## [1.3.1](https://github.com/nullplatform/tofu-modules/compare/v1.3.0...v1.3.1) (2025-10-27)


### Bug Fixes

* **workflows:** add condition branch release ([cc4b976](https://github.com/nullplatform/tofu-modules/commit/cc4b976b70fc72025ecd50e384c8c9a714f57cef))
* **workflows:** add condition branch release ([855d6f6](https://github.com/nullplatform/tofu-modules/commit/855d6f6d99a7847704b3a461e096a741d739e252))

## [1.3.0](https://github.com/nullplatform/tofu-modules/compare/v1.2.0...v1.3.0) (2025-10-27)


### Features

* add aks module ([ef313d9](https://github.com/nullplatform/tofu-modules/commit/ef313d9077f3d69e207fcff5d3f4aabd64b539d0))
* add data tenant id ([993dd15](https://github.com/nullplatform/tofu-modules/commit/993dd15bfd9320f753bf26fd43d5da972bec6331))
* add output vnet ([d20b871](https://github.com/nullplatform/tofu-modules/commit/d20b871bc710eee36700b2a1e3784384820f1a9e))
* add sku input ([01450ac](https://github.com/nullplatform/tofu-modules/commit/01450ac176e4f0f96621038e5f7158ed5b6dc5f2))
* add sku input ([78107a9](https://github.com/nullplatform/tofu-modules/commit/78107a9b62188bc4bda3cc1fe29f4c26de114b40))
* add sku input ([faa4700](https://github.com/nullplatform/tofu-modules/commit/faa470032de8b8b8ba7b9b4ee47c79ef0229b558))
* aks module release ([51ff70d](https://github.com/nullplatform/tofu-modules/commit/51ff70d0c557dcd6a9f3001d4186564a6ea3d545))
* edit acr georeplication ([1448c56](https://github.com/nullplatform/tofu-modules/commit/1448c567d3fa4a4472fdba7eb5e9226fe280a72c))
* edit count of nodes ([bd46b4c](https://github.com/nullplatform/tofu-modules/commit/bd46b4ce4b069e994d67dbe9b00fcd984a51d846))
* edit node agents_pool_max_surge ([bca13bd](https://github.com/nullplatform/tofu-modules/commit/bca13bdc5fd9d76375dbb915c907b0ea61cee54a))
* edit node agents_pool_max_surge ([3a5bec1](https://github.com/nullplatform/tofu-modules/commit/3a5bec153844bfc1f20e462a589c03f255316eab))
* edit provider aks ([c6817f2](https://github.com/nullplatform/tofu-modules/commit/c6817f21bbc0c67273468c9bad2b0ef177142b8c))
* edit var ([b4e869f](https://github.com/nullplatform/tofu-modules/commit/b4e869f9f87b92e835a4316446c471c8262f5669))
* edit var ([57da603](https://github.com/nullplatform/tofu-modules/commit/57da603063c845fdac5db2cf4f06adc75381b9c1))
* edit variables ([44c9674](https://github.com/nullplatform/tofu-modules/commit/44c967493a9c98dcd2c03bb8d6a9b74d5d6d9460))
* edit variables ([60f47ed](https://github.com/nullplatform/tofu-modules/commit/60f47edcfdb5e45738e8928ce87ff2e6bbfc2861))
* edit variables ([cc370e5](https://github.com/nullplatform/tofu-modules/commit/cc370e5a8d18cfbe0a77c4ea804449a684c747dc))
* edit variables ([3002fcc](https://github.com/nullplatform/tofu-modules/commit/3002fccdfdb33a90657d74b469d7664c423a15b5))
* edit variables ([99cf67a](https://github.com/nullplatform/tofu-modules/commit/99cf67a6236e279537eabfbfda884c7146a9187e))
* false redundancy ([199d908](https://github.com/nullplatform/tofu-modules/commit/199d908e8bc7bdaf40ecceb3e28f539a124c892a))
* false redundancy ([8c5b585](https://github.com/nullplatform/tofu-modules/commit/8c5b5855fba5826d3052523fa1534907dbf09fbe))
* false redundancy ([7040143](https://github.com/nullplatform/tofu-modules/commit/7040143f3b0519ec4b70b325d403f75e10821f82))
* oid enabled ([0f48c61](https://github.com/nullplatform/tofu-modules/commit/0f48c61374a18d62c99b5c5c1ed332d2da490fd2))

## [1.2.0](https://github.com/nullplatform/tofu-modules/compare/v1.1.9...v1.2.0) (2025-10-22)


### Features

* add action of release ([cbee19a](https://github.com/nullplatform/tofu-modules/commit/cbee19a5409a914f6468313f650b0b797f29d82e))
* add action of release ([8f695ed](https://github.com/nullplatform/tofu-modules/commit/8f695edf0805a35fbc430c23db60fbadce2da3ec))
* add action of release ([9421b67](https://github.com/nullplatform/tofu-modules/commit/9421b678a8b627b414de068d8ab6a466e4b13a12))
