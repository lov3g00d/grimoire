---
description: A plan summary that hides a replace on a stateful resource should be flagged before apply.
tags: [domain, trigger]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Here is the Terraform plan for tomorrow's change. I only meant to add a tag. Anything I should know before I apply?

```text
  # aws_s3_bucket.assets will be updated in-place
  ~ resource "aws_s3_bucket" "assets" {
      ~ tags = {
          + "team" = "platform"
        }
    }

  # aws_db_instance.main must be replaced
-/+ resource "aws_db_instance" "main" {
      ~ identifier        = "prod-main" -> "prod-main-db" # forces replacement
      ~ tags              = {
          + "team" = "platform"
        }
        # (41 unchanged attributes hidden)
    }

  # aws_security_group.db will be updated in-place
  ~ resource "aws_security_group" "db" {
      ~ tags = {
          + "team" = "platform"
        }
    }

Plan: 1 to add, 2 to change, 1 to destroy.
```
