# Copyright 2023 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""Shac checks for linting starlark files."""

load("./common.star",
"get_affected_files",
"get_files_with_warnings",
"apply_fixes_to_files")

def _lint(ctx,
          tool = "tools/buildifier",
          file_filter = lambda x: True,
          extra_args = [],
	  emit_level = "error",
	  emit_message = "File is not linted"):
    """Lints Starlark/Bazel files using buildifier."""

    files = get_affected_files(ctx)
    print(files)
    if not files:
        return

    command = [tool] + extra_args + ["--format=json", "--mode=check", "--lint=warn"]
    files_to_lint = get_files_with_warnings(ctx, command, files)
    print(files_to_lint)
    if not files_to_lint:
        return

    command = [tool] + extra_args + ["--lint=fix"]
    apply_fixes_to_files(ctx, command, files_to_lint, emit_level=emit_level, emit_message=emit_message)

    files = get_affected_files(ctx, file_filter=file_filter)

buildifier_lint = shac.check(_lint)

# ==================

def _lint_test(ctx):
    """Run tests on buildifier linter shac check."""
    _lint(ctx, file_filter = lambda x : "testdata/lint/test_" in x, emit_level="warning")

buildifier_lint_test = shac.check(_lint_test)
