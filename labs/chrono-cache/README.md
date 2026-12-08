<h1>Chrono cache<a href="https://github.com/MiKL5/data-engineering"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/redis/redis-original.svg" alt="Redis" height="64" align="right"></a></h1>
<div align="center">

![Redis](https://img.shields.io/badge/Redis-FF4438?style=flat&logo=redis&logoColor=white) &nbsp; ![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)

</div>

C'est un projet d'initiation conçu pour comprendre la mécanique fondamentale de Redis : le stockage ultra-rapide en mémoire vive.  
Le but est simuler le mécanisme de cache d'un catalogue de cours en ligne ainsi que la gestion de sessions utilisateurs éphémères.  
Cela consiste à :
* Manipuler l'interface en ligne de commande ( redis-cli ) ;
* Structurer des clés lisibles avec des séparateurs conventionnels ;
* Stocker des objets simples sousforme de Hashes ;
* Automatiser le nettoyage de la mémoire grâce à l'expiration temporelle.

Voici le [journal de session CLI](notes)