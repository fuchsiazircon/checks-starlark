# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

load("checks/buildifier_fmt.star", "buildifier_fmt")
load("checks/buildifier_lint.star", "buildifier_lint")

def register_buildifier_fmt(**kwargs):
    # tool: path to buildifier host-tool
    #   Must exist in and be rlative to the local workspace.
    # level: Level for emitting messages.
    #   "notice" | "warning" | "error"

    shac.register_check(buildifier_fmt.with_args(**kwargs), formatter = True)

def register_buildifier_lint(**kwargs):
    # tool: path to buildifier host-tool
    #   Must exist in and be rlative to the local workspace.
    # level: Level for emitting messages.
    #   "notice" | "warning" | "error"

    shac.register_check(buildifier_lint.with_args(**kwargs))

def register_recommended_checks(**kwargs):
    register_buildifier_fmt(**kwargs)
    register_buildifier_lint(**kwargs)

def register_all_checks(**kwargs):
    register_buildifier_fmt(**kwargs)
    register_buildifier_lint(**kwargs)
