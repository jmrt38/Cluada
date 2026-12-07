# Installer Docker et lancer une base PostgreSQL

**Guide apprenantes · Bloc 1 · à garder sous la main jusqu'à la fin du bloc**

\---

## Pourquoi Docker

Tu as besoin d'une base PostgreSQL sur ta machine. Tu pourrais l'installer directement — mais il faudrait choisir une version, la configurer, créer un utilisateur, et recommencer différemment selon que tu es sur Mac, Windows ou Linux. Sans compter le jour où tu voudras tout supprimer proprement.

Docker règle ça : tu télécharges **une image** (PostgreSQL déjà installé et configuré par ceux qui l'ont écrit), tu la lances, et tu as une base qui tourne. Identique chez toi, chez ta voisine et sur le serveur.

Trois mots à connaître, et ça suffira pour tout le bloc :

|Mot|Ce que c'est|
|-|-|
|**image**|un modèle prêt à l'emploi, téléchargé depuis internet — ici `postgres:16`|
|**conteneur**|l'image qui tourne sur ta machine, isolée du reste|
|**volume**|l'endroit où les données sont rangées, et qui survit à l'arrêt du conteneur|

Et un fichier : **`docker-compose.yml`**, qui décrit tout ça pour que tu n'aies pas à taper vingt options en ligne de commande.

\---

## 1\. Installer Docker

### Sur macOS

1. Télécharge **Docker Desktop** sur [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/)
2. ⚠️ **Choisis la bonne puce** : *Apple Silicon* si ton Mac a une puce M1/M2/M3/M4, *Intel chip* sinon. En cas de doute : menu  → À propos de ce Mac.
3. Ouvre le `.dmg`, glisse Docker dans Applications, lance-le.
4. Laisse-le tourner : l'icône baleine doit apparaître dans la barre du haut.

### Sur Windows

1. Télécharge **Docker Desktop** sur [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/)
2. **Avant d'installer**, active WSL2 — c'est l'étape qui bloque le plus de monde. Ouvre PowerShell **en administratrice** et tape :

```powershell
   wsl --install
   ```

   Puis **redémarre ton ordinateur**. Oui, vraiment.

3. Lance l'installeur Docker Desktop, coche *Use WSL 2 instead of Hyper-V*.
4. Redémarre encore une fois si on te le demande.
5. Ouvre Docker Desktop et laisse-le démarrer complètement (la baleine se stabilise).

> Si `wsl --install` échoue : il faut activer la virtualisation dans le BIOS. Signale-le à une intervenante plutôt que de t'y aventurer seule.

### Sur Linux (Ubuntu / Debian)

```bash
sudo apt update
sudo apt install docker.io docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
```

Puis **déconnecte-toi et reconnecte-toi** (ou redémarre) pour que le dernier ordre prenne effet — sans ça, tu devras taper `sudo` devant chaque commande.

### Vérifier que ça marche

Dans un terminal :

```bash
docker --version
docker compose version
```

Les deux doivent afficher un numéro de version. Si oui, tu peux passer à la suite.

### Avec Git Bash ou le terminal de VS Code (Windows)

Depuis la semaine 1, ton terminal est **Git Bash**. Les commandes de ce guide marchent dedans, avec trois points d'attention.

1. **Docker Desktop doit être lancé** avant de taper une commande `docker`. Attends que la baleine se stabilise.
2. **Rouvre Git Bash après l'installation.** Un Git Bash déjà ouvert ne connaît pas la commande `docker`. Ferme toutes les fenêtres, puis rouvres-en une. Si ça ne suffit pas, redémarre l'ordinateur.
3. **Dans VS Code, choisis le profil Git Bash.** Clique sur la flèche à côté du `+` du panneau Terminal, puis sur *Git Bash*. Le terminal par défaut est PowerShell : les commandes `docker compose` y marchent, mais pas les commandes Unix (`cat`, `ls`, `<`) du reste du bloc.

**`winpty` : si Git Bash refuse une commande interactive.** Pour te connecter à la base (section 2), tu verras peut-être :

```
the input device is not a TTY. If you are using mintty, try prefixing the command with 'winpty'
```

Ça arrive dans la fenêtre Git Bash classique (pas dans le terminal de VS Code, en général). Ajoute alors `winpty` devant la commande :

```bash
winpty docker compose exec db psql -U ada -d NOM\_DE\_LA\_BASE
```

`winpty` est installé avec Git Bash. Tu n'en as besoin que pour les commandes où tu tapes toi-même dans le conteneur (`psql`). Pour `docker compose up -d`, `ps` ou `down`, tu n'en mets jamais.

\---

## 2\. Lancer la base du projet

Place-toi dans le dossier de ton projet, celui qui contient le `docker-compose.yml` fourni.

```bash
docker compose up -d
```

`-d` veut dire *detached* : le conteneur tourne en arrière-plan et te rend la main.

Vérifie qu'il tourne :

```bash
docker compose ps
```

Tu dois voir ton conteneur avec le statut `running` ou `Up`.

### Charger les données

**Deux cas de figure, selon le projet.**

**Cas 1 — le dump se charge tout seul.** Si tu vois dans le `docker-compose.yml` une ligne du genre :

```yaml
- ./adakor.sql:/docker-entrypoint-initdb.d/01-adakor.sql
```

alors PostgreSQL exécute ce fichier **automatiquement au tout premier démarrage**. Tu n'as rien à faire : après `docker compose up -d`, les données sont déjà là.

⚠️ Attention : c'est **au premier démarrage seulement**. Si le volume existe déjà, PostgreSQL considère que la base est initialisée et ignore le fichier. Pour forcer un rechargement : `docker compose down -v` puis `docker compose up -d`.

**Cas 2 — tu charges toi-même.** Si le `docker-compose.yml` ne mentionne pas ton `.sql`, charge-le à la main :

```bash
docker compose exec -T db psql -U ada -d NOM\_DE\_LA\_BASE < fichier.sql
```

Remplace `NOM\_DE\_LA\_BASE` par celui indiqué dans ton brief (`adakor`, `laremise`…). Le `db` est le nom du service dans le `docker-compose.yml` — vérifie-le si tu as une erreur.

**Dans les deux cas, vérifie** en te connectant à la base (ci-dessous) et en comptant les lignes d'une table. Ton brief te donne le chiffre attendu.

### Se connecter pour regarder les données

Deux façons, les deux sont valables :

**En ligne de commande**, directement dans le conteneur :

```bash
docker compose exec db psql -U ada -d NOM\_DE\_LA\_BASE
```

Tu obtiens un prompt `=#` où taper du SQL. Quelques commandes utiles : `\\dt` liste les tables, `\\d nom\_table` décrit une table, `\\q` pour sortir.

**Avec un outil graphique** (DBeaver, TablePlus, l'extension PostgreSQL de VS Code), en utilisant ces paramètres :

|Champ|Valeur|
|-|-|
|Hôte|`localhost`|
|Port|`5432`|
|Base|celle indiquée dans ton brief|
|Utilisateur|`ada`|
|Mot de passe|`ada`|

\---

## 3\. Les commandes du quotidien

```bash
docker compose up -d       # démarrer
docker compose ps          # voir ce qui tourne
docker compose logs -f     # voir ce qu'il se passe (Ctrl+C pour sortir)
docker compose stop        # arrêter sans rien perdre
docker compose down        # arrêter et supprimer le conteneur (les données restent)
docker compose down -v     # ⚠️ tout supprimer, données comprises
```

> \*\*`docker compose down -v` est ta commande de secours.\*\* Base cassée, données incohérentes, tu ne sais plus ce que tu as modifié ? Tu supprimes tout et tu recharges le dump. Trente secondes, et tu repars propre. N'aie pas peur de l'utiliser — c'est fait pour.

\---

## 4\. Quand ça ne marche pas

### « port is already allocated » ou « address already in use »

Quelque chose occupe déjà le port 5432 — le plus souvent un PostgreSQL installé directement sur ta machine, ou un conteneur d'un autre projet.

**Solution 1** — trouve et arrête le coupable :

```bash
docker ps          # un autre conteneur tourne ?
docker stop NOM
```

**Solution 2** — change de port. Dans `docker-compose.yml`, remplace :

```yaml
ports:
  - "5432:5432"
```

par

```yaml
ports:
  - "5433:5432"
```

Puis `docker compose up -d`. Pense à utiliser **5433** dans ton outil graphique et dans ton `.env`.

### « Cannot connect to the Docker daemon »

Docker Desktop n'est pas lancé. Ouvre-le et attends que la baleine se stabilise.

Sur Linux : `sudo systemctl start docker`.

### « permission denied » sur Linux

Tu as oublié de te reconnecter après le `usermod`. Déconnecte-toi et reconnecte-toi.

### La commande `psql` n'existe pas

C'est normal : `psql` est **dans le conteneur**, pas sur ta machine. C'est pour ça qu'on écrit `docker compose exec db psql`.

### Le conteneur démarre puis s'arrête aussitôt

```bash
docker compose logs
```

Lis les dernières lignes : PostgreSQL explique lui-même ce qui l'a arrêté. Le plus souvent, un `docker-compose.yml` mal indenté (le YAML est très sensible à l'indentation) ou un volume corrompu — dans ce cas, `docker compose down -v` puis on recharge.

### Mes données ont disparu

Tu as probablement lancé `docker compose down -v`. Les données sont perdues, mais ce n'est pas grave : recharge le dump `.sql`, il est fait pour ça. C'est même une bonne habitude de vérifier que ton projet se remonte de zéro.

### J'ai modifié le fichier .sql mais rien ne change

Le fichier monté dans `/docker-entrypoint-initdb.d/` n'est lu qu'à la **création** de la base. Pour repartir de ton fichier modifié :

```bash
docker compose down -v
docker compose up -d
```

### Docker prend beaucoup de place

```bash
docker system df       # voir ce qui occupe
docker system prune    # nettoyer ce qui ne sert plus
```

\---

## 5\. Comprendre le docker-compose.yml

Tu n'as pas à l'écrire, mais autant savoir le lire :

```yaml
services:
  db:                              # le nom du service (celui de docker compose exec)
    image: postgres:16             # l'image téléchargée, version 16
    container\_name: laremise-db    # le nom du conteneur, pour s'y retrouver
    environment:                   # la configuration de PostgreSQL
      POSTGRES\_USER: ada
      POSTGRES\_PASSWORD: ada
      POSTGRES\_DB: laremise
    ports:
      - "5432:5432"                # port sur ta machine : port dans le conteneur
    volumes:
      - laremise-data:/var/lib/postgresql/data   # où les données sont rangées

volumes:
  laremise-data:                   # déclaration du volume nommé
```

Certains projets ajoutent une ligne dans `volumes:` pour charger le dump automatiquement :

```yaml
      - ./adakor.sql:/docker-entrypoint-initdb.d/01-adakor.sql
```

Elle signifie : « prends le fichier `adakor.sql` qui est à côté du compose, et place-le dans le dossier que PostgreSQL lit au premier démarrage ».

La ligne `"5432:5432"` se lit ainsi : **à gauche le port de ta machine, à droite celui du conteneur**. C'est le seul endroit à changer si le port est occupé — jamais celui de droite.

\---

## En cas de blocage

Poste sur le canal Discord de la promo avec **trois informations** : ton système (Mac Intel, Mac Apple Silicon, Windows, Linux), la commande exacte que tu as tapée, et le message d'erreur complet — copié-collé, pas résumé.

Une installation qui résiste plus de trente minutes n'est pas un problème de compétence : c'est un problème de machine. Appelle une intervenante.

