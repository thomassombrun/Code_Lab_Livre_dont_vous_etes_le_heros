extends Control

@onready var fond = $Fond
@onready var statut = $VBoxContainer/Statut
@onready var texte = $VBoxContainer/Texte
@onready var boite_choix = $VBoxContainer/Choix

const THEMES = {
	"Médiéval": "res://histoire_medieval.json",
	"Cyberpunk": "res://histoire_cyberpunk.json",
	"Horreur": "res://histoire_horreur.json",
}

const VITESSE_TEXTE = 40
const DEPART = "debut"
const PV_MAX = 10
const SAUVEGARDE = "user://sauvegarde.json"
const LIEUX = {
	"Médiéval": [
		"Tu entres dans une caverne humide.",
		"Tu arrives devant un château en ruine.",
		"Tu traverses un village abandonné.",
		"Tu découvres une clairière silencieuse.",
	],
	"Cyberpunk": [
		"Tu entres dans une ruelle éclairée de néons.",
		"Tu arrives dans un hangar plein de drones éteints.",
		"Tu traverses un marché noir bondé.",
		"Tu découvres un serveur abandonné qui clignote encore.",
	],
	"Horreur": [
		"Tu entres dans une cave qui sent la terre mouillée.",
		"Tu arrives dans un couloir d'hôpital désert.",
		"Tu traverses un cimetière couvert de brume.",
		"Tu découvres une chambre d'enfant aux jouets cassés.",
	],
}
const TONS = {
	"Médiéval": "épique et mystérieux, avec chevaliers, sorciers et créatures",
	"Cyberpunk": "sombre et futuriste, avec néons, hackers, implants et mégacorporations",
	"Horreur": "angoissant et oppressant, avec bruits étranges, ombres et présences inquiétantes",
}

# Style visuel de chaque univers (couleurs en hexadécimal + polices installées sur Windows).
# "Menu" est le style neutre des menus.
const STYLES = {
	"Menu": {
		"fond": "1a1a24", "carte": "24243a", "texte": "e8e6e3", "accent": "8f8fd6",
		"bouton": "2e2e4a", "bouton_survol": "3d3d63", "texte_bouton": "e8e6e3",
		"polices": ["Segoe UI", "Arial"],
	},
	"Médiéval": {
		"fond": "2b1d12", "carte": "f1e3c4", "texte": "3b2a1a", "accent": "c9a227",
		"bouton": "5a3e22", "bouton_survol": "7a5530", "texte_bouton": "f6ead0",
		"polices": ["Georgia", "Palatino Linotype", "Times New Roman"],
	},
	"Cyberpunk": {
		"fond": "07070f", "carte": "10102a", "texte": "7df9ff", "accent": "ff2fd6",
		"bouton": "1a1036", "bouton_survol": "2c1a5c", "texte_bouton": "ff8ef0",
		"polices": ["Consolas", "Courier New"],
	},
	"Horreur": {
		"fond": "050505", "carte": "120c0c", "texte": "c9bfb5", "accent": "8b1414",
		"bouton": "1c0b0b", "bouton_survol": "3a1010", "texte_bouton": "d9cfc5",
		"polices": ["Garamond", "Georgia", "Times New Roman"],
	},
}

var message_des = ""
var animation_texte: Tween
var histoire = {}
var passage = DEPART
var pv = PV_MAX
var inventaire = []
var chemin_histoire = ""
var theme_infini = ""
var compteur_infini = 0

func animer_texte():
	if animation_texte:
		animation_texte.kill()
	texte.visible_ratio = 0.0
	var duree = texte.text.length() / float(VITESSE_TEXTE)
	animation_texte = create_tween()
	animation_texte.tween_property(texte, "visible_ratio", 1.0, duree)
	
func _ready():
	afficher_menu()
	demander_ia("Bonjour")

