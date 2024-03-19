# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""Shac checks for linting starlark files."""

load(
    "./common.star",
    "apply_fixes_to_files",
    "compare_files_for_test",
    "get_affected_files",
    "get_files_with_warnings",
)

def _lint(
        ctx,
        tool = "tools/buildifier",
        extra_args = [],
        emit_level = "error",
        emit_message = "File is not linted",

        # For testing
        file_filter = lambda x: True):
    """Lints Starlark/Bazel files using buildifier."""

    # Get list of affected starlark files in the workspace.
    files = get_affected_files(ctx, file_filter = file_filter)
    if not files:
        return

    # Run buildifier in "--lint=warn" mode to identify the files that need to be linted.
    command = [tool] + extra_args + ["--format=json", "--mode=check", "--lint=warn"]
    files_to_lint = get_files_with_warnings(ctx, command, files)
    if not files_to_lint:
        return

    # Run buildifier in "--lint=fix" mode on the files identified in the previous step.
    command = [tool] + extra_args + ["--lint=fix"]
    tempfiles = apply_fixes_to_files(
        ctx,
        command,
        files_to_lint,
        emit_level = emit_level,
        emit_message = emit_message,
    )

    # For testing
    return tempfiles

buildifier_lint = shac.check(_lint)

# ==================

def _lint_test(ctx):
    """Run tests on buildifier linter shac check."""
    tempfiles = _lint(
        ctx,
        file_filter = lambda x: "testdata/lint/test_" in x,
        emit_level = "notice",
    )
    for f, t in tempfiles.items():
        test_name = f.split("/")[-1]
        want_file = f.replace("/test_", "/want_")
        compare_files_for_test(ctx, test_name, want_file, t)

buildifier_lint_test = shac.check(_lint_test)
