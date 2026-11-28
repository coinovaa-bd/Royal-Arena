extends Node3D

const PLAYER_SCENE = preload("res://scenes/player.tscn")
const PORT := 8910
const MAX_PLAYERS := 50

var peer: ENetMultiplayerPeer
var players: Dictionary = {}
var local_player: CharacterBody3D

@onready var host_ip_input: LineEdit = $UI/Panel/HostIPInput

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		spawn_player.rpc_id(id, id)
		for pid in players:
			spawn_player.rpc_id(id, pid)

func _on_peer_disconnected(id: int) -> void:
	if players.has(id):
		players[id].queue_free()
		players.erase(id)

func _on_connected_to_server() -> void:
	pass

func _on_server_disconnected() -> void:
	pass

func _on_host_pressed() -> void:
	peer = ENetMultiplayerPeer.new()
	var err = peer.create_server(PORT, MAX_PLAYERS)
	if err != OK:
		return
	multiplayer.multiplayer_peer = peer
	$UI/Panel.visible = false
	spawn_player(multiplayer.get_unique_id())

func _on_join_pressed() -> void:
	peer = ENetMultiplayerPeer.new()
	var ip = host_ip_input.text.strip_edges()
	if ip == "":
		ip = "127.0.0.1"
	var err = peer.create_client(ip, PORT)
	if err != OK:
		return
	multiplayer.multiplayer_peer = peer
	$UI/Panel.visible = false

@rpc("any_peer", "call_local")
func spawn_player(id: int) -> void:
	var p = PLAYER_SCENE.instantiate()
	p.name = str(id)
	p.set_multiplayer_authority(id)
	add_child(p)
	players[id] = p
	if id == multiplayer.get_unique_id():
		local_player = p
