# Docker

## Principe
Le `Dockerfile` fonctionne en deux étapes (multi-stage) :

1. **build** (`node:24-alpine`) : `npm ci`, puis compilation Angular
2. **runtime** (`nginxinc/nginx-unprivileged:alpine`) : sert les fichiers compilés

L'image finale ne contient ni Node, ni `node_modules`, ni le code source.

| Instruction | Rôle |
|---|---|
| `USER root` + `RUN apk upgrade --no-cache` | Met à jour les paquets système pour corriger les failles signalées par Trivy |
| `COPY nginx.conf ...` | Remplace la configuration par défaut de Nginx |
| `COPY --from=build ...` | Récupère le résultat du build Angular |
| `USER 101` | Repasse à l'utilisateur `nginx`, sans droits root |
| `EXPOSE 8080` | Documente le port (ne l'ouvre pas) |
| `CMD ["nginx", "-g", "daemon off;"]` | Lance Nginx au premier plan, pour que le conteneur reste actif |

Autres fichiers :
- `nginx.conf` : écoute sur le port 8080 et renvoie vers `index.html`
  pour que les routes Angular fonctionnent
- `.dockerignore` : exclut `node_modules`, `.github`, les rapports et les
  fichiers inutiles du build

## Pourquoi nginx-unprivileged et USER 101 ?
Dans `nginx:alpine`, l'utilisateur `nginx` ne peut pas écrire dans les dossiers
de travail de Nginx : le conteneur s'arrête au démarrage. L'image
`nginx-unprivileged` est préparée pour tourner sans root, sur un port supérieur
à 1024 (d'où 8080). `101` est l'identifiant de l'utilisateur `nginx`.

## Commandes (à lancer à la racine du projet)

| Commande | Action |
|---|---|
| `docker build --pull -t ria-collector-shop .` | Construit l'image (`--pull` récupère la dernière image de base) |
| `docker images` | Liste les images locales |
| `docker run -d -p 8080:8080 --name ria-collector-shop-container ria-collector-shop` | Crée et démarre le conteneur en arrière-plan |
| `docker ps -a` | Liste les conteneurs et leur état |
| `docker logs ria-collector-shop-container` | Affiche les logs |
| `docker exec -it ria-collector-shop-container sh` | Ouvre un terminal dans le conteneur |
| `docker stop ria-collector-shop-container` | Arrête le conteneur |
| `docker start ria-collector-shop-container` | Redémarre un conteneur arrêté |
| `docker rm ria-collector-shop-container` | Supprime le conteneur arrêté |
| `docker rmi ria-collector-shop` | Supprime l'image |

Application : http://localhost:8080

## Après une modification du code
```bash
docker stop ria-collector-shop-container
docker rm ria-collector-shop-container
docker build --pull -t ria-collector-shop .
docker run -d -p 8080:8080 --name ria-collector-shop-container ria-collector-shop
```

## Vérifier les failles comme la pipeline
```bash
docker run --rm ria-collector-shop apk list --installed busybox
```

## Docker dans la pipeline
Le job `docker` de `docker.yml` construit l'image, la scanne avec Trivy
(HIGH/CRITICAL corrigeables), puis la publie sur Docker Hub :

```bash
docker pull <utilisateur>/ria-collector-shop:latest
docker run -d -p 8080:8080 <utilisateur>/ria-collector-shop:latest
```

Si Trivy échoue : lis le tableau (paquet, CVE, version corrigée), mets à jour la
base ou le paquet, puis relance. En dernier recours, un CVE sans correctif
applicable peut être justifié dans un fichier `.trivyignore`.