# Subagent-Driven vs. Executing Plans

- Fresh subagent per task (no context pollution) instead of one context doing
  every task.
- Review after each task (spec compliance + code quality) instead of stage
  reviews.
- Costs a fresh context per task and per review; native costs one context
  plus stage and final reviewers.
- Both run in this session, share the same plan workspace and ledger, and
  never pause between tasks.
