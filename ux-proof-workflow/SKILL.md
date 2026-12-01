---
name: ux-proof-workflow
description: >-
  Pointer to rule verify-before-claiming for user-facing plans, /swarm
  handoff, and completion reports. Use when the user names ux-proof-workflow
  or asks for the live-proof workflow.
disable-model-invocation: true
---

# UX Proof Workflow

用户可见行为的计划、`/swarm` 分派和完成报告，按规则 `verify-before-claiming` 做。

四步都在那条规则里：先走真实调用链，每条承诺要有责任人和 `file:line`，禁止假垫片，完成前给出 Requirement Proof Table。

本 skill 不另写步骤。
