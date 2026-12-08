load("@rules_python//python:defs.bzl", "py_test")
load("@rules_shell//shell:sh_test.bzl", "sh_test")

py_test(
    name = "env_py_test",
    srcs = ["env_py_test.py"],
)

sh_test(
    name = "env_sh_test",
    srcs = ["env_sh_test.sh"],
    data = ["@bazel_tools//tools/bash/runfiles"],
)
