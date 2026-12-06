# Copyright 2026 The Bazel Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Splits one long integration test into several test targets."""

def split_test(name, rule, parts, env = {}, **kwargs):
    """Defines `parts` test targets that each run a disjoint subset of one test's cases.

    Unlike `shard_count`, the parts are separate targets: Bazel CI assigns whole targets to
    CI shards, so all shards of one target run on the same CI machine, while separate targets
    can be spread over several machines.

    Each part runs with BAZEL_TEST_SPLIT_INDEX and BAZEL_TEST_SPLIT_COUNT set. The test
    frameworks (test_base.py for Python and unittest.bash for shell tests) use them to pick
    their subset of test cases, in the same way as Bazel test sharding. Bazel itself sets
    TEST_TOTAL_SHARDS for every test action, so it can't be set through `env`.

    A test_suite named `name` keeps `bazel test //pkg:name` running all parts.

    Args:
      name: Name of the test_suite; the parts are named `<name>_part<i>`.
      rule: The test rule, e.g. py_test or sh_test.
      parts: Number of test targets to create.
      env: Additional environment variables for each part.
      **kwargs: Passed to every part. A py_test needs `main`, because the part names don't
        match the source file name.
    """
    if "shard_count" in kwargs:
        fail("split_test() doesn't support shard_count")
    part_names = []
    for i in range(parts):
        part_name = "%s_part%d" % (name, i)
        part_names.append(part_name)
        rule(
            name = part_name,
            env = env | {
                "BAZEL_TEST_SPLIT_COUNT": str(parts),
                "BAZEL_TEST_SPLIT_INDEX": str(i),
            },
            **kwargs
        )

    # Not passing tags: a test_suite's tags filter its tests instead of tagging the suite.
    native.test_suite(
        name = name,
        tests = [":" + n for n in part_names],
        visibility = kwargs.get("visibility"),
    )
