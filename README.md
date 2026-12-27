# voltcore-demos

Workspace for LaunchLocal and related automation projects.

| Path | What goes there | In git? |
|---|---|---|
| `services/<name>/` | Our own code, one folder per service | Yes |
| `prompts/` | Reusable prompts by business area | Yes |
| `docs/` | Specs and build prompts | Yes |
| `memory/changelog.md` | Dated decisions | Yes |
| `scripts/` | Workspace setup only | Yes |
| `repos/` | Downloaded third-party tools | No |
| `projects/` | Generated output, such as lead lists | No |

## Setup

```bash
cp .env.example .env                    # then fill in your keys
./scripts/install_ai_stack.sh --list    # see available tools
./scripts/install_ai_stack.sh camoufox  # install only what you need
```

First project: [lead generation](services/lead_generation/README.md).
