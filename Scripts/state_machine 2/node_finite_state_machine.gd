class_name NodeFiniteStateMachine
extends Node

@export var initial_node_state : NodeState

var node_states : Dictionary = {}
var current_node_state : NodeState
var current_node_state_name : String

var locked := false # if locked, then the AI is paused and knockback is dealt
var pending_state := "" # we also have the last state saved so we can go back to it when unlocked

func _ready():
	for child in get_children():
		if child is NodeState:
			node_states[child.name.to_lower()] = child
			child.state_machine = self
	
	if initial_node_state:
		initial_node_state.enter()
		current_node_state = initial_node_state


func _process(delta: float):
	if current_node_state and not locked:
		current_node_state.on_process(delta)

func _physics_process(delta: float):
	if current_node_state and not locked:
		current_node_state.on_physics_process(delta)
	
	#print("Current State: ", current_node_state.name.to_lower())

func transition_to(node_state_name : String) -> void:
	var key := node_state_name.to_lower()
	if locked:
		pending_state = key # save the state to use for later
		return
	if current_node_state and key == current_node_state.name.to_lower(): return
	
	var new_state: NodeState = node_states.get(key)
	
	if !new_state: return
	if current_node_state: current_node_state.exit()
	
	current_node_state = new_state
	current_node_state_name = key
	
	new_state.enter()

func lock() -> void:
	if locked: return
	locked = true
	pending_state = ""
	if current_node_state: current_node_state.exit()

func unlock() -> void:
	if not locked: return
	locked = false
	var pending_tmp := pending_state
	pending_state = ""
	if pending_tmp != "" and node_states.has(pending_tmp) and node_states[pending_tmp] != current_node_state:
		transition_to(pending_tmp)
	elif current_node_state:
		current_node_state.enter()
	