func afficher_menu():
	appliquer_style("Menu")
	statut.text = ""
	texte.text = "Choisis ton mode de jeu :"
	animer_texte()
	for bouton in boite_choix.get_children():
		bouton.queue_free()
	ajouter_bouton("📖 Mode histoire", afficher_histoires)
	ajouter_bouton("♾️ Mode infini", afficher_themes_infini)
	if FileAccess.file_exists(SAUVEGARDE):
		ajouter_bouton("Continuer la partie", charger_partie)
		
func afficher_histoires():
	texte.text = "Choisis ton histoire :"
	animer_texte()
	for bouton in boite_choix.get_children():
		bouton.queue_free()
	for nom in THEMES:
		ajouter_bouton(nom, lancer_theme.bind(THEMES[nom]))
	ajouter_bouton("⬅ Retour", afficher_menu)
	
func afficher_themes_infini():
	texte.text = "Mode infini : choisis ton univers :"
	animer_texte()
	for bouton in boite_choix.get_children():
		bouton.queue_free()
	for nom in THEMES:
		ajouter_bouton(nom, lancer_infini.bind(nom))
	ajouter_bouton("⬅ Retour", afficher_menu)

func lancer_infini(nom_theme):
	appliquer_style(nom_theme)
	theme_infini = nom_theme
	compteur_infini = 0
	histoire = {}
	texte.text = "L'IA prépare ton aventure..."
	nouvelle_partie()

func lancer_theme(chemin):
	histoire = charger_histoire(chemin)
	chemin_histoire = chemin
	theme_infini = ""
	if histoire.is_empty():
		texte.text = "Erreur : impossible de charger " + chemin
		return
	appliquer_style(THEMES.find_key(chemin))
	verifier_histoire()
	generer_carte()
	nouvelle_partie()

func charger_histoire(chemin):
	var fichier = FileAccess.open(chemin, FileAccess.READ)
	if fichier == null:
		push_error("Fichier introuvable : " + chemin)
		return {}
	var donnees = JSON.parse_string(fichier.get_as_text())
	if donnees == null:
		push_error("JSON invalide dans " + chemin)
		return {}
	return donnees

func verifier_histoire():
	if not histoire.has(DEPART):
		push_error("Passage de départ manquant : " + DEPART)
	for id in histoire:
		for c in histoire[id]["choix"]:
			var cibles = []
			if c.has("combat"):
				cibles = [c["combat"]["victoire"], c["combat"]["defaite"]]
			else:
				cibles = [c["suite"]]
			for cible in cibles:
				if not histoire.has(cible):
					push_error("Lien cassé : '" + id + "' mène à '" + cible + "' qui n'existe pas")

func nouvelle_partie():
	pv = PV_MAX
	inventaire = []
	aller_a(DEPART)

func aller_a(suite):
	if not histoire.has(suite):
		var ia = null
		if theme_infini != "":
			texte.text = "L'IA écrit la suite..."
			for bouton in boite_choix.get_children():
				bouton.queue_free()
			var reponse = await demander_ia(construire_consigne())
			if reponse != "":
				ia = JSON.parse_string(reponse)
		histoire[suite] = generer_passage(ia)
	passage = suite
	appliquer_effets(histoire[passage])
	afficher()
	sauvegarder()

func appliquer_effets(p):
	if p.has("pv"):
		pv += int(p["pv"])
	if p.has("objet") and not inventaire.has(p["objet"]):
		inventaire.append(p["objet"])
	
func afficher():
	var p = histoire[passage]
	statut.text = "PV : " + str(pv) + " / " + str(PV_MAX) + "   Inventaire : " + str(inventaire)
	texte.text = p["texte"]
	if message_des != "":
		texte.text = message_des + "\n\n" + texte.text
	message_des = ""
	animer_texte()
	for bouton in boite_choix.get_children():
		bouton.queue_free()

	if pv <= 0:
		texte.text += "\n\nTu n'as plus de forces... FIN (mauvaise)"
		animer_texte()
		ajouter_bouton("Rejouer", nouvelle_partie)
		ajouter_bouton("Changer de thème", afficher_menu)
		return

	if p["choix"].is_empty():
		ajouter_bouton("Rejouer", nouvelle_partie)
		ajouter_bouton("Changer de thème", afficher_menu)
		return

	for c in p["choix"]:
		if c.has("condition") and not inventaire.has(c["condition"]):
			continue
		if c.has("combat"):
			ajouter_bouton("🎲 " + c["libelle"], lancer_combat.bind(c["combat"]))
		else:
			ajouter_bouton(c["libelle"], aller_a.bind(c["suite"]))
	
