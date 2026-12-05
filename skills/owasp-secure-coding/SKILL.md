---
name: mukiflow-owasp-secure-coding
description: Write and review code against the OWASP Top 10 - injection, broken access control, crypto, SSRF, XSS and more - in any stack.
---

1. Access control: deny by default; check ownership/tenant on every object access (no IDOR); server-side only.
2. Injection: parameterized queries/ORM, no string-built SQL, shell or LDAP; encode output for its context (HTML, JS, URL) to stop XSS.
3. Crypto and data: TLS everywhere, modern algorithms from the platform library, never home-made crypto; hash passwords with bcrypt/argon2/PBKDF2.
4. SSRF and uploads: allowlist outbound hosts; validate file type and size; store uploads outside the web root.
5. Config: secure headers, CSRF protection for cookie sessions, no stack traces or secrets in errors; log security events without personal data.
