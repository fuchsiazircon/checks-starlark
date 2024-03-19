# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""Rule for running size checker on product and package."""

load("./_run.star", "run_buildifier")

def _format(ctx):
    """Checks Starlark/Bazel file formatting using buildifier."""
    run_buildifier(ctx)

buildifier_fmt = shac.check(_format, formatter = True)

# ==================

def _format_test(ctx):
    run_buildifier(ctx, emit_level="notice", file_filter=lambda x : "buildifier_fmt/test" in x )

buildifier_fmt_test = shac.check(_format_test, formatter = True)
