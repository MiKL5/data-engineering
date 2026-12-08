# Chrono cache

<div align="center>

![composer]()
![redis]()

</div>

C'est un projet d'initiation conçu pour comprendre la mécanique fondamentale de Redis : le stockage ultra-rapide en mémoire vive.  
Le but est simuler le mécanisme de cache d'un catalogue de cours en ligne ainsi que la gestion de sessions utilisateurs éphémères.  
Cela consiste à :
* Manipuler l'interface en ligne de commande ( redis-cli ) ;
* Structurer des clés lisibles avec des séparateurs conventionnels ;
* Stocker des objets simples sousforme de Hashes ;
* Automatiser le nettoyage de la mémoire grâce à l'expiration temporelle.

