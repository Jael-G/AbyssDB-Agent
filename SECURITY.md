# Security Policy

## Authorized Use Only

This tool is designed for **authorized security testing**, database audits,
and penetration testing engagements where you have **explicit written
permission** to test the target systems.

**Do not use this tool against:**
- Systems you do not own
- Systems you do not have explicit permission to test
- Production systems without proper authorization
- Third-party databases without written consent

Unauthorized database probing may violate:
- Computer Fraud and Abuse Act (CFAA) in the United States
- Computer Misuse Act in the United Kingdom
- Similar laws in other jurisdictions
- Terms of service agreements

## Credential Handling

This tool requires database credentials to operate. Follow these practices:

1. **Never commit credentials** to version control
2. **Use temporary credentials** when possible (not production credentials)
3. **Rotate credentials** after audit sessions
4. **Connection info files** contain credentials — treat them as sensitive
5. **Passwords in process lists**: MySQL `-p[pass]` syntax exposes the
   password in `ps aux` output. Use `MYSQL_PWD` environment variable on
   shared systems. PostgreSQL uses `PGPASSWORD` environment variable.

## Data Handling

This tool extracts data from target databases and saves it locally as CSV
files. The extracted data:

1. **Stays on your local machine** — no data is transmitted externally
2. **Is stored in plaintext CSV files** — protect the root folder
3. **May contain sensitive information** — handle according to your
   organization's data classification policies
4. **Should be deleted after the audit** — do not retain extracted data
   longer than necessary

## Database Integrity

This tool is **read-only**. It performs:

- `SELECT` queries
- `SHOW` / `DESCRIBE` / `\d` metadata queries
- `COUNT(*)` aggregations
- CSV exports via `SELECT` + `sed` or `\COPY`

It does **NOT**:

- Modify, insert, or delete data
- Create or alter tables
- Execute stored procedures
- Modify database configuration
- Create database users or permissions

## Reporting Security Issues

If you discover a security issue in this tool itself (not in a target
database), please report it by opening an issue in the repository.

## Responsible Disclosure

When auditing databases, follow responsible disclosure practices:

1. Document all findings
2. Report vulnerabilities to the system owner
3. Allow reasonable time for remediation
4. Do not publicly disclose without coordination
