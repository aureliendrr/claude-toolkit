# claude-toolkit

Ma configuration perso pour [Claude Code](https://docs.anthropic.com/en/docs/claude-code), versionnee dans un repo Git.

## Pourquoi ?

Claude Code stocke sa config dans `~/.claude/` : instructions globales, settings, hooks, skills, commands... Probleme : c'est local, pas versionne, et si on change de machine on repart de zero.

Ce repo centralise tout ca. Un `git clone` + `./install.sh` et c'est configure — meme config partout, toujours a jour.

## Ce qu'il contient

### Instructions globales (`instructions/`)

Les fichiers `CLAUDE.md` et includes qui s'appliquent a **tous les projets**. C'est la qu'on met les regles transversales : conventions, outils a utiliser, comportements par defaut.

- **CLAUDE.md** — point d'entree, inclut les autres fichiers via `@`
- **RTK.md** — instructions pour [RTK](https://github.com/rtk-ai/rtk) (Rust Token Killer), un proxy CLI qui reduit de 60-90% la consommation de tokens sur les commandes shell

### Hooks (`hooks/`)

Scripts executes automatiquement par Claude Code a certains moments (avant un outil, apres une commande, etc.).

| Hook | Role |
|---|---|
| `rtk-rewrite.sh` | Reecrit les commandes Bash via RTK pour economiser des tokens |
| `block-dangerous-rm.sh` | Bloque les `rm -rf /`, `rm -rf ~`, `rm -rf *` et autres suppressions dangereuses |
| `block-git-danger.sh` | Bloque le force push et les commits/push/merge/rebase/reset sur main/master |
| `block-env-bash.sh` | Bloque l'acces aux fichiers `.env` contenant des secrets |

### Commands (`commands/`)

Slash commands reutilisables, invocables avec `/nom-de-la-commande` dans Claude Code.

| Commande | Description |
|---|---|
| `/confidence` | Boucle de validation iterative — evalue les changements avec un score 0-100, corrige, et boucle jusqu'au seuil |
| `/build` | Execute un plan d'implementation |
| `/plan_w_team` | Cree un plan detaille avec orchestration d'equipe (agent teams ou subagents) |
| `/build_w_team` | Execute un plan en deployant des agent teams (sessions Claude Code paralleles) |

### Skills (`skills/`)

Skills custom en `.md` — des prompts specialises. Pour l'instant vide, a remplir au fur et a mesure.

### Settings (`settings.json`)

La config Claude Code elle-meme :

- **Mode auto** — pas de prompts de permission a chaque outil
- **Thinking active** — reflexion etendue par defaut
- **Hooks de securite** — block dangerous rm, git danger, env access
- **Hook RTK** — rewrite automatique des commandes Bash
- **Plugins** — commit-commands, code-review, pr-review-toolkit, frontend-design, code-simplifier, seo-analysis-monitoring

## Structure

```
claude-toolkit/
├── instructions/
│   ├── CLAUDE.md              # Instructions globales (inclut RTK.md)
│   └── RTK.md                 # Config RTK (token savings)
├── hooks/
│   ├── rtk-rewrite.sh         # Hook de reecriture RTK
│   ├── block-dangerous-rm.sh  # Bloque rm dangereux
│   ├── block-git-danger.sh    # Bloque force push + ops sur main
│   └── block-env-bash.sh      # Bloque acces .env
├── commands/
│   ├── confidence.md          # /confidence — boucle de validation
│   ├── build.md               # /build — execute un plan
│   ├── plan_w_team.md         # /plan_w_team — cree un plan avec equipe
│   └── build_w_team.md        # /build_w_team — execute avec agent teams
├── skills/                     # Skills custom (.md)
├── settings.json               # Settings Claude Code
├── install.sh                  # Script d'installation (symlinks)
└── README.md
```

## Installation

### Prerequis

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installe
- [rtk](https://github.com/rtk-ai/rtk#installation) installe (`cargo install rtk`)
- `jq` installe (`brew install jq`)

### Setup

```bash
git clone git@github.com:aureliendrr/claude-toolkit.git ~/code/perso/claude-toolkit
cd ~/code/perso/claude-toolkit
./install.sh
```

Le script cree des symlinks de `~/.claude/` vers ce repo :

| Source | Symlink |
|---|---|
| `instructions/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `instructions/RTK.md` | `~/.claude/RTK.md` |
| `hooks/*.sh` | `~/.claude/hooks/*.sh` |
| `commands/*.md` | `~/.claude/commands/*.md` |
| `skills/*.md` | `~/.claude/skills/*.md` |
| `settings.json` | `~/.claude/settings.json` |

Les fichiers existants sont sauvegardes en `.bak` avant d'etre remplaces.

Relance Claude Code apres l'install.

## Usage au quotidien

### Modifier la config

Edite les fichiers **dans ce repo**, pas dans `~/.claude/` (ce sont des symlinks). Puis :

```bash
git add -A && git commit -m "update config" && git push
```

Sur une autre machine : `git pull` et c'est a jour.

### Ajouter une commande

Cree un `.md` dans `commands/` puis relance `./install.sh` pour creer le symlink.

### Ajouter une skill

Cree un `.md` dans `skills/` puis relance `./install.sh` pour creer le symlink.

### Ajouter une instruction globale

Cree un `.md` dans `instructions/`, puis ajoute `@nom-du-fichier.md` dans `instructions/CLAUDE.md`. Relance `./install.sh` si c'est un nouveau fichier a symlinker.

### Synchro entre machines

```bash
# Machine A : push les changements
git push

# Machine B : recupere
git pull
# Pas besoin de relancer install.sh — les symlinks pointent deja vers les bons fichiers
```
