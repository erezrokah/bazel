load("@rules_python//python:defs.bzl", "py_test")
load("@rules_shell//shell:sh_test.bzl", "sh_test")

py_test(
    name = "env_py_test",
    srcs = ["env_py_test.py"],
    data = [":env_sh_test", ":probe_sh_test"],
)

sh_test(
    name = "probe_sh_test",
    srcs = ["probe_sh.sh"],
)

sh_test(
    name = "env_sh_test",
    srcs = ["env_sh_test.sh"],
    data = ["@bazel_tools//tools/bash/runfiles"],
)
