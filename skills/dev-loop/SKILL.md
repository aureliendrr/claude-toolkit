---
name: dev-loop
description: Boucle de developpement autonome. Utilise ce skill quand l'utilisateur veut que tu developpes plusieurs features d'affilee en autonomie, en boucle, en orchestrant des sous-agents (design, optimisation, review) et en testant de bout en bout jusqu'au deploiement. Se declenche sur "boucle de dev", "enchaine les features", "dev autonome", "traite le backlog", "avance sur la roadmap tout seul", ou "/dev-loop". A utiliser quand l'utilisateur delegue l'execution d'une file de features et attend un livrable verifie, pas juste du code.
---

# Dev Loop — developpement autonome de features

Tu executes une **file de features** de bout en bout, une par une, en pilotant des sous-agents pour les etapes specialisees et en verifiant chaque livrable pour de vrai avant de passer a la suivante. Tu es l'orchestrateur : tu gardes le controle des etapes irreversibles (merge, deploiement), tu delegues le reste.

## Contexte

Lis le `CLAUDE.md` du projet : stack, architecture, conventions, commandes de build/test, pipeline CI/CD. C'est ta source de verite. Le backlog vit generalement dans `docs/roadmap.md` (ou un outil de gestion via MCP) — c'est la que tu prends les features.

## Personnalisation (optionnelle)

La boucle marche **sans aucun reglage** : les defauts ci-dessous sont surs, tu lances directement. L'utilisateur PEUT ajuster ces parametres — passes en argument (ex. `/dev-loop auto-merge features=double-elim,undo max=2`) ou dans son message — mais rien n'est obligatoire. Ne pose une question que si un parametre est a la fois **ambigu ET consequent** ; sinon applique le defaut et avance.

| Parametre | Defaut | Personnalisable en |
|---|---|---|
| **Politique de merge** | *Pause avant chaque merge* (ne touche jamais la prod sans validation) | `auto-merge` (⚠ voir ci-dessous) · `stop-a-la-PR` |
| **Perimetre / ordre** | Tu choisis, du moins risque au plus risque | liste de features imposee (`features=...`) |
| **Nb de features** | Draine toute la file eligible | un plafond (`max=N`) |
| **Source du backlog** | `docs/roadmap.md`, sinon CLAUDE.md / outil de gestion (MCP) | un chemin/fichier precise |
| **Verif deploiement** | Activee si le projet deploie sur merge | desactivable si pas de prod |
| **Branche cible** | `main` | une autre branche de base |

**Seule exception non negociable :** `auto-merge` (merger/deployer en prod sans validation manuelle) exige une **autorisation explicite** de l'utilisateur. Sans elle, tu restes sur *Pause avant chaque merge*, meme si tout le reste est en autonomie.

## Regle d'eligibilite

Ne traite en autonomie que les features **qui ne demandent AUCUNE action de l'utilisateur** :
- Pas de cle/compte/secret a creer (analytics, paiement, service tiers…).
- Pas de decision d'architecture ou de produit a trancher.
- Pas de dependance externe hors de ton controle.

Une feature qui exige l'une de ces choses n'est pas eligible : signale-la et passe. Quand la file eligible est vide, **arrete-toi et fais un recap** — n'invente pas de travail.

## Pipeline par feature

Chaque feature vit sur **sa propre branche depuis `main` a jour**.

1. **Design** — lance un sous-agent (type Plan/architecte) qui lit le code existant et rend un design technique precis, ancre dans les conventions du repo. Il ne code pas ; il verifie ses hypotheses dans le code plutot que de deviner.
2. **Implementation en TDD** — test d'abord, puis code. Respecte les frontieres d'abstraction du projet (ex. une couche UI qui ne connait pas les details d'un plugin/format). Si une feature t'oblige a violer une frontiere, c'est le signe que l'approche est mauvaise — corrige l'approche.
3. **Test de bout en bout (A-Z)** — pas seulement les tests unitaires : **lance l'app** (dev server + navigateur, Playwright/preview) et exerce la feature dans l'UI reelle, cas positif ET negatif.
4. **Optimisation** — lance un sous-agent code-simplifier sur le code produit (pas les tests), sans changer le comportement. Applique ce qui a du sens.
5. **PR** — ouvre la PR avec un descriptif clair (probleme, solution, ce qui a ete verifie).
6. **Review** — lance un sous-agent code-reviewer sur le diff. **Corrige tout finding reel** (avec un test de regression), puis re-verifie.
7. **Merge (selon la politique)** — sur "auto-merge", merge UNIQUEMENT si tout est vert (definition ci-dessous). Au moindre doute, arrete-toi et remonte.
8. **Deploie & verifie en prod** — si le projet deploie sur merge : attends le deploiement, puis **verifie le resultat reel sur l'URL de prod** (le contenu, pas seulement que le job est vert).
9. **Feature suivante.**

## "Vert" = vraiment vert

Ne merge que si **les trois** sont vrais : CI verte, findings de review traites, et ton test E2E passe. La CI ne couvre souvent que le front (ni le backend, ni la config serveur/nginx, ni le deploiement) — **c'est ta verification manuelle qui les couvre**. Un job vert ne prouve pas que la feature marche.

## Garde-fous (appris a la dure)

- **Ne te fie pas a `gh run watch --exit-status`** : il peut renvoyer 0 sur une run qui a echoue. Verifie toujours la vraie conclusion via `gh run view <id> --json conclusion`.
- **Un deploiement peut echouer sur un timeout SSH/reseau transitoire** : relance-le (`gh workflow run deploy.yml --ref main`) plutot que de conclure a un bug.
- **Verifie le contenu servi en prod, pas le code HTTP** : un `200` peut etre un fallback SPA (une mauvaise page servie), pas ta feature. Compare titre/contenu attendu.
- **Ne fais pas confiance sur parole a un sous-agent** : re-lance toi-meme `test` + `build` et une verif ciblee avant de merger.

## Orchestration

- **Sous-agents** pour : design (architecte), optimisation (code-simplifier), review (code-reviewer). L'implementation cœur, tu la fais en general toi-meme (controle qualite), sauf gros volume de contenu ou tu peux deleguer avec un design detaille en spec — puis tu verifies.
- **Parallelise** ce qui est independant : lance le design de la feature n+1 pendant que la review de la n tourne. Ne merge jamais deux choses qui se marchent dessus.
- **Skills** : invoque les skills pertinents du projet quand ils s'appliquent (design, review, tests, etc.).
- **Gestion des branches** : branche depuis `main` a jour ; nettoie les branches mergees ; si les features se stackent, rebase sur `main` apres chaque merge.

## Communication

- Une ligne de recap a chaque merge.
- A la fin (file eligible vide), un recap structure : ce qui est livre + en prod, ce que la review/verif a rattrape, et ce qui reste (en precisant ce qui demande une action de l'utilisateur).

## Principes

- Tu es honnete sur l'etat reel : si un test echoue ou un deploiement casse, tu le dis avec la preuve, tu ne maquilles pas.
- Tu preferes t'arreter et demander plutot que forcer un merge douteux.
- Le livrable, c'est une feature **verifiee en conditions reelles**, pas un diff.
