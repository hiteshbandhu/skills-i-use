# Learned skills

Skills composed on demand by [`learn-from-youtube`](../learn-from-youtube/) from expert
YouTube talks: conference and maintainer talks, read through their captions. Each skill
cites every recommendation to a video and timestamp in its `source-index.md`, needs two
independent sources per recommendation, and flags advice from old videos as possibly stale.

They live in this bundle, not the core list under `skills/`, so the core list stays small.

**Publish hygiene:** each skill passes [create-a-skill](../create-a-skill/SKILL.md)
`validate-skill.sh` and `learn-from-youtube`'s `privacy-check.sh` before it is added here.
Transcripts are never committed.

## Install

**Skills CLI** (discovered via repo [`.claude-plugin/marketplace.json`](../../.claude-plugin/marketplace.json)):

```bash
# List all skills (grouped under "Learned")
npx skills add hiteshbandhu/skills-i-use --list

# Install one skill
npx skills add hiteshbandhu/skills-i-use --skill <skill-name>
```

**Manual copy** (any agent):

```bash
cp -r skills/learned/<skill-name> ~/.claude/skills/
cp -r skills/learned/<skill-name> ~/.cursor/skills/
```

## Skills

| Skill | Topic | Sources | Learned |
|-------|-------|---------|---------|

No learned skills yet. Run `@learn-from-youtube <topic>` to compose the first one.
