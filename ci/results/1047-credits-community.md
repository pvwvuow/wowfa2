## task 1047-credits-community (script)

**RED**


### Report credits

- archive: 93 reports
- inbox (last 12 h): 1 reports
- data rows changed since 2026-11-25: 8981 (2 big rewrite commits left out)
- FAIL: crash: '<=' not supported between instances of 'str' and 'tuple'
```
Traceback (most recent call last):
  File "/home/runner/work/wowfa2/wowfa2/tools/wfa/tasks.py", line 500, in run
    paths = HANDLERS[t["kind"]](t, rep)
  File "/home/runner/work/wowfa2/wowfa2/tools/wfa/tasks.py", line 461, in task_script
    return mod.run(t["args"].get("args", {}), rep) or []
           ~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/home/runner/work/wowfa2/wowfa2/tools/wfa/jobs/credits_build.py", line 7, in run
    return credits.build(rep)
           ~~~~~~~~~~~~~^^^^^
  File "/home/runner/work/wowfa2/wowfa2/tools/wfa/credits.py", line 256, in build
    rows, events = compute(reports, changes(rep, ref))
                   ~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/home/runner/work/wowfa2/wowfa2/tools/wfa/credits.py", line 203, in compute
    hit = next((r for r in rs if r["at"] <= t), None)
  File "/home/runner/work/wowfa2/wowfa2/tools/wfa/credits.py", line 203, in <genexpr>
    hit = next((r for r in rs if r["at"] <= t), None)
                                 ^^^^^^^^^^^^
TypeError: '<=' not supported between instances of 'str' and 'tuple'

```
