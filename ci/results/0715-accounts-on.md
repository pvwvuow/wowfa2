## task 0715-accounts-on (script)

**RED**


### probe: the accounts database

- ok: auth settings: HTTP 200
- ok: confirm email off: mailer_autoconfirm=True
- ok: email sign-up on: email=True disable_signup=False
- ok: sql: wowfa_username_taken: HTTP 200 False
- ok: sql: wowfa_board: HTTP 200 (0 rows)
- ok: anon can not read reports: HTTP 401 {'code': '42501', 'details': None, 'hint': 'Grant the required privileges to the current role with: GRANT SELECT ON public.reports TO anon;', 'message': 'permission denied for table reports'}
- ok: sign up gives a session: HTTP 200 
- ok: profile made by the trigger: HTTP 200 [{'username': 'ciprobe_4ejojni2', 'display_name': 'CI probe', 'show_on_board': True}]
- ok: username can not be changed: HTTP 403
- ok: display name can be changed: HTTP 200
- ok: report row saved: HTTP 201 None
- ok: report for another user refused: HTTP 403
- ok: own reports readable: HTTP 200 [{'id': 'mhb69g97na', 'created_at': '2026-11-30T06:27:20.61307+00:00'}]
- ok: report on the board: HTTP 200
- ok: username taken: HTTP 200 True
- ok: account deleted again: HTTP 204 None
- ok: profile gone: HTTP 200 False

### edit assets/js/wf-account.js

- ok: wow/assets/js/wf-account.js: HTTP 200 4c51a2fbf26aa9cb968d912eafcb80d4292648b0

### edit assets/js/wf-account.js

- ok: wow/assets/js/wf-account.js: HTTP 200 9ac645d67964ad0d977a7b8b2d73e92955477e43

### copy to wowfarsiir

- FAIL: assets/js/wf-account.js: HTTP 403  (wow 9ac645d67964ad0d977a7b8b2d73e92955477e43)
- FAIL: assets/js/leaderboard.js: HTTP 403  (wow 5bf268a9e61e24f60b3bb949199b767d3c46cda4)
- FAIL: assets/js/account.js: HTTP 403  (wow 398afd15ea9b7ef92a596637f27f4279b3625af7)
- FAIL: assets/js/report.js: HTTP 403  (wow d046d9f5244fcdd08c7011df57d02c64d8d55190)
- FAIL: assets/js/nav-menu.js: HTTP 403  (wow b83e195020bdc44f833e0b48aae1bad2124aa2db)
- FAIL: assets/css/account.css: HTTP 403  (wow 9c14ef1cb9491767362406fe7abefe744e2a2d73)
- FAIL: account.html: HTTP 403  (wow 8501084baa2975ecd4afcf826be372430a412334)
- FAIL: report.html: HTTP 403  (wow fdbbcac3e26ef47d90544d050f6d106aa896fb7d)
