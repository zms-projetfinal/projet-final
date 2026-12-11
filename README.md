# Linux Lab — GitHub, Docker et Ubuntu

Projet final Linux, GitHub et Docker. Le site se trouve dans `site/` et tourne avec Apache dans un conteneur basé sur `php:8.4-apache`. Docker publie le port 80 du conteneur sur le port 8081 d’Ubuntu.

[Voir les étapes d’installation](#installation-sur-ubuntu)
## Installation sur Ubuntu

Installer Git, Docker et curl si ces outils manquent. Sur Ubuntu avec systemd, par exemple dans une VM Multipass :

```bash
sudo apt update
sudo apt install git docker.io curl
sudo systemctl enable --now docker
```

Vérifier que le compte qui lancera les scripts peut accéder à Docker avec `docker info`. Sur une VM de TP dédiée, un administrateur peut ajouter ce compte au groupe `docker` avec `sudo usermod -aG docker "$USER"`. Ce groupe donne des privilèges équivalents à ceux de root. Après l’ajout, fermer puis rouvrir la session Ubuntu et refaire le test.

Cloner le projet :

```bash
mkdir -p ~/serveur
git clone https://github.com/zms-projetfinal/projet-final.git ~/serveur/projet-final
cd ~/serveur/projet-final
ls -l scripts/
```

Les deux scripts doivent être exécutables dès le clone. Ouvrir `/etc/hosts` avec les droits nécessaires depuis Ubuntu.

```bash
sudoedit /etc/hosts
```

Ajouter la ligne suivante une seule fois, puis enregistrer et quitter.

```text
127.0.0.1 zms.test
```

Vérifier que `zms.test` pointe vers `127.0.0.1`.

```bash
getent hosts zms.test
```

Depuis la branche `main`, lancer le premier déploiement et vérifier l’accès :

```bash
./scripts/deploy.sh
curl http://zms.test:8081/
```

Le domaine `zms.test` est configuré dans Ubuntu. Depuis le navigateur du Mac, utiliser l’adresse IP de la VM indiquée par `multipass list`, avec le port 8081.

## Scripts

- `deploy.sh` vérifie l’accès à Docker, récupère les modifications, reconstruit l’image, remplace le conteneur `site` et vérifie que le site répond.
- `stats.sh` affiche le nombre de requêtes, le nombre de 404, l’IP la plus active et la page la plus demandée à partir des journaux Apache. Il utilise le conteneur `site` par défaut et accepte un autre nom en argument.

Pour choisir explicitement le conteneur `site`, lancer `./scripts/stats.sh site`.

Pour alimenter les statistiques, visiter plusieurs pages et provoquer une erreur 404 :

```bash
curl -s -o /dev/null http://zms.test:8081/
curl -s -o /dev/null http://zms.test:8081/contact.html
curl -s -o /dev/null -w '%{http_code}\n' http://zms.test:8081/page-inexistante
./scripts/stats.sh
```

## Commande deployer

Pour lancer le déploiement depuis un autre dossier, ajouter cet alias à `~/.bashrc` dans Ubuntu :

```bash
alias deployer='bash "$HOME/serveur/projet-final/scripts/deploy.sh"'
```

Ouvrir une nouvelle session Bash ou recharger la configuration avec `source ~/.bashrc`, puis lancer `deployer`. Si le dépôt a été cloné ailleurs, adapter le chemin dans l’alias.

## Répartition

- Mathis a ouvert les PR du site, du Dockerfile, des scripts et du README principal. Il a relu les PR #14 et #15 et résolu le conflit du README en fusionnant `main` dans la branche de Sami.
- Zineddine a ouvert la PR #14 pour améliorer la présentation du README. Il a relu les PR du site, du Dockerfile et du README principal.
- Sami a ouvert la PR #15 pour compléter le README. Il a relu les PR des scripts de déploiement et de statistiques.

## Captures de validation

Ces images reprennent les sorties des commandes exécutées sur Ubuntu.
Le test a volontairement généré une erreur 404

### Déploiement

![Sortie de deploy.sh se terminant par Déploiement réussi](docs/captures/deploiement.png)

### Statistiques

![Sortie de stats.sh avec les quatre indicateurs demandés](docs/captures/statistiques.png)

### Domaine local

![Contenu HTML renvoyé par curl sur zms.test:8081](docs/captures/domaine.png)
