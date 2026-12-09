# 📖 Livre dont vous êtes le héros

Un jeu d'aventure textuel réalisé avec **Godot 4.7** en **GDScript**, dans le cadre du **Code Lab**.

Le joueur lit un passage de l'histoire, puis fait un choix qui change la suite.
Il gère ses **points de vie**, ramasse des **objets**, affronte des ennemis aux **dés**
et peut **reprendre sa partie** plus tard.

Deux façons de jouer :
- **📖 Mode histoire** : trois aventures écrites à la main, **Médiéval**, **Cyberpunk** et **Horreur**.
- **♾️ Mode infini** : une aventure **sans fin**, générée pendant la partie par une **IA locale** (Ollama), avec un générateur aléatoire de secours.

Chaque univers a son propre **style visuel**. Les histoires sont écrites dans des fichiers **JSON** : on peut créer une nouvelle aventure sans toucher au code.

---

## 📑 Sommaire

1. [Captures d'écran](#-captures-décran)
2. [Fonctionnalités](#-fonctionnalités)
3. [Installation et lancement](#-installation-et-lancement)
4. [Comment jouer](#-comment-jouer)
5. [Architecture du code](#-architecture-du-code)
6. [Format des histoires (JSON)](#-format-des-histoires-json)
7. [Le mode infini et l'IA locale](#-le-mode-infini-et-lia-locale)
8. [Styles visuels par univers](#-styles-visuels-par-univers)
9. [Carte de l'histoire (Mermaid)](#-carte-de-lhistoire-mermaid)
10. [Difficultés rencontrées et ce que j'ai appris](#-difficultés-rencontrées-et-ce-que-jai-appris)
11. [Pistes d'amélioration](#-pistes-damélioration)

---

## 📸 Captures d'écran

| Menu principal | Médiéval | Cyberpunk | Horreur |
|:---:|:---:|:---:|:---:|
| ![Menu](images/menu.png) | ![Médiéval](images/medieval.png) | ![Cyberpunk](images/cyberpunk.png) | ![Horreur](images/horreur.png) |

---

## ✨ Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| 🧭 **Menu à deux modes** | Mode histoire ou mode infini, puis choix de l'univers. Bouton « Continuer la partie » s'il existe une sauvegarde. |
| 🌍 **3 histoires écrites** | Médiéval (45 passages), Cyberpunk (43 passages) et Horreur (40 passages), avec plusieurs fins chacune. |
| ♾️ **Mode infini** | Les passages sont créés pendant la partie, au moment où le joueur y arrive. L'aventure ne se termine que si le joueur n'a plus de PV. |
| 🤖 **IA locale** | En mode infini, une IA qui tourne sur le PC (Ollama + `llama3.2:3b`) écrit le texte **et** les choix, en suivant le récit précédent. Sans internet, sans compte. |
| 🛟 **Repli automatique** | Si l'IA est éteinte, trop lente ou répond mal, le jeu utilise un générateur aléatoire. Le jeu ne plante jamais. |
| 🔀 **Choix à embranchements** | Chaque passage propose des boutons qui mènent à des suites différentes. |
| ❤️ **Points de vie** | Le joueur commence avec 10 PV. Certains passages en font perdre ou gagner. À 0 PV, c'est la fin. |
| 🎒 **Inventaire** | Certains passages donnent un objet (épée, torche, clé…). |
| 🔒 **Choix conditionnels** | Certains choix n'apparaissent que si le joueur possède l'objet nécessaire. |
| 🎲 **Combat aux dés** | Le jeu lance 2 dés à 6 faces. Si le total atteint la difficulté, c'est la victoire, sinon la défaite. Le résultat est affiché au joueur. |
| 🎨 **Style par univers** | Couleurs, police et boutons changent selon l'univers : parchemin, néon ou horreur. |
| ⌨️ **Effet machine à écrire** | Le texte apparaît lettre par lettre. |
| 💾 **Sauvegarde automatique** | La partie est sauvegardée à chaque passage, **y compris en mode infini** (les passages générés sont sauvegardés). Elle est effacée quand la partie est terminée. |
| ✅ **Vérification des histoires** | Au chargement, le jeu vérifie que tous les liens entre passages existent et signale les erreurs. |
| 🗺️ **Carte automatique** | Le jeu génère le schéma de l'histoire au format Mermaid. |

---

## 🚀 Installation et lancement

### Le jeu

1. Installer **[Godot 4.7](https://godotengine.org/download)** (version standard, pas besoin de la version .NET).
2. Cloner le dépôt :
   ```bash
   git clone https://github.com/thomassombrun/Code_Lab_Livre_dont_vous_etes_le_heros.git
   ```
3. Ouvrir Godot, cliquer sur **Importer**, puis choisir le fichier `project.godot` du dossier.
4. Appuyer sur **F5** (ou le bouton ▶️) pour lancer le jeu.

### L'IA locale (facultatif)

Le mode infini fonctionne sans IA, avec le générateur aléatoire. Pour avoir des textes écrits par l'IA :

1. Installer **[Ollama](https://ollama.com/download)**.
2. Télécharger le modèle une fois, dans un terminal :
   ```bash
   ollama pull llama3.2:3b
   ```
3. Laisser Ollama tourner (icône du lama près de l'horloge), puis lancer le jeu.

> 💡 Le modèle `llama3.2:3b` est assez léger pour une carte graphique de 4 Go (testé sur une GTX 1650). Le jeu le précharge dès le menu pour que la première réponse soit plus rapide.

---

## 🎮 Comment jouer

1. Au démarrage, choisir **📖 Mode histoire** ou **♾️ Mode infini**, puis un univers : **Médiéval**, **Cyberpunk** ou **Horreur**.
2. Lire le texte, puis cliquer sur un des choix proposés.
3. Surveiller ses **PV** et son **inventaire**, affichés en haut de l'écran.
4. Les choix marqués 🎲 lancent un **combat aux dés** : la chance décide de la suite.
5. En mode infini, le message « L'IA écrit la suite... » s'affiche pendant que l'IA prépare le passage suivant.
6. Le jeu sauvegarde tout seul : en relançant le jeu, cliquer sur **Continuer la partie** pour reprendre.
7. À la fin (bonne ou mauvaise), on peut **Rejouer** ou **Changer de thème**.

---

## 🏗️ Architecture du code

Le projet sépare clairement **les données** (histoires JSON, styles, lieux) et **le moteur** (le code qui les lit et les affiche).

```
📁 Code_Lab_Livre_dont_vous_etes_le_heros
├── project.godot            → configuration du projet Godot
├── jeu.tscn                 → la scène : un fond, une ligne de statut, le texte, une boîte de boutons
├── jeu.gd                   → tout le moteur du jeu
├── histoire_medieval.json   → histoire Médiéval
├── histoire_cyberpunk.json  → histoire Cyberpunk
├── histoire_horreur.json    → histoire Horreur
└── histoire.json            → premier prototype de test (7 passages)
```

### Les données dans `jeu.gd`

| Constante | Contenu |
|---|---|
| `THEMES` | Le nom de chaque univers et le chemin de son fichier JSON. |
| `LIEUX` | Des lieux par univers, pour le générateur aléatoire. |
| `TONS` | Le ton de chaque univers, donné à l'IA (« épique et mystérieux », « sombre et futuriste »…). |
| `STYLES` | Les couleurs et les polices de chaque univers. |

### Les fonctions principales

| Fonction | Rôle |
|---|---|
| `afficher_menu()` | Menu principal : mode histoire, mode infini, et « Continuer la partie » s'il existe une sauvegarde. |
| `afficher_histoires()` / `afficher_themes_infini()` | Sous-menus pour choisir l'univers. |
| `lancer_theme(chemin)` | Charge une histoire JSON, applique son style, la vérifie, génère sa carte et lance la partie. |
| `lancer_infini(nom_theme)` | Lance le mode infini : histoire vide, style de l'univers, nouvelle partie. |
| `charger_histoire(chemin)` | Lit un fichier JSON et le transforme en dictionnaire. Gère les erreurs (fichier absent ou JSON invalide). |
| `verifier_histoire()` | Vérifie que le passage de départ existe et que chaque choix mène à un passage qui existe. |
| `aller_a(suite)` | Change de passage. En mode infini, crée d'abord le passage s'il n'existe pas (avec l'IA). Puis applique ses effets, l'affiche et sauvegarde. |
| `appliquer_effets(p)` | Modifie les PV et ajoute un objet à l'inventaire si le passage le demande. |
| `afficher()` | Affiche le statut, le texte et crée un bouton par choix disponible. Gère les fins. |
| `lancer_combat(combat)` | Lance 2 dés (`randi_range(1, 6)`), affiche le résultat et va vers la victoire ou la défaite. |
| `generer_passage(ia)` | Fabrique un passage : texte et choix de l'IA s'ils sont valides, sinon un lieu au hasard. Ajoute parfois un danger ou un combat. |
| `nouvel_id()` | Donne un identifiant unique à chaque passage généré (`infini_1`, `infini_2`…). |
| `demander_ia(consigne)` | Envoie une requête HTTP à Ollama et renvoie sa réponse, ou `""` en cas d'échec. |
| `construire_consigne()` | Écrit la consigne (le *prompt*) donnée à l'IA. |
| `appliquer_style(nom)` | Crée un Thème Godot à partir de `STYLES` et l'applique à toute la scène. |
| `animer_texte()` | Effet machine à écrire avec un `Tween` sur `visible_ratio`. |
| `sauvegarder()` / `charger_partie()` | Écrit et relit la partie dans `user://sauvegarde.json`. |
| `generer_carte()` | Écrit la carte de l'histoire au format Mermaid dans la console. |

### Comment fonctionne un tour de jeu

```mermaid
graph LR
  A[Clic sur un choix] --> B["aller_a(suite)"]
  B --> C{Le passage existe ?}
  C -- oui --> E["appliquer_effets()"]
  C -- non, mode infini --> D["IA ou générateur<br/>generer_passage()"]
  D --> E
  E --> F["afficher()"]
  F --> G["sauvegarder()"]
  F --> H[Nouveaux boutons]
  H --> A
```

---

## 📝 Format des histoires (JSON)

Une histoire est un dictionnaire de **passages**. Chaque passage a un identifiant unique (par exemple `"foret"`).
Le jeu commence toujours au passage `"debut"`.

```json
{
  "forge": {
    "texte": "Le forgeron te tend une épée.",
    "objet": "epee",
    "choix": [
      { "libelle": "Prendre la grand-route", "suite": "carrefour" }
    ]
  },
  "foret": {
    "texte": "Une meute de loups t'encercle en grognant.",
    "pv": -1,
    "choix": [
      { "libelle": "Dégainer ton épée et combattre", "suite": "loups_vaincus", "condition": "epee" },
      { "libelle": "Affronter le loup", "combat": { "difficulte": 8, "victoire": "loups_vaincus", "defaite": "loups_fuite" } },
      { "libelle": "Fuir à toutes jambes", "suite": "loups_fuite" }
    ]
  }
}
```

| Clé | Obligatoire | Rôle |
|---|:---:|---|
| `texte` | ✅ | Le texte affiché au joueur. |
| `choix` | ✅ | La liste des choix. Une liste vide `[]` signifie une **fin**. |
| `pv` | | Points de vie gagnés (positif) ou perdus (négatif) en arrivant sur le passage. |
| `objet` | | Objet ajouté à l'inventaire. |

Chaque **choix** contient un `libelle` (le texte du bouton) et soit :
- une `suite` : l'identifiant du passage suivant ;
- un `combat` : une `difficulte` (de 2 à 12), un passage de `victoire` et un passage de `defaite`.

Un choix peut aussi avoir une `condition` : il n'apparaît que si l'objet est dans l'inventaire.

---

## ♾️ Le mode infini et l'IA locale

### L'idée : générer à la demande

En mode infini, l'histoire commence **vide**. Quand le joueur clique sur un choix qui mène à un passage qui n'existe pas encore, `aller_a()` le crée, puis le range dans le dictionnaire `histoire`.
Un passage généré a **exactement le même format** qu'un passage JSON : tout le reste du moteur (affichage, PV, combat, sauvegarde) fonctionne sans changement.

### Ce que fait l'IA

1. `construire_consigne()` prépare la consigne : rôle de maître du jeu, univers et ton, PV et inventaire du joueur, **texte du passage précédent** (pour que le récit se suive), et le format de réponse attendu.
2. `demander_ia()` l'envoie à Ollama (`http://localhost:11434/api/generate`) avec un `HTTPRequest`, et attend la réponse avec `await`, sans bloquer le jeu.
3. L'IA répond en JSON :
   ```json
   { "texte": "La porte grince derrière toi...", "choix": ["Explorer la salle", "Tenter de sortir"] }
   ```
4. `generer_passage()` **vérifie** cette réponse avant de l'utiliser. Si elle est invalide, il prend un lieu au hasard dans `LIEUX`, avec les choix « Aller à gauche / Aller à droite ».
5. Le hasard ajoute ensuite parfois un **danger** (30 %, de 1 à 3 PV perdus) ou un **combat aux dés** (30 %).

### Les réglages importants

| Réglage | Pourquoi |
|---|---|
| `"format": "json"` | Force Ollama à répondre en JSON valide. |
| `"num_predict": 250` | Limite la longueur de la réponse. |
| `"keep_alive": "30m"` | Garde le modèle en mémoire 30 minutes pour des réponses rapides. |
| `timeout = 60` | Au-delà de 60 secondes, on abandonne et on passe au générateur. |
| Préchargement dans `_ready()` | Le modèle se charge pendant que le joueur est dans le menu. |

---

## 🎨 Styles visuels par univers

| Univers | Ambiance |
|---|---|
| Menu | Bleu nuit neutre. |
| Médiéval | Fond bois sombre, texte sur un **parchemin**, bordures dorées, police Georgia. |
| Cyberpunk | Fond presque noir, texte **cyan**, bordures **rose néon**, police Consolas. |
| Horreur | Noir profond, texte gris pâle, bordures **rouge sang**, police Garamond. |

`appliquer_style(nom)` crée un **Thème Godot** dans le code à partir de la constante `STYLES` : police, carte autour du texte (`StyleBoxFlat`), boutons normal / survolé / appuyé.
Le thème est appliqué au nœud racine et **hérité** par tous ses enfants, même les boutons créés plus tard. Le style est aussi restauré au chargement d'une sauvegarde.

---

## 🗺️ Carte de l'histoire (Mermaid)

Au lancement d'une histoire, `generer_carte()` écrit dans la console Godot (onglet **Sortie**) le schéma complet de l'histoire.
Il suffit de le copier sur **[mermaid.live](https://mermaid.live)** pour le voir. GitHub sait aussi l'afficher directement.

Voici le début de l'histoire **Médiéval** (flèches pleines = choix, pointillés = combat) :

```mermaid
graph TD
  debut --> forge
  debut --> taverne
  debut --> carrefour
  forge --> taverne
  forge --> carrefour
  taverne --> barde
  taverne --> des_mercenaire
  taverne --> carrefour
  carrefour --> foret
  carrefour --> marais
  carrefour --> montagne
  foret --> loups_vaincus
  foret --> arbre_refuge
  foret -.->|victoire| loups_vaincus
  foret -.->|défaite| loups_fuite
  foret --> loups_fuite
  loups_vaincus --> ermite
  arbre_refuge --> ermite
  loups_fuite --> ermite
```

---

## 🧠 Difficultés rencontrées et ce que j'ai appris

Je débutais en Godot et en Git. Voici les problèmes qui m'ont le plus appris.

- **Les tabulations.** En copiant du code, j'ai souvent eu des erreurs comme « Expected statement » ou des problèmes d'indentation. En GDScript, comme en Python, ce sont les tabulations qui définissent les blocs : une de trop ou de moins, et le code ne marche plus. Maintenant je vérifie toujours le niveau de chaque ligne.
- **Un lien cassé.** En ajoutant le combat, j'ai écrit `loup_vaincu` au lieu de `loups_vaincus`. Le jeu plantait au clic. Ma fonction `verifier_histoire()` affichait déjà l'erreur au chargement : j'ai compris l'intérêt de vérifier ses données avant de jouer.
- **Une liste ou un dictionnaire ?** Quand j'ai rangé les lieux par univers, j'ai gardé `LIEUX.pick_random()`. Erreur : `pick_random()` marche sur une liste, pas sur un dictionnaire. Il fallait d'abord choisir la liste du thème : `LIEUX[theme_infini].pick_random()`.
- **L'écran qui ne réagit plus.** Avec `await`, le jeu attendait la réponse de l'IA sans rien afficher, et j'ai cru que rien ne se lançait. J'ai découvert la programmation asynchrone, et ajouté un message « L'IA écrit la suite... ».
- **Déboguer avec `print()`.** La réponse de l'IA était vide. En affichant le code de résultat, j'ai vu `13`, c'est-à-dire un délai dépassé : le modèle mettait trop de temps à se charger. J'ai allongé le délai, gardé le modèle en mémoire (`keep_alive`) et préchargé l'IA dès le menu.
- **Choisir le bon modèle d'IA.** `qwen3:4b` réfléchissait en anglais avant de répondre et écrivait des textes trop longs. `llama3.2:3b` répond directement, en français, et tient sur ma carte graphique de 4 Go. J'ai aussi appris qu'il ne faut jamais faire confiance aveuglément à une IA : sa réponse est vérifiée, et le hasard prend le relais si elle se trompe.
- **Git et GitHub Desktop.** Je n'en avais jamais utilisé. J'ai pris l'habitude de faire un commit après chaque fonctionnalité qui marche, pour pouvoir revenir en arrière et montrer l'évolution du projet.

---

## 🔮 Pistes d'amélioration

- 🧠 Donner à l'IA la mémoire de **plusieurs** passages précédents, pour un récit encore plus cohérent.
- 🎒 Laisser l'IA donner des **objets** et proposer des choix conditionnels en mode infini.
- 🔊 Ajouter des sons et une musique pour chaque univers.
- 📊 Afficher la carte de l'histoire directement dans le jeu, avec les passages déjà visités.
- 🏆 Compter les fins découvertes et le record de passages en mode infini.

---

*Projet réalisé par Thomas SOMBRUN dans le cadre du Code Lab.*
