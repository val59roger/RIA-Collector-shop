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

Si un job échoue, ceux qui en dépendent ne se lancent pas.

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
2. **Tests** : Vitest avec couverture (seuil de 80 %), rapport `lcov.info`
   conservé 7 jours
3. **SonarQube Cloud** : seulement sur `main` ou sur une PR venant du même dépôt
   (pas les forks). Il récupère le rapport de couverture, lance le scan et
   attend le Quality Gate (5 minutes maximum). **Bloquant** : un scan en échec
   ou un Quality Gate non respecté fait échouer le job.

Les résultats d'une PR apparaissent dans l'onglet *Pull Requests* de SonarQube
Cloud. La vue `main` ne change qu'après le merge.

## 4. Audit (`audit.yml`), jobs en parallèle
- **npm audit** : échec à partir de HIGH
- **Dependency Review** : seulement sur PR, échec si la PR ajoute une dépendance
  vulnérable HIGH ou plus

## 5. Docker (`docker.yml`)
Attend `security` et `audit`. Étapes dans l'ordre :

1. Checkout
2. Connexion à Docker Hub (`DOCKERHUB_USERNAME` et `DOCKERHUB_TOKEN`)
3. Construction de l'image `<utilisateur>/ria-collector-shop:latest`, gardée sur
   le runner sans être publiée
4. Scan Trivy de l'image : échec sur HIGH/CRITICAL corrigeables
5. Publication sur Docker Hub (`docker push`)

La publication vient après le scan : une image avec une faille bloquante n'est
pas envoyée. L'étape n'a pas de condition de branche, donc une PR qui réussit
publie aussi l'image `latest`. L'image n'est pas déployée.

## Secrets et variables (Settings → Secrets and variables → Actions)

| Nom | Type | Utilisation |
|---|---|---|
| `SONAR_TOKEN` | Secret | Scan SonarQube Cloud |
| `DOCKERHUB_TOKEN` | Secret | Connexion Docker Hub (droit Read & Write) |
| `DOCKERHUB_USERNAME` | Variable | Identifiant Docker Hub |
| `GITHUB_TOKEN` | Automatique | Gitleaks, Zizmor |

Les workflows appelés ne reçoivent pas les secrets automatiquement : `ci.yml`
les transmet explicitement avec `secrets:`.