---
description: Boucle de validation iterative avec score de confiance 0-100
argument-hint: [fichier(s) de test a lancer]
model: opus
effort: max
---

# Confidence Loop

Evalue les changements en cours avec un score de confiance, corrige les faiblesses, et boucle jusqu'a atteindre le seuil.

## Variables

TEST_COMMAND: $ARGUMENTS
THRESHOLD: 95

## Workflow

### 1. Identifier les changements

- Lancer `git diff` pour lister tous les fichiers modifies.
- Si aucun changement, STOP et informer l'utilisateur.

### 2. Evaluer la confiance

Pour chaque fichier modifie, evaluer :

- **Correction logique** : le code fait-il ce qu'il est cense faire ?
- **Edge cases** : quels scenarios pourraient echouer ?
- **Regressions** : est-ce que ca casse du code existant ?
- **Conventions** : respect des patterns du codebase (CLAUDE.md) ?
- **Securite** : injections, params non filtres, failles OWASP ?

Attribuer un score global **0-100**.

### 3. Si score < THRESHOLD

Pour chaque point faible identifie :

1. Expliquer ce qui pourrait mal tourner
2. Appliquer le fix
3. Afficher le diff du fix

### 4. Lancer les tests

- Si `TEST_COMMAND` fourni : executer la commande
- Sinon : detecter automatiquement les fichiers de test correspondant aux fichiers modifies et les lancer avec le test runner du projet
- Si des tests echouent, corriger et relancer

### 5. Linter

- Lancer le linter du projet sur les fichiers modifies
- Corriger les violations

### 6. Re-evaluer

Repeter les etapes 2-5 jusqu'a :

- Score >= THRESHOLD
- Tests au vert
- Linter propre

Maximum 5 iterations. Si le seuil n'est pas atteint apres 5 iterations, lister explicitement ce qui bloque.

## Report

A chaque iteration, afficher :

| Iteration | Score | Tests | Linter | Corrections appliquees |
|-----------|-------|-------|--------|----------------------|

A la fin, afficher le score final et un resume des corrections effectuees.