func ajouter_bouton(libelle, action):
	var bouton = Button.new()
	bouton.text = libelle
	bouton.pressed.connect(action)
	boite_choix.add_child(bouton)
	
func lancer_combat(combat):
	var de1 = randi_range(1, 6)
	var de2 = randi_range(1, 6)
	var total = de1 + de2
	var besoin = int(combat["difficulte"])
	message_des = "🎲 " + str(de1) + " + " + str(de2) + " = " + str(total) + " (il fallait " + str(besoin) + ")"
	if total >= besoin:
		aller_a(combat["victoire"])
	else:
		aller_a(combat["defaite"])

func sauvegarder():
	if pv <= 0 or histoire[passage]["choix"].is_empty():
		DirAccess.remove_absolute(SAUVEGARDE)
		return
	var donnees = {
		"chemin": chemin_histoire,
		"passage": passage,
		"pv": pv,
		"inventaire": inventaire,
		"theme_infini": theme_infini,
		"compteur": compteur_infini,
		"histoire": histoire,
	}
	var fichier = FileAccess.open(SAUVEGARDE, FileAccess.WRITE)
	fichier.store_string(JSON.stringify(donnees))
	
func charger_partie():
	var donnees = charger_histoire(SAUVEGARDE)
	if donnees.is_empty():
		return
	chemin_histoire = donnees["chemin"]
	theme_infini = donnees.get("theme_infini", "")
	compteur_infini = int(donnees.get("compteur", 0))
	if theme_infini != "":
		histoire = donnees["histoire"]
		appliquer_style(theme_infini)
	else:
		histoire = charger_histoire(chemin_histoire)
		appliquer_style(THEMES.find_key(chemin_histoire))
	pv = int(donnees["pv"])
	inventaire = donnees["inventaire"]
	passage = donnees["passage"]
	afficher()

func generer_carte():
	var carte = "graph TD\n"
	for id in histoire:
		for c in histoire[id]["choix"]:
			if c.has("suite"):
				carte += "  " + id + " --> " + c["suite"] + "\n"
			elif c.has("combat"):
				carte += "  " + id + " -.->|victoire| " + c["combat"]["victoire"] + "\n"
				carte += "  " + id + " -.->|défaite| " + c["combat"]["defaite"] + "\n"
	print(carte)
	
func generer_passage(ia = null):
	var p = {}
	var libelles = ["Aller à gauche", "Aller à droite"]
	if ia is Dictionary and ia.has("texte") and ia.has("choix") and ia["choix"] is Array and ia["choix"].size() >= 2:
		p["texte"] = str(ia["texte"])
		libelles = [str(ia["choix"][0]), str(ia["choix"][1])]
	else:
		p["texte"] = LIEUX[theme_infini].pick_random()
	if randi_range(1, 10) <= 3:
		var degats = randi_range(1, 3)
		p["pv"] = -degats
		p["texte"] += "\n\nUn danger te surprend : tu perds " + str(degats) + " PV."
	
	p["choix"] = []
	for libelle in libelles:
		p["choix"].append({"libelle": libelle, "suite": nouvel_id()})
	if randi_range(1, 10) <= 3:
		var defaite = nouvel_id()
		histoire[defaite] = {
			"texte": "Ton adversaire est trop fort. Tu t'enfuis, blessé.",
			"pv": -3,
			"choix": [{"libelle": "Reprendre la route", "suite": nouvel_id()}],
		}
		var combat = {"difficulte": randi_range(6, 9), "victoire": nouvel_id(), "defaite": defaite}
		p["choix"].append({"libelle": "Affronter un ennemi", "combat": combat})
	return p
	
