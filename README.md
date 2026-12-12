# RIACollectorShop

This project was generated using [Angular CLI](https://github.com/angular/angular-cli) version 22.3.0.

# Docker

## Principe
Le `Dockerfile` fonctionne en deux étapes (multi-stage) :
1. **build** (`node:24-alpine`) : installe les dépendances et compile Angular
2. **exécution** (`nginx-unprivileged:alpine`) : sert les fichiers compilés

L'image finale ne contient ni Node, ni `node_modules`, ni le code source, et
Nginx tourne sans les droits root.

- `nginx.conf` : écoute sur le port 8080 et renvoie vers `index.html`
  pour que les routes Angular fonctionnent
- `.dockerignore` : exclut les fichiers inutiles du build

## Commandes (à lancer à la racine du projet)

| Commande | Action |
|---|---|
| `docker build -t ria-collector-shop .` | Construit l'image |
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
docker build -t ria-collector-shop .
docker run -d -p 8080:8080 --name ria-collector-shop-container ria-collector-shop
```