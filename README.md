# 📖 Livre dont vous êtes le héros

Un jeu d'aventure textuel réalisé avec **Godot 4.7** en **GDScript**, dans le cadre du **Code Lab**.

Le joueur lit un passage de l'histoire, puis fait un choix qui change la suite.
Il gère ses **points de vie**, ramasse des **objets**, affronte des ennemis aux **dés**
et peut **reprendre sa partie** plus tard.
Trois univers au choix : **Médiéval**, **Cyberpunk** et **Horreur**.

Toutes les histoires sont écrites dans des fichiers **JSON** : on peut créer une nouvelle aventure sans toucher au code.

---

## 📑 Sommaire

1. [Captures d'écran](#-captures-décran)
2. [Fonctionnalités](#-fonctionnalités)
3. [Installation et lancement](#-installation-et-lancement)
4. [Comment jouer](#-comment-jouer)
5. [Architecture du code](#-architecture-du-code)
6. [Format des histoires (JSON)](#-format-des-histoires-json)
7. [Carte de l'histoire (Mermaid)](#-carte-de-lhistoire-mermaid)
8. [Difficultés rencontrées et ce que j'ai appris](#-difficultés-rencontrées-et-ce-que-jai-appris)
9. [Pistes d'amélioration](#-pistes-damélioration)

---

## 📸 Captures d'écran

<!-- À COMPLÉTER : mettre les captures dans un dossier "images" à la racine du projet, avec exactement ces noms. -->

| Menu des thèmes | Un passage de l'histoire | Combat aux dés |
|:---:|:---:|:---:|
| ![Menu](images/menu.png) | ![Passage](images/passage.png) | ![Combat](images/combat.png) |

---

## ✨ Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| 🌍 **3 univers** | Médiéval (45 passages), Cyberpunk (43 passages) et Horreur (40 passages), avec plusieurs fins chacun. |
| 🔀 **Choix à embranchements** | Chaque passage propose des boutons qui mènent à des suites différentes. |
| ❤️ **Points de vie** | Le joueur commence avec 10 PV. Certains passages en font perdre ou gagner. À 0 PV, c'est la fin. |
| 🎒 **Inventaire** | Certains passages donnent un objet (épée, torche, clé…). |
| 🔒 **Choix conditionnels** | Certains choix n'apparaissent que si le joueur possède l'objet nécessaire. |
| 🎲 **Combat aux dés** | Le jeu lance 2 dés à 6 faces. Si le total atteint la difficulté, c'est la victoire, sinon la défaite. Le résultat est affiché au joueur. |
| ⌨️ **Effet machine à écrire** | Le texte apparaît lettre par lettre. |
| 💾 **Sauvegarde automatique** | La partie est sauvegardée à chaque passage. Un bouton « Continuer la partie » permet de la reprendre. La sauvegarde est effacée quand la partie est terminée. |
| ✅ **Vérification des histoires** | Au chargement, le jeu vérifie que tous les liens entre passages existent et signale les erreurs. |
| 🗺️ **Carte automatique** | Le jeu génère le schéma de l'histoire au format Mermaid. |

---

## 🚀 Installation et lancement

1. Installer **[Godot 4.7](https://godotengine.org/download)** (version standard, pas besoin de la version .NET).
2. Cloner le dépôt :
   ```bash
   git clone https://github.com/thomassombrun/Code_Lab_Livre_dont_vous_etes_le_heros.git
   ```
3. Ouvrir Godot, cliquer sur **Importer**, puis choisir le fichier `project.godot` du dossier.
4. Appuyer sur **F5** (ou le bouton ▶️) pour lancer le jeu.

---

## 🎮 Comment jouer

1. Au démarrage, choisir un univers : **Médiéval**, **Cyberpunk** ou **Horreur**.
2. Lire le texte, puis cliquer sur un des choix proposés.
3. Surveiller ses **PV** et son **inventaire**, affichés en haut de l'écran.
4. Les choix marqués 🎲 lancent un **combat aux dés** : la chance décide de la suite.
5. Le jeu sauvegarde tout seul : en relançant le jeu, cliquer sur **Continuer la partie** pour reprendre.
6. À la fin de l'histoire (bonne ou mauvaise), on peut **Rejouer** ou **Changer de thème**.

---

## 🏗️ Architecture du code

Le projet sépare clairement **les données** (les histoires en JSON) et **le moteur** (le code qui les lit et les affiche).

```
📁 Code_Lab_Livre_dont_vous_etes_le_heros
├── project.godot            → configuration du projet Godot
├── jeu.tscn                 → la scène : un texte de statut, un texte d'histoire, une boîte de boutons
├── jeu.gd                   → tout le moteur du jeu
├── histoire_medieval.json   → histoire Médiéval
├── histoire_cyberpunk.json  → histoire Cyberpunk
├── histoire_horreur.json    → histoire Horreur
└── histoire.json            → premier prototype de test (7 passages)
```

### Les fonctions principales de `jeu.gd`

| Fonction | Rôle |
|---|---|
| `afficher_menu()` | Affiche le menu des thèmes, et le bouton « Continuer la partie » s'il existe une sauvegarde. |
| `lancer_theme(chemin)` | Charge l'histoire choisie, la vérifie, génère sa carte et lance une nouvelle partie. |
| `charger_histoire(chemin)` | Lit un fichier JSON et le transforme en dictionnaire. Gère les erreurs (fichier absent ou JSON invalide). |
| `verifier_histoire()` | Vérifie que le passage de départ existe et que chaque choix mène à un passage qui existe. |
| `aller_a(suite)` | Change de passage, applique ses effets, l'affiche et sauvegarde. |
| `appliquer_effets(p)` | Modifie les PV et ajoute un objet à l'inventaire si le passage le demande. |
| `afficher()` | Affiche le statut, le texte et crée un bouton par choix disponible. Gère les fins. |
| `lancer_combat(combat)` | Lance 2 dés (`randi_range(1, 6)`), compare le total à la difficulté et va vers la victoire ou la défaite. |
| `animer_texte()` | Effet machine à écrire avec un `Tween` sur `visible_ratio`. |
| `sauvegarder()` / `charger_partie()` | Écrit et relit la partie dans `user://sauvegarde.json`. |
| `generer_carte()` | Écrit la carte de l'histoire au format Mermaid dans la console. |

### Comment fonctionne un tour de jeu

```mermaid
graph LR
  A[Clic sur un choix] --> B["aller_a(suite)"]
  B --> C["appliquer_effets()"]
  C --> D["afficher()"]
  D --> E["sauvegarder()"]
  D --> F[Nouveaux boutons]
  F --> A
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

## 🗺️ Carte de l'histoire (Mermaid)

Au lancement d'un thème, `generer_carte()` écrit dans la console Godot (onglet **Sortie**) le schéma complet de l'histoire.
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

<!-- À PERSONNALISER : réécris ces points avec tes propres mots et ton vécu. -->

- **Séparer les données du code** : au début, l'histoire était écrite dans le script. La mettre dans des fichiers JSON permet d'ajouter des univers sans modifier le moteur.
- **Les liens cassés** : en ajoutant le combat, j'ai écrit le nom d'un passage qui n'existait pas, ce qui faisait planter le jeu. La fonction `verifier_histoire()` a permis de repérer l'erreur dès le chargement.
- **L'indentation en GDScript** : comme en Python, les tabulations définissent les blocs. Une tabulation en trop suffit à provoquer une erreur.
- **La sauvegarde** : utiliser `user://` au lieu de `res://`, reconvertir les nombres avec `int()` (le JSON les lit en décimaux), et appeler `afficher()` au lieu de `aller_a()` pour ne pas appliquer deux fois les effets d'un passage.
- **Git et GitHub** : faire des commits réguliers avec GitHub Desktop pour garder un historique du projet.

---

## 🔮 Pistes d'amélioration

- ♾️ **Mode infini** : générer des passages aléatoirement pour une aventure sans fin (les histoires JSON restent disponibles).
- 🎨 Ajouter des images et des sons pour chaque univers.
- 📊 Afficher la carte de l'histoire directement dans le jeu, avec les passages déjà visités.
- 🏆 Compter les fins découvertes par le joueur.

---

*Projet réalisé par Thomas dans le cadre du Code Lab.*
