load(
    "//build/kernel/kleaf:kernel.bzl",
    "ddk_module",
    "ddk_submodule",
)
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_attributes", "pkg_files", "strip_prefix")
load(":synx_modules.bzl", "synx_modules")

def _get_config_choices(map, options):
    choices = []
    for option in map:
        choices.extend(map[option].get(option in options, []))
    return choices

def _get_kernel_build_options(modules, config_options):
    all_options = {option: True for option in config_options}
    all_options = all_options | {module.config_option: True for module in modules if module.config_option}
    return all_options

def _get_kernel_build_module_srcs(module, options, formatter):
    srcs = module.srcs + _get_config_choices(module.config_srcs, options)
    module_path = "{}/".format(module.path) if module.path else ""
    return native.glob(["{}{}".format(module_path, formatter(src)) for src in srcs])

def _get_kernel_build_module_deps(module, options, formatter):
    deps = module.deps + _get_config_choices(module.config_deps, options)
    return [formatter(dep) for dep in deps]

def define_kalama_le_modules(target, variant, modules, config_options = []):
    kernel_build = "{}_{}".format(target, variant)

    kernel_build_label = "//soc-repo:{}_base_kernel".format(kernel_build)

    modules = [synx_modules.get(module_name) for module_name in modules]
    options = _get_kernel_build_options(modules, config_options)
    formatter = lambda s: s.replace("%b", kernel_build).replace("%t", target)

    headers = ["//soc-repo:all_headers"] + synx_modules.hdrs
    all_module_rules = []

    for module in modules:
        rule_name = "{}_{}".format(kernel_build, module.name)
        module_srcs = _get_kernel_build_module_srcs(module, options, formatter)

        if not module_srcs:
            continue

        ddk_submodule(
            name = rule_name,
            srcs = module_srcs,
            out = "{}.ko".format(module.name),
            deps = headers + _get_kernel_build_module_deps(module, options, formatter),
            local_defines = options.keys(),
        )

        all_module_rules.append(rule_name)

    ddk_module(
        name = "{}_modules".format(kernel_build),
        kernel_build = kernel_build_label,
        deps = all_module_rules,
    )

    pkg_files(
        name = "{}_modules_dist_files".format(kernel_build),
        srcs = [":{}_modules".format(kernel_build)],
        attributes = pkg_attributes(mode = "0644"),
        strip_prefix = strip_prefix.files_only(),
    )

    pkg_install(
        name = "{}_modules_dist".format(kernel_build),
        srcs = [":{}_modules_dist_files".format(kernel_build)],
    )
