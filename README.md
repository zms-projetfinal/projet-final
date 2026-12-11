# Linux Lab

Projet final Linux, GitHub et Docker. Le site se trouve dans `site/` et tourne avec Apache dans un conteneur basé sur `php:8.4-apache`. Docker publie le port 80 du conteneur sur le port 8081 d’Ubuntu.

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

Les deux scripts doivent être exécutables dès le clone. Dans le fichier `/etc/hosts` d’Ubuntu, ajouter la ligne suivante une seule fois :

```text
127.0.0.1 zms.test
```

Depuis la branche `main`, lancer le premier déploiement et vérifier l’accès :

```bash
./scripts/deploy.sh
curl http://zms.test:8081/
```

Le domaine `zms.test` est configuré dans Ubuntu. Depuis le navigateur du Mac, utiliser l’adresse IP de la VM indiquée par `multipass list`, avec le port 8081.
