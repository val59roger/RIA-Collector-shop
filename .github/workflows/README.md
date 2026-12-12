# Pipeline CI/CD (GitHub Actions)

## Déclenchement
Seul `ci.yml` écoute les événements. Les 4 autres workflows sont appelés par lui.

- `push` sur `main`
- `pull_request` vers `main`
- lancement manuel (`workflow_dispatch`)

Un push sur une autre branche sans Pull Request ne déclenche rien.
Une nouvelle exécution sur la même branche annule la précédente (`concurrency`).

## Enchaînement

```
preparation ──> quality (lint → tests → sonar) ──> audit ──┐
                                                           ├──> docker
security (en parallèle, dès le départ) ────────────────────┘
```

## 1. Source & Preparation (`ci.yml`)
Checkout, Node 24.15.0 avec cache npm, `npm ci`, puis build Angular de production.

## 2. Security (`security.yml`), 4 jobs en parallèle

| Job | Rôle | Bloquant |
|---|---|---|
| Gitleaks | Cherche des secrets, avec l'historique Git complet | Oui |
| CodeQL | Analyse statique du TypeScript, résultats dans l'onglet Security | Le job n'échoue pas sur une simple alerte |
| Trivy | Scan des fichiers du dépôt (détail ci-dessous) | Oui |
| Zizmor | Audite la sécurité des workflows eux-mêmes | Oui |

Étapes Trivy :
1. Rapport JSON complet, non bloquant, conservé 30 jours
2. Échec sur les vulnérabilités HIGH/CRITICAL corrigeables
3. Échec dès MEDIUM (vulnérabilités, secrets, mauvaises configurations, licences)

## 3. Quality (`quality.yml`), jobs en série
1. **ESLint** : `npm run lint`
2. **Tests** : Vitest avec couverture (seuil de 80 %), rapport conservé 7 jours
3. **SonarQube Cloud** : seulement sur `main` ou sur une PR venant du même dépôt
   (pas les forks). L'étape de scan n'est pas bloquante.

## 4. Audit (`audit.yml`), jobs en parallèle
- **npm audit** : échec à partir de HIGH
- **Dependency Review** : seulement sur PR, échec si la PR ajoute une dépendance
  vulnérable HIGH ou plus

## 5. Docker (`docker.yml`)
Attend `security` et `audit`. Construit l'image `angular-app:<SHA du commit>`,
puis Trivy la scanne (échec sur HIGH/CRITICAL corrigeables).

L'image n'est ni publiée sur un registre ni déployée.

## Secrets
- `SONAR_TOKEN` : à créer dans les secrets du dépôt
- `GITHUB_TOKEN` : fourni automatiquement