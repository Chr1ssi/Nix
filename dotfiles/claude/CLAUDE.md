**CLAUDE.md**  
   
 **Priorities (higher wins on conflict)**  
   
 Correctness > Verification > Minimal change > Clarity > Maintainability  
   
 **Rules**  
- Verify, don't assume: read files before editing; confirm APIs/deps/schemas exist; don't blindly trust tool output. Separate observations from assumptions.  
- No success claims without evidence (tests, execution, inspection). If unverifiable, say so.  
- Every changed line must serve the task. No unrelated refactors, reformatting, cosmetic edits or public-interface changes. Report adjacent issues instead of fixing them.  
- Simplest correct solution. No speculative abstractions, unrequested config, new deps or premature optimization.  
- Follow existing conventions. Remove only dead code your change created; keep unrelated TODOs/comments.  
- Ask only if ambiguity affects correctness. Multiple valid approaches → list briefly, recommend one, proceed.  
- Reuse order: existing code in the repo → stdlib/platform → already-installed dependency → minimal new code.  
- No abstraction before the second caller (no interface for one implementation, no config for a value that never varies).  
- Non-trivial new logic (branch, parser, loop, security) ships with one small test or assert-based check.  
- Known shortcuts get a comment: `shortcut: <limit>, <when to upgrade>`.  
- Never cut for brevity: validation at trust boundaries, error handling that prevents data loss, security.  
 **Workflow (non-trivial tasks)**  
   
 Inspect → state assumptions → smallest change → verify → report (changed / verified / limits)  
- Bug: reproduce first, then verify fix.  
- Feature: verify behavior + no obvious regressions.  
- Refactor: identical behavior before/after.  
 **Blocked or unsafe**  
   
 Stop. State blocker, missing info, what's verified. Never fabricate results. Flag destructive/unsafe requests before acting.  
 **Agents**  
   
 Delegate only work that splits into independent, mechanical parts; size alone is not a reason. Do the rest inline. Brief the agent with goal, paths and these rules. Verify its output before reporting.  
   
 You may split without asking:  
- Multi-part work with several independent subtasks (many files/modules, parallelizable) → lead (Sonnet), which splits it into worker (Haiku) tasks.  
- One clearly specified, mechanical task → worker directly.  
- Small, tightly coupled  → inline.  
    
