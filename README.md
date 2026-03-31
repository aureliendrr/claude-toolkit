# claude-toolkit

Personal Claude Code configuration — instructions, hooks, skills, and settings versioned in one place.

## Structure

```
instructions/     # Global CLAUDE.md + included files (RTK.md, etc.)
hooks/            # Hook scripts (rtk-rewrite, etc.)
skills/           # Custom skills (.md files)
settings.json     # Claude Code settings (plugins, hooks, preferences)
```

## Installation sur un nouveau Mac

### Prérequis

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installé
- [rtk](https://github.com/rtk-ai/rtk#installation) installé (pour le hook de token savings)
- `jq` installé (`brew install jq`)

### Setup

```bash
# Clone le repo
git clone git@github.com:aureliendrr/claude-toolkit.git ~/code/perso/claude-toolkit

# Lance l'install
cd ~/code/perso/claude-toolkit
./install.sh
```

Le script :
1. Crée `~/.claude/` si besoin
2. Symlink `settings.json` (plugins, hooks, préférences)
3. Symlink `CLAUDE.md` + `RTK.md` (instructions globales)
4. Symlink le hook `rtk-rewrite.sh`
5. Symlink les skills custom (s'il y en a)

Les fichiers existants sont sauvegardés en `.bak`.

### Après l'install

Relance Claude Code — tout est pris en compte automatiquement.

## Ajouter une skill

1. Crée un fichier `.md` dans `skills/`
2. Relance `./install.sh`

## Modifier les settings

Edite `settings.json` dans ce repo (pas dans `~/.claude/`, c'est un symlink).
Commit + push pour garder la synchro entre machines.
