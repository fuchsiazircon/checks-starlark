# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

load("checks/buildifier/format.star", "buildifier_format_test")
load("checks/buildifier/lint.star", "buildifier_lint_test")

shac.register_check(buildifier_format_test)
shac.register_check(buildifier_lint_test)
