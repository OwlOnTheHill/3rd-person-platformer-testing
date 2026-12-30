extends Area3D

@onready var terminal_camera = $"../TerminalCamera"
@onready var viewport = $"../Viewport"   
@onready var screen_mesh = $"../HologramScreen" 

#Page References
@onready var access_page: Control = $"../Viewport/ScreenUI/AccessPage"
@onready var tabs_page: Control = $"../Viewport/ScreenUI/TabsPage"
@onready var worlds_page: Control = $"../Viewport/ScreenUI/WorldsPage"

@export var prompt_message = "Access Terminal"

var player: CharacterBody3D
var is_active = false

func _ready():
	# 1. Get the material from the screen mesh
	# (We assume the material is in the 'Surface Material Override' slot, which is index 0)
	var material = screen_mesh.get_surface_override_material(0)
	
	# 2. Assign the viewport texture manually
	# This avoids the "Parameter material is null" crash because the node is guaranteed to exist now
	if material:
		material.albedo_texture = viewport.get_texture()
	
	_show_page(access_page)

func _show_page(page_to_show: Control):
	access_page.visible = (page_to_show == access_page)
	tabs_page.visible = (page_to_show == tabs_page)
	worlds_page.visible = (page_to_show == worlds_page)

func interact():
	if is_active:
		return 
		
	player = get_tree().get_first_node_in_group("Player")
	if not player: return
	
	is_active = true
	player.toggle_interaction_mode(true)
	terminal_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event):
	if not is_active:
		return

	if event.is_action_pressed("exit_interaction"):
		exit_terminal()
		return
		
	if event is InputEventMouse:
		viewport.push_input(event)

func exit_terminal():
	is_active = false
	_show_page(access_page)
	if player:
		player.toggle_interaction_mode(false)
		player.camera.make_current()
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

#Button Signals
func _on_access_button_pressed():
	_show_page(tabs_page)

func _on_worlds_button_pressed():
	_show_page(worlds_page)

func _on_back_button_pressed():
	_show_page(tabs_page)

func _on_exit_button_pressed():
	exit_terminal()

func _on_world_1_button_pressed():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#get_tree().change_scene_to_file("res://Scenes/Levels/your_test_scene.tscn")
