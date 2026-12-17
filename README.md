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

Cloner le projet dans un dossier libre. Les commandes suivantes s’exécutent dans Ubuntu.

```bash
mkdir -p ~/serveur
umask 022
git clone https://github.com/zms-projetfinal/projet-final.git ~/serveur/projet-final
cd ~/serveur/projet-final
ls -l scripts/
```

Les deux scripts doivent afficher `-rwxr-xr-x` dès le clone. Git conserve le droit d’exécution. Le masque `022` retire les droits d’écriture du groupe et des autres utilisateurs pour les nouveaux fichiers.

### Domaine local

Ouvrir `/etc/hosts` avec les droits nécessaires dans Ubuntu.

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

Sur une VM Multipass, cloud-init peut régénérer ce fichier au démarrage. Si `getent hosts zms.test` ne renvoie rien après un redémarrage, rétablir la ligne avec `sudoedit /etc/hosts` puis vérifier à nouveau.

### Premier déploiement

Avant de lancer le script, vérifier dans Ubuntu qui utilise le port TCP 8081 et si un conteneur nommé `site` existe déjà.

```bash
ss -ltn 'sport = :8081'
docker ps -a --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
```

- **Premier lancement** — Si `ss` affiche uniquement l’en-tête, vérifier aussi dans Docker que le port 8081 et le nom `site` sont libres. Si les deux sont disponibles, le déploiement peut commencer.
- **Mise à jour** — Une ligne `LISTEN` sur 8081 est normale si le conteneur `site` du projet utilise déjà la redirection `8081->80/tcp`. Le script remplace ce conteneur, même s’il est arrêté.
- **Conflit** — Si un autre service occupe le port ou si le nom `site` appartient à un autre projet, régler le conflit avant de lancer le script.

Depuis la branche `main`, lancer le déploiement et tester le domaine local.

```bash
./scripts/deploy.sh
curl http://zms.test:8081/
```

Attendre **Déploiement réussi**, puis vérifier que le HTML contient le titre de la page. Une première tentative de connexion peut échouer pendant le démarrage d’Apache. Le script réessaie jusqu’à cinq fois.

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

Chaque déploiement crée un nouveau conteneur avec ses propres journaux. Le contrôle HTTP de `deploy.sh` compte déjà comme une requête.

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

Ces trois captures du terminal Ubuntu ont été obtenues avec `tmux capture-pane` puis exportées en PNG. Après le déploiement, nous avons testé le domaine, la page de contact et une adresse inexistante pour provoquer une erreur 404.

### Déploiement

![Sortie de deploy.sh se terminant par Déploiement réussi](docs/captures/deploiement.png)

### Statistiques

![Sortie de stats.sh avec les quatre indicateurs demandés](docs/captures/statistiques.png)

### Domaine local

![Contenu HTML renvoyé par curl sur zms.test:8081](docs/captures/domaine.png)
