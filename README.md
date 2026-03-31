# claude-toolkit

Ma configuration perso pour [Claude Code](https://docs.anthropic.com/en/docs/claude-code), versionnée dans un repo Git.

## Pourquoi ?

Claude Code stocke sa config dans `~/.claude/` : instructions globales, settings, hooks, skills... Problème : c'est local, pas versionné, et si on change de machine on repart de zéro.

Ce repo centralise tout ça. Un `git clone` + `./install.sh` et c'est configuré — même config partout, toujours à jour.

## Ce qu'il contient

### Instructions globales (`instructions/`)

Les fichiers `CLAUDE.md` et includes qui s'appliquent à **tous les projets**. C'est là qu'on met les règles transversales : conventions, outils à utiliser, comportements par défaut.

- **CLAUDE.md** — point d'entrée, inclut les autres fichiers via `@`
- **RTK.md** — instructions pour [RTK](https://github.com/rtk-ai/rtk) (Rust Token Killer), un proxy CLI qui réduit de 60-90% la consommation de tokens sur les commandes shell

### Hooks (`hooks/`)

Scripts exécutés automatiquement par Claude Code à certains moments (avant un outil, après une commande, etc.).

- **rtk-rewrite.sh** — intercepte chaque commande Bash et la réécrit via `rtk` pour économiser des tokens. Transparent, zéro effort.

### Skills (`skills/`)

Skills custom en `.md` — des prompts spécialisés invocables avec `/nom-de-la-skill`. Pour l'instant vide, à remplir au fur et à mesure.

### Settings (`settings.json`)

La config Claude Code elle-même :

- **Mode auto** — pas de prompts de permission à chaque outil
- **Thinking activé** — réflexion étendue par défaut
- **Plugins** — commit-commands, code-review, pr-review-toolkit, frontend-design, code-simplifier, seo-analysis-monitoring
- **Hook RTK** — branché sur chaque appel Bash

## Structure

```
claude-toolkit/
├── instructions/
│   ├── CLAUDE.md           # Instructions globales (inclut RTK.md)
│   └── RTK.md              # Config RTK (token savings)
├── hooks/
│   └── rtk-rewrite.sh      # Hook de réécriture RTK
├── skills/                  # Skills custom (.md)
├── settings.json            # Settings Claude Code
├── install.sh               # Script d'installation (symlinks)
└── README.md
```

## Installation

### Prérequis

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installé
- [rtk](https://github.com/rtk-ai/rtk#installation) installé (`cargo install rtk`)
- `jq` installé (`brew install jq`)

### Setup

```bash
git clone git@github.com:aureliendrr/claude-toolkit.git ~/code/perso/claude-toolkit
cd ~/code/perso/claude-toolkit
./install.sh
```

Le script crée des symlinks de `~/.claude/` vers ce repo :

| Fichier | Symlink créé |
|---|---|
| `instructions/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `instructions/RTK.md` | `~/.claude/RTK.md` |
| `hooks/rtk-rewrite.sh` | `~/.claude/hooks/rtk-rewrite.sh` |
| `settings.json` | `~/.claude/settings.json` |
| `skills/*.md` | `~/.claude/skills/*.md` |

Les fichiers existants sont sauvegardés en `.bak` avant d'être remplacés.

Relance Claude Code après l'install.

## Usage au quotidien

### Modifier la config

Edite les fichiers **dans ce repo**, pas dans `~/.claude/` (ce sont des symlinks). Puis :

```bash
git add -A && git commit -m "update config" && git push
```

Sur une autre machine : `git pull` et c'est à jour.

### Ajouter une skill

Crée un `.md` dans `skills/` puis relance `./install.sh` pour créer le symlink.

### Ajouter une instruction globale

Crée un `.md` dans `instructions/`, puis ajoute `@nom-du-fichier.md` dans `instructions/CLAUDE.md`. Relance `./install.sh` si c'est un nouveau fichier à symlinker.

### Synchro entre machines

```bash
# Machine A : push les changements
git push

# Machine B : récupère
git pull
# Pas besoin de relancer install.sh — les symlinks pointent déjà vers les bons fichiers
```
