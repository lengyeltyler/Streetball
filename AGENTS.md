# Streetball release workflow

Start from the latest verified main and inspect local changes, remote refs and existing tags. Preserve all work and the ten-player roster. Keep the default neighborhood field at 70 × 35 yards. Keep development copies, measurements and recovery archives outside the public checkout.

1. Create a development branch such as `development/8.4` before editing.
2. Implement the update. Keep the playable Godot project under Game and keep the launcher working from a fresh checkout.
3. Run Tests/run.sh with Godot 4.8, test both teams and the changed features in rendered gameplay, and inspect consecutive frames. Compare simulations on matched seeds. Retain failures locally.
4. Obtain independent review from Claude Desktop. Give it the scoped change, evidence and known limitations. Never include private transcripts in Git.
5. Resolve significant findings. Add regression cases and rerun affected tests. Request a fresh review before release.
6. Update Start-Here.md, README, CHANGELOG, known issues, roadmap and release notes. Check asset provenance, all tracked paths, metadata, staged diff and outgoing history for private data and rights. Never include external reference footage, secrets, logs, caches, backups or unrelated files.
7. Commit meaningful changes with a public-safe identity. Verify a clean tree and the commit to be published.
8. Push the development branch to the dedicated Streetball origin. Verify the remote hash.
9. Merge the tested branch into main with a merge commit. Stop on divergence. Never force-push or rewrite a release.
10. Create the next annotated semantic version tag on the verified merge and push main and the tag.
11. Publish release notes for that exact tag, including known issues and measurement limits.
12. Verify the remote default branch, development branch, tag target, release and playable files. Record gaps honestly.

No license changes, roster additions, purchases or website deployment without separate owner approval. Respect both usage budgets. An unavailable review or blocked push is a status to report, never a reason to fabricate verification.
