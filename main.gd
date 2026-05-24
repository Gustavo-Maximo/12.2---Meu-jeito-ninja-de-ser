extends Control

@onready var input_id = $VBoxContainer/HBoxContainer/InputID
@onready var btn_buscar = $VBoxContainer/HBoxContainer/BtnBuscar
@onready var label_id = $VBoxContainer/LabelID
@onready var label_nome = $VBoxContainer/LabelNome
@onready var label_pai = $VBoxContainer/LabelPai
@onready var label_mae = $VBoxContainer/LabelMae
@onready var vbox_jutsus = $VBoxContainer/ScrollContainer/VBoxJutsus
@onready var http_request = $HTTPRequest

func _ready():
	btn_buscar.pressed.connect(_on_buscar_pressed)
	http_request.request_completed.connect(_on_request_completed)

func _on_buscar_pressed():
	var id_personagem = input_id.text.strip_edges()
	if id_personagem == "":
		return
	var url = "https://dattebayo-api.onrender.com/characters/" + id_personagem
	print("Buscando:", url)
	http_request.request(url)

func _on_request_completed(result, response_code, headers, body):
	print("Código HTTP:", response_code)
	var texto = body.get_string_from_utf8()

	if texto == "":
		print("Resposta vazia")
		return

	var data = JSON.parse_string(texto)
	if typeof(data) != TYPE_DICTIONARY:
		print("Erro ao interpretar JSON")
		return

	# ID vem como float, converte para int antes
	label_id.text = "ID do Personagem: " + str(int(data.get("id", 0)))
	label_nome.text = "Nome: " + str(data.get("name", "Desconhecido"))

	var family = data.get("family", {})
	if typeof(family) != TYPE_DICTIONARY:
		family = {}
	label_pai.text = "Pai: " + str(family.get("father", "Desconhecido"))
	label_mae.text = "Mãe: " + str(family.get("mother", "Desconhecido"))

	# Limpa jutsus antigos
	for child in vbox_jutsus.get_children():
		child.queue_free()

	# Adiciona novos jutsus
	var jutsus = data.get("jutsu", [])
	if typeof(jutsus) == TYPE_ARRAY:
		for jutsu in jutsus:
			var lbl = Label.new()
			lbl.text = "- " + str(jutsu)
			vbox_jutsus.add_child(lbl)
