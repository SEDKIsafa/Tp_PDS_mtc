# Première étape : serveur multi-processus

## Objectif

Le but de cette première étape est de transformer le serveur fourni en un serveur
multi-processus. À chaque nouvelle connexion, le serveur crée un processus fils
avec `fork()`. Chaque fils gère un client indépendamment, ce qui permet à
plusieurs clients d'être connectés en même temps.

Le père conserve l'écoute des nouvelles connexions. Pour éviter la création de
processus zombies, un gestionnaire du signal `SIGCHLD` récupère les fils
terminés avec `waitpid(..., WNOHANG)`.

## Compilation

Depuis le dossier `tp-mtc` :

```bash
make clean
make
```

## Démonstration

### Lancement du serveur et de deux clients

Dans trois terminaux différents, ou avec `xterm` :

```bash
xterm -e "./mtc_server -v 3000" &
xterm -e "./mtc_client localhost 3000 malak" &
xterm -e "./mtc_client localhost 3000 safa" &
```

Explication :

- `xterm -e "commande"` ouvre un nouveau terminal et exécute la commande.
- `&` lance la commande en arrière-plan pour rendre la main immédiatement.
- `./mtc_server -v 3000` démarre le serveur sur le port `3000` 
- `./mtc_client localhost 3000 malak` connecte un premier client.
- `./mtc_client localhost 3000 safa` connecte un second client.

La capture suivante montre que plusieurs clients sont connectés simultanément au
serveur :

![Démonstration de la première étape](test.png)

Dans cette première étape, chaque client envoie un message au serveur et reçoit
en retour son propre message transformé en majuscules. 

### Test automatique avec un script

Pour automatiser le test de plusieurs connexions clientes, nous avons ajouté :

- `lignes.txt` : fichier contenant les messages envoyés automatiquement par un client ;
- `test_part1.sh` : script shell qui lance plusieurs clients en mode batch.

Le fichier `lignes.txt` contient par exemple :

```txt
bonjour
au revoir
[quit]
```

Avec l'option `-b`, le programme `mtc_client` lit les lignes de ce fichier une
par une, comme si elles étaient saisies au clavier. Chaque client :

1. se connecte au serveur ;
2. envoie `bonjour` ;
3. envoie `au revoir` ;
4. envoie `[quit]` ;
5. se termine proprement.

Le script `test_part1.sh` permet de lancer plusieurs clients automatiquement,
avec des pseudos différents (`client_1`, `client_2`, etc.), afin de tester le
serveur sans ouvrir plusieurs terminaux manuellement.

Commande de lancement du serveur :

```bash
./mtc_server -v 3000
```

Commande de lancement du test automatique :

```bash
./test_part1.sh 3000 localhost 20 lignes.txt 0.1
```

Explication des paramètres :

- `3000` : port du serveur ;
- `localhost` : machine sur laquelle tourne le serveur ;
- `20` : nombre de clients à lancer ;
- `lignes.txt` : fichier lu par chaque client ;
- `0.1` : délai en secondes entre deux lancements de clients.

Ce script lance donc 20 clients en arrière-plan. Chaque client lit
automatiquement le contenu de `lignes.txt`, envoie ses messages au serveur, puis
quitte. Cela permet de vérifier rapidement que plusieurs clients peuvent être
traités par le serveur.

## Vérification des processus

Pour afficher les processus clients :

```bash
ps aux | grep mtc_client
```

Cette commande permet de vérifier que plusieurs clients `mtc_client` sont bien
présents en même temps.

![Test processus actifs](test2.png)

Pour surveiller en continu l'état des processus :

```bash
watch "ps aux | grep mtc_client"
```

![clients](watch_client.png)
On peut faire de même pour le serveur :

```bash
watch "ps aux | grep mtc_server"
```
![serveur](watch_server.png)

Pour vérifier l'absence de zombies, on peut afficher l'état des processus :

```bash
ps -el | grep mtc
```
![avant](z_avant.png)

Après que les 2 clients ont quitté :

![avant](z_apres.png)

Un processus zombie apparaîtrait avec l'état `Z`. Lors de nos tests, aucun
processus `Z` n'apparaît, car les fils terminés sont récupérés par le père via
le traitement du signal `SIGCHLD`.

Le test automatique avec `test_part1.sh` a été exécuté avec succès : le serveur
a accepté les connexions, traité les messages de tous les clients , puis
récupéré correctement les processus fils terminés. Aucun processus zombie n'a
été observé à la fin du test.

## Fin des tests

Pour arrêter les clients :

```bash
killall mtc_client
```

Pour arrêter le serveur :

```bash
killall mtc_server
```

On peut aussi utiliser :

```bash
pkill mtc_client
pkill mtc_server
```

## Conclusion

Les tests montrent que :

- plusieurs clients peuvent être connectés simultanément au serveur ;
- chaque client est pris en charge par un processus fils ;
- aucun processus zombie n'est conservé après la déconnexion d'un client.
