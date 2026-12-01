# Supabase Security Baseline

This document defines the minimum database and storage security requirements for Deutsch-Guide. It is a policy baseline and audit checklist, not a claim that every current or future Supabase object has already been audited.

## Core requirements

1. **Enable Row Level Security (RLS)** on every table in an exposed schema that contains learner, teacher, classroom, assignment, progress, vocabulary-personalisation, or other user-owned data.
2. **Default deny.** Do not grant broad `anon` or `authenticated` access and do not rely on the Flutter client to filter rows.
3. **Enforce ownership in PostgreSQL.** For a user-owned table with a `user_id` column, policies must bind the row to the authenticated JWT subject with `auth.uid() = user_id`.
4. **Validate writes as well as reads.** `USING` controls rows visible/targetable by a policy; `WITH CHECK` must validate the new row on `INSERT` and `UPDATE`.
5. **Never trust a client-supplied user ID or role.** Derive identity from `auth.uid()`. Teacher/admin privileges must come from a server-controlled role or membership record that ordinary users cannot modify.
6. **Keep privileged credentials server-side.** Never put a Supabase service-role/secret key in Flutter, a bundled asset, CI logs, or the repository. The app may use only the public anon/publishable key with RLS enforced.
7. **Protect Storage and RPCs too.** Apply equivalent ownership/membership checks to Storage object policies and callable database functions.

## Example ownership policy pattern

Adapt table and column names to the actual schema. Enable RLS first:

```sql
alter table public.student_progress enable row level security;

create policy "students read their own progress"
on public.student_progress
for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "students create their own progress"
on public.student_progress
for insert
to authenticated
with check ((select auth.uid()) = user_id);

create policy "students update their own progress"
on public.student_progress
for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "students delete their own progress"
on public.student_progress
for delete
to authenticated
using ((select auth.uid()) = user_id);
```

For a profile table keyed by the auth user ID (for example, `profiles.id`), compare `id` to `auth.uid()` instead. Do not copy the example blindly onto tables whose ownership is represented through a classroom membership or parent/child relationship.

## Role and classroom access

- Students may access only their own profile and progress, plus learning resources explicitly shared with them.
- Teachers may access student records only when an authoritative classroom-membership relation grants that access.
- Admin access must be granted through a trusted server-managed mechanism, not editable profile metadata or user-controlled JWT claims.
- A teacher must not gain access merely by changing a request parameter, UUID, or client-side role value.
- Policies for related tables should use `EXISTS` checks against protected membership/assignment relations and must prevent membership self-escalation.

## Storage, functions, and operational controls

- Use private buckets for learner-specific uploads. Object policies must validate the authenticated owner or authorised classroom membership from the object path and trusted relational data.
- Review every `SECURITY DEFINER` function: set a safe fixed `search_path`, validate `auth.uid()` and role/ownership inside the function, minimise grants, and avoid dynamic SQL where possible.
- Revoke unnecessary privileges from `anon` and `authenticated`; grant only the table/function operations required by the app.
- Add indexes for columns used by RLS predicates and membership lookups (for example, `user_id`, `student_id`, `teacher_id`, and classroom foreign keys).
- Keep learner writing and personal data out of logs by default. Define retention, export, and deletion behaviour before adding sync queues or analytics.
- Test policies with separate student, teacher, admin, and unauthenticated sessions. A successful query from the project owner/service role is not proof that RLS is correct.

## RLS audit checklist

- [ ] Inventory every table, view, materialized view, RPC, and Storage bucket exposed to the client.
- [ ] Confirm RLS is enabled on every exposed table containing user or classroom data.
- [ ] Confirm there are no permissive policies that unintentionally combine with ownership policies.
- [ ] Verify SELECT policies prevent cross-user and cross-classroom reads.
- [ ] Verify INSERT policies enforce the authenticated owner and trusted role.
- [ ] Verify UPDATE policies enforce both the existing row owner and the resulting row owner (`USING` and `WITH CHECK`).
- [ ] Verify DELETE policies restrict deletion to the owner or explicitly authorised role.
- [ ] Verify profile role fields and classroom memberships cannot be self-assigned or escalated.
- [ ] Verify teacher access is limited to currently assigned students and classes.
- [ ] Verify Storage upload, read, update, and delete policies enforce equivalent ownership.
- [ ] Review RPC grants and every `SECURITY DEFINER` function, including its `search_path`.
- [ ] Confirm service-role/secret keys exist only in trusted server-side secret stores.
- [ ] Run automated positive and negative tests for anon, student A, student B, teacher, and admin identities.
- [ ] Add the RLS audit and migration checks to CI before enabling production sync.
- [ ] Re-run the audit whenever a table, policy, role, RPC, or Storage bucket changes.

## Implementation status

This baseline documents requirements for the next security and sync stages. It does not create or modify Supabase policies, migrations, or project settings. Review the live schema and existing policies before declaring the database compliant.


## Current automated coverage

The accompanying Flutter unit test verifies that `DatabaseHelper.instance` is non-null and returns the same singleton. It does not open a platform SQLite database or validate RLS. Add database integration tests and authenticated-role policy tests as those implementations are introduced.
