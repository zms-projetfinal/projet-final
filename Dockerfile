# Image de base avec PHP et Apache
FROM php:8.4-apache

# Copie des fichiers du site internet
COPY site/ /var/www/html/

# Apache écoute sur le port 80 dans le conteneur, publié sur le port 8081 côté Ubuntu au lancement.
EXPOSE 80