func nouvel_id():
	compteur_infini += 1
	return "infini_" + str(compteur_infini)

func demander_ia(consigne):
	var requete = HTTPRequest.new()
	add_child(requete)
	requete.timeout = 60
	var corps = {
		"model": "llama3.2:3b",
		"prompt": consigne,
		"stream": false,
		"options": {"num_predict": 250},
		"format": "json",
		"keep_alive": "30m",
	}
	requete.request("http://localhost:11434/api/generate", ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(corps))
	var resultat = await requete.request_completed
	requete.queue_free()
	if resultat[0] != HTTPRequest.RESULT_SUCCESS or resultat[1] != 200:
		return ""
	var reponse = JSON.parse_string(resultat[3].get_string_from_utf8())
	if reponse == null:
		return ""
	return reponse["response"]

func construire_consigne():
	var consigne = "Tu es le maître du jeu d'un livre dont vous êtes le héros. "
	consigne += "Univers : " + theme_infini + ", ton " + TONS[theme_infini] + ". "
	consigne += "Le joueur a " + str(pv) + " PV et porte : " + str(inventaire) + ". "
	if histoire.has(passage):
		consigne += "Passage précédent : " + histoire[passage]["texte"] + " "
	consigne += "Écris la suite en français, à la deuxième personne, au présent, en 3 phrases maximum, avec des détails sensoriels. Termine sur une tension. "
	consigne += "Propose ensuite 2 choix courts pour le joueur, en rapport direct avec ce texte. "
	consigne += 'Réponds uniquement avec ce JSON : {"texte": "...", "choix": ["choix 1", "choix 2"]}'
	return consigne

# Crée un Thème Godot à partir des couleurs de STYLES et l'applique à toute la scène.
# Le thème est hérité par tous les enfants, même les boutons créés plus tard.
func appliquer_style(nom):
	if not STYLES.has(nom):
		nom = "Menu"
	var s = STYLES[nom]
	var t = Theme.new()

	# Police et taille du texte
	var police = SystemFont.new()
	police.font_names = s["polices"]
	t.default_font = police
	t.default_font_size = 20

	# Fond de l'écran
	fond.color = Color(s["fond"])

	# Texte de l'histoire : une "carte" avec bordure et marges intérieures
	t.set_color("font_color", "Label", Color(s["texte"]))
	t.set_stylebox("normal", "Label", creer_boite(s["carte"], s["accent"], 24))

	# Boutons : normal, survolé, appuyé
	t.set_stylebox("normal", "Button", creer_boite(s["bouton"], s["accent"], 10))
	t.set_stylebox("hover", "Button", creer_boite(s["bouton_survol"], s["accent"], 10))
	t.set_stylebox("pressed", "Button", creer_boite(s["accent"], s["accent"], 10))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for etat in ["font_color", "font_hover_color", "font_focus_color"]:
		t.set_color(etat, "Button", Color(s["texte_bouton"]))
	t.set_color("font_pressed_color", "Button", Color(s["fond"]))

	# Espace entre les éléments
	t.set_constant("separation", "VBoxContainer", 12)

	theme = t

	# La ligne de statut (PV, inventaire) reste sans cadre, couleur d'accent
	statut.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	statut.add_theme_color_override("font_color", Color(s["accent"]))

# Fabrique un rectangle aux coins arrondis (StyleBoxFlat).
func creer_boite(couleur, bordure, marge):
	var boite = StyleBoxFlat.new()
	boite.bg_color = Color(couleur)
	boite.border_color = Color(bordure)
	boite.set_border_width_all(2)
	boite.set_corner_radius_all(8)
	boite.set_content_margin_all(marge)
	return boite
