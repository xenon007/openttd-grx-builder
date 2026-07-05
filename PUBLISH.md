# Publish Checklist

## Before publishing

- Update `SRC_REPO` in `.env` or pass it explicitly when needed.
- Check `.version-build` and confirm the current version tag looks correct.
- Review `README.md`, `README.en.md`, `BLOG.md`, and `BLOG.en.md`.
- Make sure `dist/` is empty or contains only expected local artifacts.
- Confirm the Docker Hub target is `einherji/openttd-grx-builder`.

## Release workflow

1. Commit any manual changes:

```bash
./task commit "Commit message"
```

2. Preview the release notes:

```bash
make release-dry-run RELEASE_DESC="Draft release notes"
```

3. Create the release from a short description:

```bash
./task release "Release description in markdown"
```

4. Or create the release from a markdown file:

```bash
./task release-file RELEASE.md
```

## After publishing

- Check the GitHub release page.
- Confirm Docker Hub has `latest` and the versioned tag.
- Verify `.version-build` was bumped and committed.
- Update blog posts or release notes if the wording needs a final pass.
