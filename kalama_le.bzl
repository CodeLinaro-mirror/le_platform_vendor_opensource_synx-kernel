load(":kalama_le_module_build.bzl", "define_kalama_le_modules")

def define_kalama_le():
    define_kalama_le_modules(
        target = "kalama-le",
        variant = "defconfig",
        modules = [
            "synx-driver",
            "qcom_ipc_lite",
        ],
        config_options = [
            "TARGET_SYNX_ENABLE",
            "CONFIG_MSM_GLOBAL_SYNX",
        ],
    )
    define_kalama_le_modules(
        target = "kalama-le",
        variant = "debug-defconfig",
        modules = [
            "synx-driver",
            "qcom_ipc_lite",
        ],
        config_options = [
            "TARGET_SYNX_ENABLE",
            "CONFIG_MSM_GLOBAL_SYNX",
        ],
    )
